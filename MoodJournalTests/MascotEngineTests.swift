import XCTest
@testable import MoodJournal

final class MascotEngineTests: XCTestCase {
    private var calendar: Calendar {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = TimeZone(secondsFromGMT: 2 * 3600)!
        return calendar
    }

    func testEachSavedMoodHasThePlannedReaction() {
        let engine = MascotEngine(pickIndex: { _ in 0 })
        let expectations: [(Mood, MascotAnimation)] = [
            (.awful, .shake), (.bad, .shake), (.okay, .droop), (.good, .bounce), (.great, .bounce)
        ]

        for (mood, animation) in expectations {
            let state = engine.reaction(to: mood)
            XCTAssertEqual(state.mood, mood)
            XCTAssertEqual(state.animation, animation)
        }
    }

    func testEachMoodUsesItsOwnThreePhrases() {
        var phrasesByMood: [Set<String>] = []
        for mood in Mood.allCases {
            let phrases = (0..<3).map { index in
                MascotEngine(pickIndex: { count in
                    XCTAssertEqual(count, 3)
                    return index
                }).reaction(to: mood).phrase
            }
            XCTAssertTrue(phrases.allSatisfy { !$0.isEmpty })
            XCTAssertEqual(Set(phrases).count, 3)
            phrasesByMood.append(Set(phrases))
        }
        XCTAssertEqual(Set(phrasesByMood.flatMap { $0 }).count, 15)
        XCTAssertEqual(MascotEngine(pickIndex: { _ in 0 }).reaction(to: .awful).phrase, "It happens. I’m here. 🫂")
    }

    func testInitialStateShowsGreetingWithNoEntryAndDoesNotPickAReaction() {
        let engine = MascotEngine(pickIndex: { _ in
            XCTFail("The greeting should not ask for a random phrase")
            return 0
        })

        XCTAssertEqual(
            engine.initialState(lastEntry: nil),
            MascotState(mood: nil, animation: .idle, phrase: "Hi, how are you?")
        )
    }

    func testRestoringAnEntryFromTodayReusesTheMoodWithoutReplayingItsAnimation() {
        let midnight = calendar.startOfDay(for: Date(timeIntervalSince1970: 1_766_000_000))
        let now = midnight.addingTimeInterval(5 * 60)
        let engine = MascotEngine(calendar: calendar, now: { now }, pickIndex: { _ in 1 })

        let state = engine.initialState(lastEntry: entry(mood: .good, date: midnight))

        XCTAssertEqual(state, MascotState(mood: .good, animation: .idle, phrase: engine.reaction(to: .good).phrase))
    }

    func testAnEntryOneSecondBeforeLocalMidnightDoesNotCarryOver() {
        let midnight = calendar.startOfDay(for: Date(timeIntervalSince1970: 1_766_000_000))
        let engine = MascotEngine(calendar: calendar, now: { midnight }, pickIndex: { _ in 2 })

        XCTAssertEqual(
            engine.initialState(lastEntry: entry(mood: .great, date: midnight.addingTimeInterval(-1))),
            engine.initialState(lastEntry: nil)
        )
    }

    private func entry(mood: Mood, date: Date) -> MoodEntry {
        MoodEntry(id: UUID(), date: date, mood: mood, tags: [], note: "")
    }
}
