import Foundation
import Observation
import StoreKit
import os

private let storeLog = Logger(subsystem: "com.infinitemoney.sleeplikeceo", category: "store")

/// Sleep Like CEO Pro: native StoreKit 2, no paywall SDK.
///
/// Access is either an active subscription or "grandfathered": people who
/// downloaded the free 1.0 keep the app free. Their original download is read
/// from the signed `AppTransaction` (originalAppVersion is the build number on
/// iOS; 1.0 shipped as build 3), only in the production environment, because
/// sandbox and TestFlight always report "1.0" there.
@MainActor
@Observable
final class Store {
    static let shared = Store()

    enum ProductID {
        static let annual = "com.infinitemoney.sleeplikeceo.pro.annual"
        static let weekly = "com.infinitemoney.sleeplikeceo.pro.weekly"
        static let all = [annual, weekly]
    }

    /// The last build that shipped free. Anyone whose first download is this
    /// build or older keeps full access.
    static let lastFreeBuild = 3

    enum LoadState: Equatable { case idle, loading, loaded, failed }

    enum PurchaseOutcome: Equatable {
        case success
        case cancelled
        case pending
        case failed(String)
    }

    enum RestoreOutcome: Equatable {
        case restored
        case nothingToRestore
        case failed(String)
    }

    private(set) var products: [Product] = []
    private(set) var loadState: LoadState = .idle
    private(set) var isSubscribed = false
    private(set) var isGrandfathered = UserDefaults.standard.bool(forKey: DefaultsKey.grandfathered)
    /// Product ids eligible for their introductory offer (the free trial).
    private(set) var trialEligible: Set<String> = []
    /// The subscription currently in its free trial, if any.
    private(set) var activeTrialProductID: String?

    var hasAccess: Bool { isSubscribed || isGrandfathered || Self.debugForcedAccess }

    var annual: Product? { products.first { $0.id == ProductID.annual } }
    var weekly: Product? { products.first { $0.id == ProductID.weekly } }

    private var updatesTask: Task<Void, Never>?
    private var started = false
    /// `AppStore.sync()` in the app. It shows the Apple Account sign-in sheet,
    /// so tests pass a stand-in and never touch a real account.
    private let sync: () async throws -> Void

    init(sync: @escaping () async throws -> Void = { try await AppStore.sync() }) {
        self.sync = sync
    }

    func start() {
        guard !started else { return }
        started = true
        updatesTask = Task { [weak self] in
            for await update in Transaction.updates {
                await self?.handle(update)
            }
        }
        Task {
            await checkGrandfathered()
            await refreshEntitlements()
            await loadProducts()
        }
    }

    func loadProducts() async {
        guard loadState != .loading else { return }
        loadState = .loading
        do {
            let loaded = try await Product.products(for: ProductID.all)
            // Annual first: it is the plan the paywall leads with.
            products = loaded.sorted { a, _ in a.id == ProductID.annual }
            var eligible: Set<String> = []
            for product in loaded {
                if let sub = product.subscription, sub.introductoryOffer != nil,
                   await sub.isEligibleForIntroOffer {
                    eligible.insert(product.id)
                }
            }
            trialEligible = eligible
            loadState = loaded.isEmpty ? .failed : .loaded
            if loaded.isEmpty { storeLog.error("no products returned") }
        } catch {
            storeLog.error("product load failed: \(String(describing: error), privacy: .public)")
            loadState = .failed
        }
    }

    func purchase(_ product: Product) async -> PurchaseOutcome {
        do {
            let result = try await product.purchase()
            switch result {
            case .success(let verification):
                guard case .verified(let transaction) = verification else {
                    return .failed("The purchase could not be verified.")
                }
                await transaction.finish()
                await refreshEntitlements()
                return isSubscribed ? .success : .failed("The purchase did not unlock Pro.")
            case .userCancelled:
                return .cancelled
            case .pending:
                return .pending
            @unknown default:
                return .failed("Unknown purchase result.")
            }
        } catch {
            storeLog.error("purchase failed: \(String(describing: error), privacy: .public)")
            return .failed(error.localizedDescription)
        }
    }

