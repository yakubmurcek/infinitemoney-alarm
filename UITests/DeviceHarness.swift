import XCTest

/// Unattended device runs (scripts/device-harness.sh). Silent by design:
/// the only alarm is set for a wake time hours away and removed within
/// seconds, and `testZZCancelEverything` runs last to leave nothing behind.
/// The store is the debug stand-in (`-StoreStandIn`): UI tests on a device
/// can't reach the local StoreKit file; `StoreTests` covers real StoreKit.
final class DeviceHarness: XCTestCase {
    private var app: XCUIApplication!
    private var shot = 0
    private var prefix = ""

    override func setUp() {
        continueAfterFailure = false
        // Whatever happens in the test, cancel every alarm right after it.
        addTeardownBlock {
            let cleanup = XCUIApplication()
            cleanup.launchArguments = ["-CancelAllAlarms"]
            cleanup.launch()
            sleep(2)
            cleanup.terminate()
        }
    }

    private func launch(_ extra: [String] = []) {
        app = XCUIApplication()
        // -StubAlarms: no real alarm ever reaches AlarmKit in these runs
        // (pass 1 proved a real set/remove on the phone). Set REAL_ALARMS=1
        // in the test environment to use real ones again.
        let stub = ProcessInfo.processInfo.environment["REAL_ALARMS"] == "1" ? [] : ["-StubAlarms"]
        app.launchArguments += ["-AlarmAudit", "-StoreStandIn", "-AppStoreScreenshots", "-HideTestEntry"] + stub + extra
        app.launch()
        // A system prompt left from an earlier run survives a reinstall and
        // would sit over every screen.
        denyNotificationsIfAsked(timeout: 2)
    }

    private var audit: String {
        let label = app.staticTexts["alarmAudit"]
        _ = label.waitForExistence(timeout: 5)
        return label.label
    }

    private func alarmCount() -> Int {
        let text = audit
        guard let range = text.range(of: "ALARMS: ") else { return -1 }
        return Int(text[range.upperBound...].prefix { $0.isNumber }) ?? -1
    }

    private func snap(_ name: String) {
        shot += 1
        sleep(1)
        let attachment = XCTAttachment(screenshot: XCUIScreen.main.screenshot())
        attachment.name = String(format: "%@%02d-%@", prefix, shot, name)
        attachment.lifetime = .keepAlways
        add(attachment)
    }

    private func note(_ text: String) {
        let a = XCTAttachment(string: text)
        a.name = "\(prefix)note-\(shot)"
        a.lifetime = .keepAlways
        add(a)
    }

    private func tap(_ element: XCUIElement, timeout: TimeInterval = 8, file: StaticString = #filePath, line: UInt = #line) {
        XCTAssertTrue(element.waitForExistence(timeout: timeout), "missing \(element)", file: file, line: line)
        element.tap()
    }

    /// Option cards read "Title, detail" to VoiceOver; match on the title.
    private func option(_ title: String) -> XCUIElement {
        // Time options follow the phone's 12/24-hour setting: match by id.
        if title == "7:00 to 8:00" { return app.buttons["option-7_8"] }
        return app.buttons.matching(NSPredicate(format: "label BEGINSWITH %@", title)).firstMatch
    }

    /// Taps an option card until it reads as selected: right after a step
    /// transition the first tap can land while the card is still moving.
    private func choose(_ title: String, file: StaticString = #filePath, line: UInt = #line) {
        let card = option(title)
        XCTAssertTrue(card.waitForExistence(timeout: 8), "missing option \(title)", file: file, line: line)
        for _ in 0..<3 {
            card.tap()
            if card.isSelected { return }
            usleep(600_000)
            if card.isSelected { return }
        }
        XCTAssertTrue(card.isSelected, "option \(title) never selected", file: file, line: line)
    }

    /// If the notification prompt shows anyway, answer it so it can't block
    /// the next screens (or the next test).
    private func denyNotificationsIfAsked(timeout: TimeInterval = 3) {
        let alert = XCUIApplication(bundleIdentifier: "com.apple.springboard").alerts.firstMatch
        guard alert.waitForExistence(timeout: timeout) else { return }
        let deny = alert.buttons.matching(NSPredicate(format: "label ==[c] %@", "Don’t Allow")).firstMatch
        let deny2 = alert.buttons.matching(NSPredicate(format: "label ==[c] %@", "Don't Allow")).firstMatch
        if deny.exists { deny.tap() } else if deny2.exists { deny2.tap() } else { alert.buttons.element(boundBy: 0).tap() }
        note("notification prompt appeared and was declined")
    }

