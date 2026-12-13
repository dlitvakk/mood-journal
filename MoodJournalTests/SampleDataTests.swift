import XCTest
@testable import MoodJournal

final class SampleDataTests: XCTestCase {
    private let calendar = TestSupport.calendar
    private lazy var entries = SampleData.entries(today: TestSupport.today, calendar: calendar)

    func testCoversFourteenDistinctDays() {
        let days = Set(entries.map { calendar.startOfDay(for: $0.date) })
        XCTAssertEqual(days.count, 14)
    }

    func testNothingIsInTheFutureAndNothingOlderThanTwoWeeks() {
        let end = calendar.date(byAdding: .day, value: 1, to: calendar.startOfDay(for: TestSupport.today))!
        let start = calendar.date(byAdding: .day, value: -13, to: calendar.startOfDay(for: TestSupport.today))!
        XCTAssertTrue(entries.allSatisfy { $0.date >= start && $0.date < end })
    }

    func testUsesEveryMoodAndSeveralTags() {
        XCTAssertEqual(Set(entries.map(\.mood)), Set(Mood.allCases))
        XCTAssertGreaterThanOrEqual(Set(entries.flatMap(\.tags)).count, 6)
    }

    func testHasMoreThanOneEntryOnSomeDay() {
        let perDay = Dictionary(grouping: entries) { calendar.startOfDay(for: $0.date) }
        XCTAssertTrue(perDay.values.contains { $0.count > 1 })
    }

    func testIsDeterministicIncludingIds() {
        XCTAssertEqual(entries, SampleData.entries(today: TestSupport.today, calendar: calendar))
        XCTAssertEqual(Set(entries.map(\.id)).count, entries.count, "ids are unique")
    }

    func testNotesRespectTheLengthLimit() {
        XCTAssertTrue(entries.allSatisfy { $0.note.count <= MoodEntry.maxNoteLength })
    }
}