    func restore() async -> RestoreOutcome {
        do {
            try await sync()
        } catch StoreKitError.userCancelled {
            return .failed("Restore was cancelled.")
        } catch {
            storeLog.error("restore failed: \(String(describing: error), privacy: .public)")
            return .failed(error.localizedDescription)
        }
        await checkGrandfathered()
        await refreshEntitlements()
        return hasAccess ? .restored : .nothingToRestore
    }

    func refreshEntitlements() async {
        var subscribed = false
        var trialID: String?
        var groupID: String?
        for await result in Transaction.currentEntitlements {
            guard case .verified(let transaction) = result,
                  ProductID.all.contains(transaction.productID),
                  transaction.revocationDate == nil else { continue }
            if let expiry = transaction.expirationDate, expiry < Date() { continue }
            subscribed = true
            groupID = transaction.subscriptionGroupID
            if transaction.offer?.paymentMode == .freeTrial {
                trialID = transaction.productID
            }
        }
        // The renewal status is the authority on expiry and billing retry;
        // the entitlement list can lag behind it. Offline, the list stands.
        if subscribed, let groupID,
           let statuses = try? await Product.SubscriptionInfo.status(for: groupID), !statuses.isEmpty {
            subscribed = statuses.contains { $0.state == .subscribed || $0.state == .inGracePeriod }
            if !subscribed { trialID = nil }
        }
        isSubscribed = subscribed
        activeTrialProductID = trialID
    }

    private func handle(_ update: VerificationResult<Transaction>) async {
        if case .verified(let transaction) = update {
            await transaction.finish()
        }
        await refreshEntitlements()
    }

    private func checkGrandfathered() async {
        guard !isGrandfathered else { return }
        // Only an App Store install can be a 1.0 download. Debug, StoreKit
        // test and TestFlight builds skip the lookup: without a production
        // receipt `AppTransaction.shared` may ask to sign in.
        #if DEBUG
        return
        #else
        guard Bundle.main.appStoreReceiptURL?.lastPathComponent == "receipt" else { return }
        #endif
        guard let result = try? await AppTransaction.shared,
              case .verified(let app) = result,
              app.environment == .production else { return }
        if let build = Int(app.originalAppVersion), build <= Self.lastFreeBuild {
            isGrandfathered = true
            UserDefaults.standard.set(true, forKey: DefaultsKey.grandfathered)
            storeLog.info("grandfathered: first download was build \(build)")
        }
    }

    // MARK: - Display helpers

    /// "3-day free trial" when the product has one and this person can use it.
    func trialText(for product: Product) -> String? {
        guard trialEligible.contains(product.id),
              let offer = product.subscription?.introductoryOffer,
              offer.paymentMode == .freeTrial else { return nil }
        return "\(Self.periodText(offer.period, singular: true)) free trial"
    }

    /// "3 days", "1 week", "1 year". `singular` gives the adjective form "3-day".
    static func periodText(_ period: Product.SubscriptionPeriod, singular: Bool = false) -> String {
        let n = period.value
        let unit: String
        switch period.unit {
        case .day: unit = "day"
        case .week: unit = "week"
        case .month: unit = "month"
        case .year: unit = "year"
        @unknown default: unit = "period"
        }
        if singular { return "\(n)-\(unit)" }
        return n == 1 ? "1 \(unit)" : "\(n) \(unit)s"
    }

    /// Price per week of a product, for the "only $0.77 a week" line.
    static func weeklyPrice(of product: Product) -> String? {
        guard let period = product.subscription?.subscriptionPeriod else { return nil }
        let weeks: Decimal
        switch period.unit {
        case .year: weeks = 52 * Decimal(period.value)
        case .month: weeks = Decimal(period.value) * 52 / 12
        case .week: weeks = Decimal(period.value)
        case .day: weeks = Decimal(period.value) / 7
        @unknown default: return nil
        }
        guard weeks > 0 else { return nil }
        let perWeek = product.price / weeks
        return perWeek.formatted(product.priceFormatStyle)
    }

    // MARK: - Debug

    #if DEBUG
    static var debugForcedAccess: Bool { ProcessInfo.processInfo.arguments.contains("-ForceProAccess") }
    #else
    static let debugForcedAccess = false
    #endif
}
