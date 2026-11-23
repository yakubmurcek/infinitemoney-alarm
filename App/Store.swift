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
        static let monthly = "com.infinitemoney.sleeplikeceo.pro.monthly"
        static let all = [annual, monthly]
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
    /// The last purchase verified in this run, until it expires or is revoked.
    private var lastVerifiedPurchase: Transaction?
    private(set) var isGrandfathered = UserDefaults.standard.bool(forKey: DefaultsKey.grandfathered)
    /// Product ids eligible for their introductory offer (the free trial).
    private(set) var trialEligible: Set<String> = []
    /// The subscription currently in its free trial, if any.
    private(set) var activeTrialProductID: String?

    var hasAccess: Bool { isSubscribed || isGrandfathered || Self.debugForcedAccess }

    var annual: Product? { products.first { $0.id == ProductID.annual } }
    var monthly: Product? { products.first { $0.id == ProductID.monthly } }

    /// What the paywall shows, from the App Store products (or the debug
    /// stand-in, which mirrors `Products.storekit`).
    var plans: [PaywallPlan] {
        #if DEBUG
        if Self.isStandIn { return PaywallPlan.standIn }
        #endif
        let annualMonthly = annual.flatMap { Self.monthlyPrice(of: $0) }
        return products.map { product in
            let isAnnual = product.id == ProductID.annual
            let trialDays = trialText(for: product) != nil ? product.subscription?.introductoryOffer.map { Self.days(in: $0.period) } : nil
            let unit = product.subscription.map { Self.unitText($0.subscriptionPeriod) } ?? "period"
            var detail: String
            if isAnnual {
                detail = annualMonthly.map { "\($0) a month, billed yearly" } ?? "Billed yearly"
            } else {
                detail = "Billed monthly, no trial"
            }
            if let trialDays, isAnnual {
                // The billed amount leads; the per-month figure is only a hint.
                detail = "\(trialDays) days free, then \(product.displayPrice)/year"
                    + (annualMonthly.map { " (\($0)/mo)" } ?? "")
            }
            return PaywallPlan(
                id: product.id,
                title: isAnnual ? "Yearly" : "Monthly",
                price: product.displayPrice,
                unit: unit,
                detail: detail,
                badge: isAnnual ? savingsBadge : nil,
                trialDays: trialDays
            )
        }
    }

    /// "Save 75%" of the yearly plan against twelve months of the monthly one.
    private var savingsBadge: String? {
        guard let annual, let monthly, monthly.price > 0 else { return nil }
        let yearOfMonthly = monthly.price * 12
        let saving = (yearOfMonthly - annual.price) / yearOfMonthly * 100
        let rounded = Int((NSDecimalNumber(decimal: saving).doubleValue).rounded())
        return rounded >= 10 ? "SAVE \(rounded)%" : nil
    }

    func purchase(planID: String) async -> PurchaseOutcome {
        #if DEBUG
        if Self.isStandIn {
            try? await Task.sleep(for: .milliseconds(600))
            standInSubscribed = true
            standInTrial = planID == ProductID.annual
            isSubscribed = true
            activeTrialProductID = standInTrial ? planID : nil
            return .success
        }
        #endif
        guard let product = products.first(where: { $0.id == planID }) else {
            return .failed("The plan isn't available right now.")
        }
        return await purchase(product)
    }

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
        // Entitlements first: they are local and fast. The grandfathering
        // lookup can wait on the network, so it runs alongside.
        Task { await refreshEntitlements() }
        Task { await checkGrandfathered() }
        Task { await loadProducts() }
    }

    /// When the app comes back: catches a renewal, refund or cancellation
    /// made in Settings, and a grandfathering lookup that was offline.
    func refreshOnForeground() async {
        await refreshEntitlements()
        await checkGrandfathered()
    }

    func loadProducts() async {
        #if DEBUG
        if Self.isStandIn { loadState = .loaded; return }
        #endif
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
                // The verified transaction is proof enough; the entitlement
                // list and renewal status can lag a moment behind it.
                if transaction.revocationDate == nil, (transaction.expirationDate ?? .distantFuture) > Date() {
                    isSubscribed = true
                    if transaction.offer?.paymentMode == .freeTrial { activeTrialProductID = transaction.productID }
                }
                await refreshEntitlements(keepingVerifiedPurchase: transaction)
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
        #if DEBUG
        if Self.isStandIn {
            try? await Task.sleep(for: .milliseconds(400))
            if Self.arguments.contains("-StandInHasPurchase") {
                isSubscribed = true
                return .restored
            }
            return .nothingToRestore
        }
        #endif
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

    /// `keepingVerifiedPurchase`: a purchase that just verified stays
    /// unlocked even if the entitlement list hasn't caught up yet.
    func refreshEntitlements(keepingVerifiedPurchase newPurchase: Transaction? = nil) async {
        #if DEBUG
        if Self.isStandIn { return }
        #endif
        // Kept across refreshes: a foreground refresh that started before the
        // purchase landed must not lock the app again when it finishes last.
        if let newPurchase { lastVerifiedPurchase = newPurchase }
        let justBought = lastVerifiedPurchase
        var subscribed = false
        var trialID: String?
        var groupID: String?
        // No expiry check here: in Billing Grace Period the transaction has
        // expired but the person keeps access. The renewal status decides.
        for await result in Transaction.currentEntitlements {
            guard case .verified(let transaction) = result,
                  ProductID.all.contains(transaction.productID),
                  transaction.revocationDate == nil else { continue }
            subscribed = true
            groupID = transaction.subscriptionGroupID
            // The list has caught up: from here on it alone decides, so a
            // later refund still locks.
            if transaction.id == lastVerifiedPurchase?.id { lastVerifiedPurchase = nil }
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
            // Auto-renew turned off during the trial: no "ends soon" reminder.
            let renews = statuses.contains { status in
                if case .verified(let info) = status.renewalInfo { return info.willAutoRenew }
                return true
            }
            if !renews { TrialReminder.cancel() }
        }
        if let justBought, !subscribed, justBought.revocationDate == nil,
           (justBought.expirationDate ?? .distantFuture) > Date() {
            subscribed = true
            if justBought.offer?.paymentMode == .freeTrial { trialID = justBought.productID }
        }
        if !subscribed { TrialReminder.cancel() }
        let wasSubscribed = isSubscribed
        isSubscribed = subscribed
        activeTrialProductID = trialID
        if subscribed, !wasSubscribed, newPurchase == nil, justBought == nil, started {
            // Access arrived on its own: Ask to Buy approved, a purchase on
            // another device, or a renewal after a lapse.
            Analytics.track(.purchaseCompleted, ["source": "transaction_updates", "trial": trialID != nil])
        }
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

    /// Price per month of a product, for the "$2.50 a month" line.
    static func monthlyPrice(of product: Product) -> String? {
        guard let period = product.subscription?.subscriptionPeriod else { return nil }
        let months: Decimal
        switch period.unit {
        case .year: months = 12 * Decimal(period.value)
        case .month: months = Decimal(period.value)
        case .week: months = Decimal(period.value) * 12 / 52
        case .day: months = Decimal(period.value) / 30
        @unknown default: return nil
        }
        guard months > 0 else { return nil }
        // Rounded down to the cent, so $29.99 a year reads $2.49, never more
        // than it really is.
        var perMonth = product.price / months
        var rounded = Decimal()
        NSDecimalRound(&rounded, &perMonth, 2, .down)
        return rounded.formatted(product.priceFormatStyle)
    }

    static func days(in period: Product.SubscriptionPeriod) -> Int {
        switch period.unit {
        case .day: period.value
        case .week: period.value * 7
        case .month: period.value * 30
        case .year: period.value * 365
        @unknown default: period.value
        }
    }

    /// "year", "month", "week", or "3 months".
    static func unitText(_ period: Product.SubscriptionPeriod) -> String {
        let text = periodText(period)
        return text.hasPrefix("1 ") ? String(text.dropFirst(2)) : text
    }

    // MARK: - Debug

    #if DEBUG
    static let arguments = ProcessInfo.processInfo.arguments
    static var debugForcedAccess: Bool { arguments.contains("-ForceProAccess") }
    /// UI tests on a device can't reach the local StoreKit file, so the
    /// paywall runs on these stand-in plans (same ids and prices). The dev
    /// app opened from the home screen ("CEO Dev") uses them too, so the whole
    /// flow can be tried on the phone without App Store products; StoreTests
    /// (XCTest host) and Xcode runs with `-RealStore` keep real StoreKit.
    static var isStandIn: Bool {
        if arguments.contains("-StoreStandIn") { return true }
        if arguments.contains("-RealStore") { return false }
        return ProcessInfo.processInfo.environment["XCTestConfigurationFilePath"] == nil
            && ProcessInfo.processInfo.environment["__XCODE_BUILT_PRODUCTS_DIR_PATHS"] == nil
    }
    private var standInSubscribed = false
    private var standInTrial = false
    #else
    static let debugForcedAccess = false
    #endif
}
