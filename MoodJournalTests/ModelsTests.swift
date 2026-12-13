import XCTest
@testable import MoodJournal

final class ModelsTests: XCTestCase {
    func testMoodsAreOrderedFromAwfulToGreat() {
        XCTAssertEqual(Mood.allCases, [.awful, .bad, .okay, .good, .great])
        XCTAssertTrue(Mood.awful < Mood.great)
        XCTAssertEqual(Mood.allCases.sorted(), Mood.allCases)
        XCTAssertEqual(Mood.allCases.map(\.rawValue), [1, 2, 3, 4, 5])
    }

    func testEveryMoodHasTitleSymbolAndColour() {
        for mood in Mood.allCases {
            XCTAssertFalse(mood.title.isEmpty)
            XCTAssertNotNil(UIImage(systemName: mood.symbolName), "Missing SF Symbol for \(mood)")
            _ = mood.color
        }
    }

    func testMoodTitlesAreUnique() {
        XCTAssertEqual(Set(Mood.allCases.map(\.title)).count, Mood.allCases.count)
    }

    func testMoodColoursDifferBetweenLightAndDarkMode() {
        let light = UITraitCollection(userInterfaceStyle: .light)
        let dark = UITraitCollection(userInterfaceStyle: .dark)
        for mood in Mood.allCases {
            XCTAssertNotEqual(mood.color.resolvedColor(with: light), mood.color.resolvedColor(with: dark))
        }
    }

    func testEveryTagHasTitleAndSymbol() {
        XCTAssertEqual(MoodTag.allCases.count, 8)
        for tag in MoodTag.allCases {
            XCTAssertFalse(tag.title.isEmpty)
            XCTAssertNotNil(UIImage(systemName: tag.symbolName), "Missing SF Symbol for \(tag)")
        }
    }

    func testTagRawValuesMatchTheAccessibilityContract() {
        XCTAssertEqual(Set(MoodTag.allCases.map(\.rawValue)),
                       ["sleep", "study", "work", "friends", "family", "sport", "health", "weather"])
    }

    func testEntryRoundTripsThroughJSON() throws {
        let original = TestSupport.entry(mood: .great, tags: [.sport, .sleep], note: "A note")
        let data = try JSONEncoder().encode(original)
        XCTAssertEqual(try JSONDecoder().decode(MoodEntry.self, from: data), original)
    }

    func testNoteLimitIs280() {
        XCTAssertEqual(MoodEntry.maxNoteLength, 280)
    }
}
