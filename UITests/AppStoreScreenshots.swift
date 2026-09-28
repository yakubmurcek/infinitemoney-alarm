import XCTest

/// Captures the App Store screenshots. Not part of the normal test run; run
/// `scripts/app-store-screenshots.sh`, which boots a 6.5" simulator, freezes the
/// status bar and collects the PNGs from `SCREENSHOT_DIR`.
final class AppStoreScreenshots: XCTestCase {
    private var outputDir: URL {
        URL(fileURLWithPath: ProcessInfo.processInfo.environment["SCREENSHOT_DIR"] ?? NSTemporaryDirectory())
    }

    @MainActor
    func testCaptureScreenshots() throws {
        let app = XCUIApplication()
        app.launch()

        XCTAssertTrue(app.staticTexts["First hour belongs to you."].waitForExistence(timeout: 10))
        snap("1-onboarding")

        app.buttons["Skip onboarding"].tap()
        // Skipping asks for AlarmKit permission; allow it so the list shows.
        let alert = XCUIApplication(bundleIdentifier: "com.apple.springboard").alerts.firstMatch
        if alert.waitForExistence(timeout: 5) {
            let allow = alert.buttons.matching(NSPredicate(format: "label CONTAINS[c] 'Allow'")).firstMatch
            (allow.exists ? allow : alert.buttons.element(boundBy: 1)).tap()
        }
        let tim = app.staticTexts["Tim Cook"]
        XCTAssertTrue(tim.waitForExistence(timeout: 10))
        sleep(1)
        snap("2-list")

        tim.tap()
        sleep(2)
        snap("3-detail-tim-cook")

        app.navigationBars.buttons.element(boundBy: 0).tap()
        let indra = app.staticTexts["Indra Nooyi"]
        XCTAssertTrue(indra.waitForExistence(timeout: 5))
        indra.tap()
        sleep(2)
        snap("4-detail-indra-nooyi")
    }

    private func snap(_ name: String) {
        let data = XCUIScreen.main.screenshot().pngRepresentation
        try? FileManager.default.createDirectory(at: outputDir, withIntermediateDirectories: true)
        try? data.write(to: outputDir.appendingPathComponent("\(name).png"))
    }
}
