import XCTest
@testable import MoodJournal

final class InsightsCalculatorTests: XCTestCase {
    private let calendar = TestSupport.calendar
    private lazy var sut = InsightsCalculator(calendar: calendar)
    private let week = 7

    private func day(_ daysAgo: Int) -> Date {
        calendar.date(byAdding: .day, value: -daysAgo, to: calendar.startOfDay(for: TestSupport.today))!
    }

    private func entry(on date: Date, mood: Mood = .okay, tags: Set<MoodTag> = []) -> MoodEntry {
        MoodEntry(id: UUID(), date: date, mood: mood, tags: tags, note: "")
    }

    private func entry(daysAgo: Int, mood: Mood = .okay, tags: Set<MoodTag> = []) -> MoodEntry {
        TestSupport.entry(daysAgo: daysAgo, mood: mood, tags: tags)
    }

    // MARK: dailyAverages

    func testDailyAveragesAveragesSeveralEntriesOnOneDay() {
        let entries = [entry(daysAgo: 0, mood: .bad), entry(daysAgo: 0, mood: .great)]

        let averages = sut.dailyAverages(entries, days: week, endingAt: TestSupport.today)

        XCTAssertEqual(averages.last, DayAverage(day: day(0), average: 3.5))
    }

    func testDailyAveragesReturnsEveryDayOldestFirstWithNilForMissingDays() {
        let entries = [entry(daysAgo: 0, mood: .good), entry(daysAgo: 2, mood: .awful)]

        let averages = sut.dailyAverages(entries, days: 3, endingAt: TestSupport.today)

        XCTAssertEqual(averages, [
            DayAverage(day: day(2), average: 1),
            DayAverage(day: day(1), average: nil),
            DayAverage(day: day(0), average: 4)
        ])
    }

    func testDailyAveragesForNoEntriesIsAllNil() {
        let averages = sut.dailyAverages([], days: week, endingAt: TestSupport.today)

        XCTAssertEqual(averages.count, week)
        XCTAssertTrue(averages.allSatisfy { $0.average == nil })
    }

    func testDailyAveragesSplitsEntriesAtMidnight() {
        let midnight = day(0)
        let beforeMidnight = entry(on: midnight.addingTimeInterval(-30 * 60), mood: .awful)
        let afterMidnight = entry(on: midnight.addingTimeInterval(30 * 60), mood: .great)

        let averages = sut.dailyAverages([beforeMidnight, afterMidnight], days: 2, endingAt: TestSupport.today)

        XCTAssertEqual(averages.map(\.average), [1, 5])
    }

    func testDailyAveragesCrossesAMonthBoundaryWithoutGaps() {
        let decemberSecond = calendar.date(from: DateComponents(year: 2026, month: 12, day: 2, hour: 9))!
        let novemberThirty = calendar.date(from: DateComponents(year: 2026, month: 11, day: 30))!
        let expectedDays = (0..<3).map { calendar.date(byAdding: .day, value: $0, to: novemberThirty)! }

        let averages = sut.dailyAverages([], days: 3, endingAt: decemberSecond)

        XCTAssertEqual(averages.map(\.day), expectedDays)
    }

    func testDailyAveragesIgnoresEntriesOutsideTheWindow() {
        let tooOld = entry(daysAgo: 5, mood: .awful)
        let tomorrow = entry(on: calendar.date(byAdding: .day, value: 1, to: TestSupport.today)!, mood: .awful)
        let inside = entry(daysAgo: 0, mood: .great)

        let averages = sut.dailyAverages([tooOld, tomorrow, inside], days: 2, endingAt: TestSupport.today)

        XCTAssertEqual(averages.map(\.average), [nil, 5])
    }

    func testDailyAveragesForANonPositiveWindowIsEmpty() {
        XCTAssertEqual(sut.dailyAverages([entry(daysAgo: 0)], days: 0, endingAt: TestSupport.today), [])
        XCTAssertEqual(sut.dailyAverages([entry(daysAgo: 0)], days: -1, endingAt: TestSupport.today), [])
    }

    // MARK: streak

    func testStreakCountsConsecutiveDaysEndingToday() {
        let entries = [0, 1, 2, 4].map { entry(daysAgo: $0) }

        XCTAssertEqual(sut.streak(entries, today: TestSupport.today), 3)
    }

    func testStreakEndsYesterdayWhenNothingIsLoggedToday() {
        let entries = [1, 2].map { entry(daysAgo: $0) }

        XCTAssertEqual(sut.streak(entries, today: TestSupport.today), 2)
    }

    func testStreakIsZeroWhenTodayAndYesterdayAreEmpty() {
        let entries = [2, 3].map { entry(daysAgo: $0) }

        XCTAssertEqual(sut.streak(entries, today: TestSupport.today), 0)
    }

    func testStreakCountsADayWithSeveralEntriesOnce() {
        let entries = [entry(daysAgo: 0), entry(daysAgo: 0), entry(daysAgo: 0)]

        XCTAssertEqual(sut.streak(entries, today: TestSupport.today), 1)
    }

    func testStreakForNoEntriesIsZero() {
        XCTAssertEqual(sut.streak([], today: TestSupport.today), 0)
    }

    // MARK: mostFrequentMood

    func testMostFrequentMoodPicksTheMostCommonMood() {
        let moods: [Mood] = [.good, .bad, .good, .bad, .good]

        XCTAssertEqual(sut.mostFrequentMood(moods.map { entry(daysAgo: 0, mood: $0) }), .good)
    }

    func testMostFrequentMoodPrefersTheBetterMoodOnATie() {
        let moods: [Mood] = [.great, .bad, .bad, .great]

        XCTAssertEqual(sut.mostFrequentMood(moods.map { entry(daysAgo: 0, mood: $0) }), .great)
    }

    func testMostFrequentMoodForNoEntriesIsNil() {
        XCTAssertNil(sut.mostFrequentMood([]))
    }
}