    private func allowSystemAlert() {
        let springboard = XCUIApplication(bundleIdentifier: "com.apple.springboard")
        let alert = springboard.alerts.firstMatch
        guard alert.waitForExistence(timeout: 6) else { return }
        let allow = alert.buttons.matching(NSPredicate(format: "label ==[c] 'Allow'")).firstMatch
        if allow.exists {
            allow.tap()
        } else {
            // The iOS 27 AlarmKit alert's buttons don't resolve; tap by position.
            app.coordinate(withNormalizedOffset: CGVector(dx: 0.69, dy: 0.635)).tap()
        }
    }

    /// Welcome to the paywall, answering like a new user would.
    private func runQuiz(target: String) {
        XCTAssertTrue(app.staticTexts["Wake up at the hour of the people you admire."].waitForExistence(timeout: 10))
        snap("welcome")
        tap(app.buttons["Find my wake-up time"])

        XCTAssertTrue(app.staticTexts["What would you do with an earlier start?"].waitForExistence(timeout: 5))
        snap("goals-empty")
        choose("Deep work, no messages")
        choose("Train before work")
        snap("goals")
        tap(app.buttons["Continue"])

        XCTAssertTrue(app.staticTexts["When do you get up now?"].waitForExistence(timeout: 5))
        choose("7:00 to 8:00")
        snap("current-wake")
        tap(app.buttons["Continue"])

        XCTAssertTrue(app.staticTexts["Whose morning do you want?"].waitForExistence(timeout: 5))
        snap("target")
        let card = app.buttons["target-\(target)"]
        for _ in 0..<5 where !card.isHittable { app.swipeUp() }
        tap(card)
        snap("target-picked")
        tap(app.buttons["Continue"])

        // Only when the pick is earlier than they get up now.
        if app.staticTexts["gainValue"].waitForExistence(timeout: 3) {
            snap("gain")
            tap(app.buttons["Continue"])
        }

        XCTAssertTrue(app.staticTexts["What usually stops you?"].waitForExistence(timeout: 5))
        choose("I hit snooze")
        snap("obstacle")
        tap(app.buttons["Continue"])

        snap("plan-building")
        let commit = app.buttons["planCommit"]
        XCTAssertTrue(commit.waitForExistence(timeout: 12))
        snap("plan")
        XCTAssertTrue(app.staticTexts["planNextLine"].label.contains("$29.99/year"), app.staticTexts["planNextLine"].label)
        app.swipeUp()
        snap("plan-scrolled")
        commit.press(forDuration: 1.6)
        XCTAssertTrue(app.staticTexts["paywallHeadline"].waitForExistence(timeout: 8))
    }

