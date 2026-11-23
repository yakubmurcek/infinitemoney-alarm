import XCTest

/// The paywall against Apple's real sandbox, no stand-in: the store bundle ID
/// loads both plans from App Store Connect with their prices and the trial,
/// and the trial button opens Apple's own sheet. Simulator only; run with
/// `scripts/real-purchase-video.sh`, which also records the screen.
final class RealPurchase: XCTestCase {
    private var app: XCUIApplication!
    private var shot = 0
    override func setUp() {
        continueAfterFailure = false
    }

    private func launch(_ extra: [String]) {
        app = XCUIApplication()
        app.launchArguments = ["-RealStore", "-StubAlarms", "-AlarmAudit", "-HideTestEntry"] + extra
        app.launch()
    }

    private func snap(_ name: String) {
        shot += 1
        sleep(1)
        let a = XCTAttachment(screenshot: XCUIScreen.main.screenshot())
        a.name = String(format: "r%02d-%@", shot, name)
        a.lifetime = .keepAlways
        add(a)
    }

    private func tap(_ element: XCUIElement, timeout: TimeInterval = 8, file: StaticString = #filePath, line: UInt = #line) {
        XCTAssertTrue(element.waitForExistence(timeout: timeout), "missing \(element)", file: file, line: line)
        element.tap()
    }

    @MainActor
    func testRealPricesAndAppleSheet() throws {
        // 1. Fresh user straight to the list, paywall from a person's page.
        launch(["-ResetState", "-SkipOnboarding"])
        XCTAssertTrue(app.buttons["unlockBanner"].waitForExistence(timeout: 10), "a fresh user must start locked")
        snap("locked-list")
        tap(app.buttons["unlockBanner"])
        XCTAssertTrue(app.staticTexts["paywallHeadline"].waitForExistence(timeout: 8))
        // Prices come from StoreKit; the paywall shows them once loaded.
        let terms = app.staticTexts["paywallTerms"]
        let retry = app.buttons["Try again"]
        let deadline = Date().addingTimeInterval(30)
        while !terms.exists && Date() < deadline {
            if retry.exists { snap("store-unreachable"); retry.tap() }
            usleep(500_000)
        }
        XCTAssertTrue(terms.waitForExistence(timeout: 1), "plans never loaded from StoreKit")
        XCTAssertTrue(terms.label.contains("$29.99/year"), terms.label)
        snap("paywall-real-prices")

        // 2. Tapping the trial opens Apple's own sheet. Without a sandbox
        // Apple Account signed in, that is the sign-in prompt; the purchase
        // itself is confirmed by a person on TestFlight.
        tap(app.buttons["paywallBuy"])
        let springboard = XCUIApplication(bundleIdentifier: "com.apple.springboard")
        let appleSheet = NSPredicate(format: "label CONTAINS[c] 'Apple Account' OR label CONTAINS[c] 'Subscribe' OR label CONTAINS[c] 'Free Trial'")
        let deadline2 = Date().addingTimeInterval(15)
        var found = false
        while !found && Date() < deadline2 {
            found = [app!, springboard].contains { $0.staticTexts.matching(appleSheet).firstMatch.exists || $0.buttons.matching(appleSheet).firstMatch.exists }
            if !found { usleep(400_000) }
        }
        snap("apple-sheet")
        XCTAssertTrue(found, "Apple's purchase sheet never appeared")
    }
}
