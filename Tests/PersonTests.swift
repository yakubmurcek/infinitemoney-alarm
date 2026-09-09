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

    @Test func wakeComponentsFallsBackForOutOfRangeTime() {
        // Two integers separated by a colon is not automatically a time.
        // Passing these through would build a schedule the daemon rejects.
        #expect(makePerson(wakeTime: "25:00").wakeComponents == (7, 0))
        #expect(makePerson(wakeTime: "24:00").wakeComponents == (7, 0))
        #expect(makePerson(wakeTime: "07:60").wakeComponents == (7, 0))
        #expect(makePerson(wakeTime: "-1:30").wakeComponents == (7, 0))
        #expect(makePerson(wakeTime: "07:-5").wakeComponents == (7, 0))
    }

    @Test func sleepTimeFallbackAlsoRejectsOutOfRange() {
        #expect(Person.parseHHMM("99:99", fallback: (22, 0)) == (22, 0))
        #expect(Person.parseHHMM("21:30", fallback: (22, 0)) == (21, 30))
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

    @Test func bundledPeopleJSONLoadsAndIsValid() throws {
        // #filePath is stable: the test source lives at Tests/PersonTests.swift,
        // so people.json is always two levels up + App/people.json. If it
        // doesn't resolve, that's a real failure — not a "skip silently."
        let url = URL(fileURLWithPath: #filePath)
            .deletingLastPathComponent()      // Tests/
            .deletingLastPathComponent()      // project root
            .appendingPathComponent("App/people.json")

        let data = try Data(contentsOf: url)
        let people = try JSONDecoder().decode([Person].self, from: data)
        #expect(people.count > 0)

        for p in people {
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
