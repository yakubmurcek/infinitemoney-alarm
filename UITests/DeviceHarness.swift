import XCTest

/// Unattended device checks. Never lets an alarm ring: anything scheduled is
/// days away and cancelled within seconds.
final class DeviceHarness: XCTestCase {
    @MainActor
    func testAuditAlarms() throws {
        let app = XCUIApplication()
        app.launchArguments += ["-AlarmAudit"]
        app.launch()
        let audit = app.staticTexts["alarmAudit"]
        XCTAssertTrue(audit.waitForExistence(timeout: 10))
        sleep(2)
        let a = XCTAttachment(string: audit.label)
        a.name = "alarm-audit"
        a.lifetime = .keepAlways
        add(a)
        let shot = XCTAttachment(screenshot: XCUIScreen.main.screenshot())
        shot.name = "audit-screen"
        shot.lifetime = .keepAlways
        add(shot)
    }
}
