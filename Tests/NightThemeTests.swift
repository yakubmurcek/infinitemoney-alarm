import Foundation
import SwiftUI
import Testing
@testable import SleepLikeCEO

struct NightThemeTests {

    // MARK: - personAccent band mapping

    @Test func violetForVeryEarlyWake() {
        let p = makePerson(wakeTime: "00:00")
        let a = personAccent(for: p)
        #expect(a.primary == .accentViolet)
        #expect(a.secondary == .nebulaMagenta)
    }

    @Test func violetUpToButNotIncludingFour() {
        let a = personAccent(for: makePerson(wakeTime: "03:59"))
        #expect(a.primary == .accentViolet)
    }

    @Test func roseStartsAtFour() {
        let a = personAccent(for: makePerson(wakeTime: "04:00"))
        #expect(a.primary == .accentRose)
    }

    @Test func roseAtFourThirty() {
        let a = personAccent(for: makePerson(wakeTime: "04:30"))
        #expect(a.primary == .accentRose)
    }

    @Test func roseUpToButNotIncludingFiveThirty() {
        let a = personAccent(for: makePerson(wakeTime: "05:29"))
        #expect(a.primary == .accentRose)
    }

    @Test func amberStartsAtFiveThirty() {
        let a = personAccent(for: makePerson(wakeTime: "05:30"))
        #expect(a.primary == .accentAmber)
    }

    @Test func amberAtSixThirty() {
        let a = personAccent(for: makePerson(wakeTime: "06:30"))
        #expect(a.primary == .accentAmber)
    }

    @Test func amberUpToButNotIncludingSeven() {
        let a = personAccent(for: makePerson(wakeTime: "06:59"))
        #expect(a.primary == .accentAmber)
    }

    @Test func peachStartsAtSeven() {
        let a = personAccent(for: makePerson(wakeTime: "07:00"))
        #expect(a.primary == .accentPeach)
    }

    @Test func peachAtSevenThirty() {
        let a = personAccent(for: makePerson(wakeTime: "07:30"))
        #expect(a.primary == .accentPeach)
    }

    @Test func peachForLateMorningWake() {
        // Outside the curated band but still within the function's domain.
        let a = personAccent(for: makePerson(wakeTime: "10:00"))
        #expect(a.primary == .accentPeach)
    }

    // MARK: - Signature integrity

    @Test func signatureFieldsAreAllPopulated() {
        // Every accent must produce a primary/secondary/glow/floor.
        // Using a sample from each band.
        for time in ["02:00", "04:30", "06:00", "07:45"] {
            let a = personAccent(for: makePerson(wakeTime: time))
            // Colors aren't directly inspectable, but we can check that
            // the accessors don't crash and don't equal `.clear`.
            #expect(a.primary != Color.clear)
            #expect(a.secondary != Color.clear)
            #expect(a.glow != Color.clear)
            #expect(a.floor != Color.clear)
        }
    }

    // MARK: - Helper

    private func makePerson(wakeTime: String) -> Person {
        Person(
            id: "t",
            name: "T",
            role: "T",
            wakeTime: wakeTime,
            sleepTime: "22:00",
            notes: "",
            source: nil,
            dynamicOffsetMinutes: nil
        )
    }
}
