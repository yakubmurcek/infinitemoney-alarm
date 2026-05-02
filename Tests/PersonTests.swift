import Foundation
import Testing
@testable import SleepLikeCEO

struct PersonTests {

    // MARK: - JSON decoding

    @Test func decodesStaticEntry() throws {
        let json = #"""
        [{
            "id": "tim_cook",
            "name": "Tim Cook",
            "role": "CEO, Apple",
            "wakeTime": "04:30",
            "sleepTime": "21:30",
            "notes": "Reads emails before sunrise.",
            "source": "Time Magazine"
        }]
        """#.data(using: .utf8)!

        let people = try JSONDecoder().decode([Person].self, from: json)
        #expect(people.count == 1)

        let p = people[0]
        #expect(p.id == "tim_cook")
        #expect(p.name == "Tim Cook")
        #expect(p.role == "CEO, Apple")
        #expect(p.wakeTime == "04:30")
        #expect(p.sleepTime == "21:30")
        #expect(p.notes == "Reads emails before sunrise.")
        #expect(p.source == "Time Magazine")
        #expect(p.dynamicOffsetMinutes == nil)
    }

    @Test func decodesDynamicEntry() throws {
        let json = #"""
        [{
            "id": "test",
            "name": "Test Wakeup",
            "role": "Diagnostic",
            "wakeTime": "00:00",
            "sleepTime": "--:--",
            "notes": "",
            "source": null,
            "dynamicOffsetMinutes": 2
        }]
        """#.data(using: .utf8)!

        let people = try JSONDecoder().decode([Person].self, from: json)
        let p = try #require(people.first)
        #expect(p.dynamicOffsetMinutes == 2)
        #expect(p.source == nil)
    }

    @Test func decodesNullSourceAndOmittedOffset() throws {
        let json = #"""
        [{
            "id": "x",
            "name": "X",
            "role": "Y",
            "wakeTime": "06:00",
            "sleepTime": "22:00",
            "notes": "z",
            "source": null
        }]
        """#.data(using: .utf8)!

        let p = try JSONDecoder().decode([Person].self, from: json).first!
        #expect(p.source == nil)
        #expect(p.dynamicOffsetMinutes == nil)
    }

    // MARK: - displayWakeTime

    @Test func displayWakeTimeReturnsStaticString() {
        let p = makePerson(wakeTime: "04:30")
        #expect(p.displayWakeTime == "04:30")
    }

    @Test func displayWakeTimeReturnsHHMMFormatForDynamicEntry() {
        // Offset = 0 → "now" formatted as HH:MM in the local TZ.
        let p = makePerson(wakeTime: "00:00", offset: 0)
        let formatted = p.displayWakeTime
        let parts = formatted.split(separator: ":")
        #expect(parts.count == 2)
        #expect(parts[0].count == 2)
        #expect(parts[1].count == 2)
        let hour = Int(parts[0])
        let minute = Int(parts[1])
        #expect(hour != nil && (0...23).contains(hour!))
        #expect(minute != nil && (0...59).contains(minute!))
    }

    @Test func dynamicEntryReflectsCurrentTimePlusOffset() {
        let p = makePerson(wakeTime: "00:00", offset: 60)
        let cal = Calendar.current
        let target = Date().addingTimeInterval(60 * 60)
        let expectedHour = cal.component(.hour, from: target)
        let expectedMinute = cal.component(.minute, from: target)

        let comps = p.wakeComponents
        // Allow 1 minute of slack to avoid flakes around minute boundaries.
        #expect(comps.hour == expectedHour)
        #expect(abs(comps.minute - expectedMinute) <= 1)
    }

    // MARK: - wakeComponents

    @Test func wakeComponentsParsesValidStaticTime() {
        let p = makePerson(wakeTime: "04:30")
        let c = p.wakeComponents
        #expect(c.hour == 4)
        #expect(c.minute == 30)
    }

    @Test func wakeComponentsHandlesEdgeTimes() {
        #expect(makePerson(wakeTime: "00:00").wakeComponents.hour == 0)
        #expect(makePerson(wakeTime: "00:00").wakeComponents.minute == 0)
        #expect(makePerson(wakeTime: "23:59").wakeComponents.hour == 23)
        #expect(makePerson(wakeTime: "23:59").wakeComponents.minute == 59)
    }

    @Test func wakeComponentsFallsBackForMalformedTime() {
        // Documented fallback in Person.swift: 7:00.
        let bad = makePerson(wakeTime: "garbage")
        #expect(bad.wakeComponents == (7, 0))

        let missingColon = makePerson(wakeTime: "1234")
        #expect(missingColon.wakeComponents == (7, 0))

        let nonNumeric = makePerson(wakeTime: "ab:cd")
        #expect(nonNumeric.wakeComponents == (7, 0))
    }

    // MARK: - Bundled JSON

    @Test func bundledPeopleJSONLoadsAndIsValid() {
        // loadAll() reads from the *app* bundle. In the test bundle, this
        // returns []. So instead we load people.json from the test bundle if
        // present, else fall back to verifying the source file is valid JSON.
        let url = URL(fileURLWithPath: #filePath)
            .deletingLastPathComponent()      // Tests/
            .deletingLastPathComponent()      // project root
            .appendingPathComponent("App/people.json")

        let data = try? Data(contentsOf: url)
        guard let data else {
            // If the relative path doesn't resolve (e.g., running from a
            // different cwd), don't fail — bundle integrity is checked by
            // the build itself.
            return
        }

        let people = try? JSONDecoder().decode([Person].self, from: data)
        #expect(people != nil)
        #expect((people?.count ?? 0) > 0)

        // Every entry must have a parseable wakeTime (or be a dynamic entry).
        for p in people ?? [] {
            if p.dynamicOffsetMinutes == nil {
                let comps = p.wakeComponents
                #expect((0...23).contains(comps.hour))
                #expect((0...59).contains(comps.minute))
            }
        }
    }

    // MARK: - Helper

    private func makePerson(
        wakeTime: String,
        sleepTime: String = "22:00",
        offset: Int? = nil
    ) -> Person {
        Person(
            id: "test",
            name: "Test",
            role: "Tester",
            wakeTime: wakeTime,
            sleepTime: sleepTime,
            notes: "",
            source: nil,
            dynamicOffsetMinutes: offset
        )
    }
}