    /// Fresh install: quiz, paywall, restore with nothing to restore, buy the
    /// yearly trial, set the first alarm, then remove it.
    @MainActor
    func testA_FreshInstallBuyAndFirstAlarm() throws {
        prefix = "a"
        launch(["-ResetState", "-CancelAllAlarms"])
        XCTAssertEqual(alarmCount(), 0, audit)
        runQuiz(target: "mark_zuckerberg")

        snap("paywall")
        let terms = app.staticTexts["paywallTerms"]
        XCTAssertTrue(terms.label.contains("$29.99/year"), terms.label)
        XCTAssertTrue(app.buttons["Terms of Use"].exists)
        XCTAssertTrue(app.buttons["Privacy Policy"].exists)
        XCTAssertTrue(app.buttons["paywallRestore"].exists)
        app.swipeUp()
        snap("paywall-scrolled")

        tap(app.buttons["plan-com.infinitemoney.sleeplikeceo.pro.monthly"])
        snap("paywall-monthly")
        XCTAssertTrue(app.staticTexts["paywallTerms"].label.contains("$9.99/month"))
        tap(app.buttons["plan-com.infinitemoney.sleeplikeceo.pro.annual"])

        tap(app.buttons["paywallRestore"])
        XCTAssertTrue(app.staticTexts["paywallMessage"].waitForExistence(timeout: 5))
        snap("paywall-restore-nothing")

        tap(app.buttons["paywallBuy"])
        XCTAssertTrue(app.staticTexts["firstAlarmTitle"].waitForExistence(timeout: 8))
        snap("first-alarm")
        XCTAssertTrue(app.staticTexts["firstAlarmTrialLine"].exists)
        // No trial reminder on his phone: switch it off before setting the alarm.
        let reminder = app.switches["firstAlarmReminder"]
        XCTAssertTrue(reminder.waitForExistence(timeout: 3))
        if "\(reminder.value ?? "")" == "1" {
            reminder.coordinate(withNormalizedOffset: CGVector(dx: 0.93, dy: 0.5)).tap()
            sleep(1)
        }
        note("reminder switch: \(reminder.value ?? "nil"), repeat: \(app.switches["firstAlarmRepeat"].value ?? "nil")")

        tap(app.buttons["firstAlarmSet"])
        allowSystemAlert()
        denyNotificationsIfAsked()
        let setTitle = app.staticTexts["firstAlarmTitle"]
        let deadlineSet = Date().addingTimeInterval(10)
        while !setTitle.label.contains("every day") && Date() < deadlineSet { usleep(300_000) }
        XCTAssertTrue(setTitle.label.contains("Alarm set for"), setTitle.label + " " + audit)
        snap("first-alarm-set")
        XCTAssertEqual(alarmCount(), 1, audit)
        note(audit)

        tap(app.buttons["Continue"])
        XCTAssertTrue(app.buttons["matchCard"].waitForExistence(timeout: 8))
        snap("list")
        app.swipeUp()
        snap("list-scrolled")
        app.swipeDown()
        app.swipeDown()

        tap(app.buttons["matchCard"])
        let remove = app.buttons["Remove alarm"]
        XCTAssertTrue(remove.waitForExistence(timeout: 8))
        snap("detail-alarm-on")
        remove.tap()
        let deadline = Date().addingTimeInterval(8)
        while alarmCount() != 0 && Date() < deadline { usleep(300_000) }
        XCTAssertEqual(alarmCount(), 0, audit)
        snap("detail-alarm-removed")
        note(audit)
    }

    /// Someone who closes the paywall can browse, and setting an alarm asks
    /// for Pro again. Nothing gets scheduled.
    @MainActor
    func testB_ClosePaywallThenBrowse() throws {
        prefix = "b"
        launch(["-ResetState", "-CancelAllAlarms"])
        runQuiz(target: "satya_nadella")
        let close = app.buttons["paywallClose"]
        XCTAssertTrue(close.waitForExistence(timeout: 6))
        sleep(4)
        snap("paywall-with-close")
        close.tap()
        if !app.buttons["unlockBanner"].waitForExistence(timeout: 4) {
            note("close tap #1 did nothing; hittable=\(close.isHittable) frame=\(close.frame)")
            close.coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 0.5)).tap()
        }
        XCTAssertTrue(app.buttons["unlockBanner"].waitForExistence(timeout: 8))
        snap("list-locked")
        tap(app.buttons["matchCard"])
        let unlock = app.buttons.matching(NSPredicate(format: "label BEGINSWITH %@", "Unlock to wake at")).firstMatch
        XCTAssertTrue(unlock.waitForExistence(timeout: 8))
        snap("detail-locked")
        unlock.tap()
        XCTAssertTrue(app.staticTexts["paywallHeadline"].waitForExistence(timeout: 8))
        snap("paywall-from-detail")
        XCTAssertEqual(alarmCount(), 0, audit)
        tap(app.buttons["paywallClose"], timeout: 6)
        snap("detail-after-close")
        app.navigationBars.buttons.element(boundBy: 0).tap()
        tap(app.buttons["accountMenu"])
        snap("account-menu")
        XCTAssertEqual(alarmCount(), 0, audit)
    }

    /// Always last: cancels every alarm and pending notification of the debug
    /// app and proves there are none.
    @MainActor
    func testZZCancelEverything() throws {
        prefix = "z"
        launch(["-CancelAllAlarms"])
        sleep(2)
        XCTAssertEqual(alarmCount(), 0, audit)
        XCTAssertTrue(audit.contains("NOTIFICATIONS: 0"), audit)
        XCTAssertFalse(audit.contains("REAL: 1"), audit)
        note(audit)
    }
}
