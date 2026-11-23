import XCTest

/// Captures the raw App Store screenshots that scripts/app-store-frames.sh
/// turns into the store frames. Run `DEVICE=<udid> scripts/app-store-screenshots.sh`.
/// Debug build with Pro forced on, portraits and the test entry hidden, no
/// status bar, so the shots show the app as a subscriber sees it, without
/// faces (Content Rights) and without anything debug-only.
final class AppStoreScreenshots: XCTestCase {
    @MainActor
    func testCaptureScreenshots() throws {
        let app = XCUIApplication()
        app.launchArguments += ["-AppStoreScreenshots", "-ResetState", "-SkipOnboarding", "-ForceProAccess",
                                "-HidePortraits", "-HideTestEntry", "-StoreStandIn"]
        app.launch()

        let iger = app.staticTexts["Bob Iger"]
        XCTAssertTrue(iger.waitForExistence(timeout: 10))
        sleep(2)
        snap("2-list")

        iger.tap()
        sleep(2)
        snap("3-detail-bob-iger")

        app.navigationBars.buttons.element(boundBy: 0).tap()
        let bezos = app.staticTexts["Jeff Bezos"]
        for _ in 0..<4 where !bezos.isHittable { app.swipeUp() }
        XCTAssertTrue(bezos.isHittable)
        bezos.tap()
        sleep(2)
        snap("4-detail-jeff-bezos")
    }

    private func snap(_ name: String) {
        let attachment = XCTAttachment(screenshot: XCUIScreen.main.screenshot())
        attachment.name = name
        attachment.lifetime = .keepAlways
        add(attachment)
    }
}
