import StoreKit
import StoreKitTest
import XCTest
@testable import SleepLikeCEO

/// Real StoreKit transactions against `Products.storekit`, run in the app
/// process (simulator or the iPhone). No Apple Account, no money, no sound.
@MainActor
final class StoreTests: XCTestCase {
    private var session: SKTestSession!

    override func setUp() async throws {
        session = try SKTestSession(configurationFileNamed: "Products")
        session.disableDialogs = true
        session.resetToDefaultState()
        session.clearTransactions()
        // Right after an install the test store can answer the first
        // product request with nothing; wait until it serves the file.
        for _ in 0..<10 {
            if let products = try? await Product.products(for: Store.ProductID.all), products.count == 2 { break }
            try? await Task.sleep(for: .milliseconds(500))
        }
    }

    override func tearDown() async throws {
        session.clearTransactions()
    }

    func testLoadsBothPlansWithPricesAndTrial() async throws {
        let store = Store(sync: {})
        await store.loadProducts()
        XCTAssertEqual(store.loadState, .loaded)
        let annual = try XCTUnwrap(store.annual)
        let monthly = try XCTUnwrap(store.monthly)
        XCTAssertEqual(annual.subscription?.subscriptionPeriod.unit, .year)
        XCTAssertEqual(monthly.subscription?.subscriptionPeriod.unit, .month)
        XCTAssertEqual(annual.subscription?.introductoryOffer?.paymentMode, .freeTrial)
        let eligible = await annual.subscription?.isEligibleForIntroOffer
        XCTAssertEqual(eligible, true, "intro eligibility")
        XCTAssertEqual(store.trialText(for: annual), "3-day free trial")
        XCTAssertNil(store.trialText(for: monthly))
        XCTAssertNotNil(Store.monthlyPrice(of: annual))
    }

    // Purchases go through `session.buyProduct`, which never shows a sheet.
    // `Product.purchase()` opens a confirmation sheet on a device and would
    // wait for a tap, so the paywall's buy button is covered by the UI test.

    func testAnnualPurchaseStartsTrialAndUnlocks() async throws {
        let store = Store(sync: {})
        await store.refreshEntitlements()
        XCTAssertFalse(store.hasAccess)
        try await session.buyProduct(identifier: Store.ProductID.annual)
        await waitForAccess(store)
        XCTAssertTrue(store.hasAccess)
        XCTAssertEqual(store.activeTrialProductID, Store.ProductID.annual)
    }

    func testMonthlyPurchaseUnlocksWithoutTrial() async throws {
        let store = Store(sync: {})
        try await session.buyProduct(identifier: Store.ProductID.monthly)
        await waitForAccess(store)
        XCTAssertTrue(store.hasAccess)
        XCTAssertNil(store.activeTrialProductID)
    }

    func testTrialIsGoneAfterUsingIt() async throws {
        try await session.buyProduct(identifier: Store.ProductID.annual)
        try session.expireSubscription(productIdentifier: Store.ProductID.annual)
        let store = Store(sync: {})
        await store.loadProducts()
        XCTAssertNil(store.trialText(for: try XCTUnwrap(store.annual)))
    }

    func testRestoreFindsAnEarlierPurchase() async throws {
        try await session.buyProduct(identifier: Store.ProductID.annual)
        let store = Store(sync: {})
        XCTAssertFalse(store.hasAccess)
        let outcome = await store.restore()
        XCTAssertEqual(outcome, .restored)
        XCTAssertTrue(store.hasAccess)
    }

    func testRestoreWithNothingBought() async throws {
        let store = Store(sync: {})
        let outcome = await store.restore()
        XCTAssertEqual(outcome, .nothingToRestore)
        XCTAssertFalse(store.hasAccess)
    }

    func testExpiredSubscriptionLocksAgain() async throws {
        let store = Store(sync: {})
        try await session.buyProduct(identifier: Store.ProductID.monthly)
        await waitForAccess(store)
        XCTAssertTrue(store.hasAccess)
        // With auto-renew on, the test store renews the moment it expires.
        let transaction = try XCTUnwrap(session.allTransactions().first)
        try session.disableAutoRenewForTransaction(identifier: UInt(transaction.identifier))
        try session.expireSubscription(productIdentifier: Store.ProductID.monthly)
        await waitForLock(store)
        XCTAssertFalse(store.hasAccess)
    }

    func testRefundLocksAgain() async throws {
        let store = Store(sync: {})
        try await session.buyProduct(identifier: Store.ProductID.monthly)
        let transaction = try XCTUnwrap(session.allTransactions().first)
        try session.refundTransaction(identifier: UInt(transaction.identifier))
        await waitForLock(store)
        XCTAssertFalse(store.hasAccess)
    }

    /// A test purchase shows in `Transaction.currentEntitlements` a moment after `buyProduct` returns (seen on the
    /// CI simulator: the first refresh right after the purchase still found nothing).
    private func waitForAccess(_ store: Store) async {
        for _ in 0..<30 {
            await store.refreshEntitlements()
            if store.hasAccess { return }
            try? await Task.sleep(for: .milliseconds(200))
        }
    }

    /// StoreKit applies an expiry or refund a moment after the call returns.
    private func waitForLock(_ store: Store) async {
        for _ in 0..<30 {
            await store.refreshEntitlements()
            if !store.hasAccess { return }
            try? await Task.sleep(for: .milliseconds(200))
        }
    }
}
