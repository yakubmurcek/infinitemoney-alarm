import XCTest

/// Captures the App Store screenshots. Not part of the normal test run; run
/// `scripts/app-store-screenshots.sh`. The app is launched with
/// `-AppStoreScreenshots`, which hides its status bar. On a simulator the PNGs
/// land in `SCREENSHOT_DIR`; on a cabled iPhone the runner can't write to the
/// Mac, so every shot is also attached to the result bundle.
final class AppStoreScreenshots: XCTestCase {
    private var outputDir: URL {
        URL(fileURLWithPath: ProcessInfo.processInfo.environment["SCREENSHOT_DIR"] ?? NSTemporaryDirectory())
    }

    @MainActor
    func testCaptureScreenshots() throws {
        let app = XCUIApplication()
        app.launchArguments += ["-AppStoreScreenshots"]
        app.launch()

        XCTAssertTrue(app.staticTexts["First hour belongs to you."].waitForExistence(timeout: 10))
        snap("1-onboarding")

        // Skipping asks for AlarmKit permission; allow it so the list shows.
        // The system banner can land on Skip mid-tap, so retry a few times.
        let iger = app.staticTexts["Bob Iger"]
        let springboardAlert = XCUIApplication(bundleIdentifier: "com.apple.springboard").alerts.firstMatch
        for _ in 0..<3 where !iger.exists {
            waitForBannerToClear()
            let skip = app.buttons["Skip onboarding"]
            if skip.exists { skip.tap() }
            if springboardAlert.waitForExistence(timeout: 5) {
                // An exact match: "Don't Allow" also contains "Allow", and it
                // comes first, so a substring match denied the permission.
                let allow = springboardAlert.buttons.matching(NSPredicate(format: "label ==[c] 'Allow'")).firstMatch
                (allow.exists ? allow : springboardAlert.buttons.element(boundBy: 1)).tap()
            }
            _ = iger.waitForExistence(timeout: 8)
        }
        XCTAssertTrue(iger.exists)
        sleep(1)
        snap("2-list")

        iger.tap()
        sleep(2)
        snap("3-detail-bob-iger")

        app.navigationBars.buttons.element(boundBy: 0).tap()
        // An eight-hour night, lower in the list.
        let bezos = app.staticTexts["Jeff Bezos"]
        for _ in 0..<4 where !bezos.isHittable {
            app.swipeUp()
        }
        XCTAssertTrue(bezos.isHittable)
        bezos.tap()
        sleep(2)
        snap("4-detail-jeff-bezos")
    }

    /// A fresh simulator posts an "Apple Intelligence" banner soon after boot.
    /// It covers the Skip button and would land in screenshots, so wait for it
    /// to leave. Swiping it away scrolls the screen underneath instead.
    private func waitForBannerToClear() {
        let springboard = XCUIApplication(bundleIdentifier: "com.apple.springboard")
        let banner = springboard.staticTexts.matching(NSPredicate(format: "label CONTAINS[c] 'Apple Intelligence'")).firstMatch
        if banner.exists {
            _ = banner.waitForNonExistence(timeout: 20)
            sleep(1)
        }
    }

    private func snap(_ name: String) {
        waitForBannerToClear()
        let shot = XCUIScreen.main.screenshot()
        let attachment = XCTAttachment(screenshot: shot)
        attachment.name = name
        attachment.lifetime = .keepAlways
        add(attachment)
        try? FileManager.default.createDirectory(at: outputDir, withIntermediateDirectories: true)
        try? shot.pngRepresentation.write(to: outputDir.appendingPathComponent("\(name).png"))
    }
}
