import Foundation
import Testing
@testable import SleepLikeCEO

struct PersonTests {

    // MARK: - Shipped roster

    /// Every shipped person rings at a real clock time and names where that
    /// time comes from (docs/growth/slideshows/README.md lists the URLs).
    @Test func shippedRosterIsWellFormed() throws {
        let url = try #require(Bundle.main.url(forResource: "people", withExtension: "json"))
        let people = try JSONDecoder().decode([Person].self, from: Data(contentsOf: url))
        let roster = people.filter { $0.dynamicOffsetMinutes == nil }
        #expect(!roster.isEmpty)
        #expect(Set(people.map(\.id)).count == people.count)
        for person in roster {
            #expect(Person.components(from: person.wakeTime) != nil, "\(person.id) wake time")
            #expect(Person.components(from: person.sleepTime) != nil, "\(person.id) bedtime")
            #expect(!person.notes.isEmpty, "\(person.id) habit")
            #expect(person.source?.isEmpty == false, "\(person.id) source")
        }
        #expect(Person.inWakeOrder(people).map(\.id) == people.map(\.id), "people.json is kept in wake order")
    }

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

    /// Resolves against a fixed instant. Reading the clock twice, once for
    /// the expectation and once inside `wakeComponents`, flaked whenever the
    /// two reads straddled an hour (the hour differed) or :59 -> :00 (the
    /// one-minute slack saw a difference of 59).
    @Test func dynamicEntryReflectsCurrentTimePlusOffset() {
        let p = makePerson(wakeTime: "00:00", offset: 60)
        var comps = DateComponents()
        comps.year = 2026; comps.month = 9; comps.day = 11
        comps.hour = 23; comps.minute = 59; comps.second = 30
        let now = Calendar.current.date(from: comps)!

        let wake = p.resolvedWake(now: now)
        #expect(wake.hour == 0)
        #expect(wake.minute == 59)
        #expect(wake.display == "00:59")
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
        // The copy the app actually ships, read from the host app's bundle.
        // A `#filePath` path pointed at the Mac's disk, so on the iPhone (the
        // only device these tests run on) the file never opened and the test
        // always failed. Missing from the bundle is a real failure too.
        let url = try #require(Bundle.main.url(forResource: "people", withExtension: "json"))

        let data = try Data(contentsOf: url)
        let people = try JSONDecoder().decode([Person].self, from: data)
        #expect(people.count > 0)

        // The alarm slot is derived from the id, so two entries sharing one
        // would overwrite each other's alarms.
        #expect(Set(people.map(\.id)).count == people.count, "Duplicate ids in people.json")

        // The strict parse, not `wakeComponents`: that one falls back to 07:00
        // on a typo, so a range check on its result could never fail.
        for p in people where p.dynamicOffsetMinutes == nil {
            #expect(Person.components(from: p.wakeTime) != nil, "\(p.id): wakeTime \(p.wakeTime)")
            #expect(Person.components(from: p.sleepTime) != nil, "\(p.id): sleepTime \(p.sleepTime)")
        }
    }

    // MARK: - List order

    @Test func listIsInWakeOrderWithDynamicEntriesPinnedFirst() {
        let people = [
            makePerson(id: "iger", wakeTime: "04:15"),
            makePerson(id: "nooyi", wakeTime: "04:00"),
            makePerson(id: "gates", wakeTime: "07:00"),
            makePerson(id: "test", wakeTime: "00:00", offset: 2),
            makePerson(id: "bezos", wakeTime: "07:00"),
            makePerson(id: "cook", wakeTime: "03:45"),
        ]
        let ids = Person.inWakeOrder(people).map(\.id)
        // Equal times keep their file order: gates before bezos.
        #expect(ids == ["test", "cook", "nooyi", "iger", "gates", "bezos"])
    }

    // MARK: - Dynamic offset resolves against the caller's clock

    /// Regression test for a stale list: the wake label was computed once at
    /// launch, so a `dynamicOffsetMinutes` profile kept showing its launch-time
    /// value in the list while the detail screen, which resolves on open,
    /// showed the real one. Both screens now pass an explicit `now`.
    @Test func dynamicWakeFollowsTheSuppliedNow() {
        let person = makePerson(wakeTime: "07:00", offset: 2)
        var comps = DateComponents()
        comps.year = 2026; comps.month = 9; comps.day = 11
        comps.hour = 8; comps.minute = 0
        let base = Calendar.current.date(from: comps)!

        #expect(person.resolvedWake(now: base).display == "08:02")
        #expect(person.resolvedWake(now: base.addingTimeInterval(600)).display == "08:12")
    }

    @Test func staticWakeIgnoresNow() {
        let person = makePerson(wakeTime: "04:30")
        let a = person.resolvedWake(now: Date())
        let b = person.resolvedWake(now: Date().addingTimeInterval(7200))
        #expect(a.display == "04:30")
        #expect(b.display == "04:30")
    }

    // MARK: - components(from:) reports absence instead of guessing

    /// Anything that displays a derived value needs the strict parse: a profile
    /// with no sleep time must show "--", not a sleep window computed from the
    /// 22:00 fallback, which reads as a real measurement.
    @Test func componentsReturnsNilForNonTimes() {
        #expect(Person.components(from: "--:--") == nil)
        #expect(Person.components(from: "garbage") == nil)
        #expect(Person.components(from: "25:00") == nil)
        #expect(Person.components(from: "07:60") == nil)
        #expect(Person.components(from: "") == nil)
    }

    @Test func componentsParsesRealTimes() {
        #expect(Person.components(from: "00:00")! == (0, 0))
        #expect(Person.components(from: "23:59")! == (23, 59))
        #expect(Person.components(from: "07:05")! == (7, 5))
    }

    // MARK: - Helper

    private func makePerson(
        id: String = "test",
        wakeTime: String,
        sleepTime: String = "22:00",
        offset: Int? = nil
    ) -> Person {
        Person(
            id: id,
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
