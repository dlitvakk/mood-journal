import XCTest
@testable import MoodJournal

final class InsightsCalculatorTests: XCTestCase {
    private let calendar = TestSupport.calendar
    private lazy var sut = InsightsCalculator(calendar: calendar)
    private let week = 7
    private let halfHour: TimeInterval = 30 * 60

    private func day(_ daysAgo: Int) -> Date {
        calendar.date(byAdding: .day, value: -daysAgo, to: calendar.startOfDay(for: TestSupport.today))!
    }

    private func entry(on date: Date, mood: Mood = .okay, tags: Set<MoodTag> = []) -> MoodEntry {
        MoodEntry(id: UUID(), date: date, mood: mood, tags: tags, note: "")
    }

    private func entry(daysAgo: Int, mood: Mood = .okay, tags: Set<MoodTag> = []) -> MoodEntry {
        TestSupport.entry(daysAgo: daysAgo, mood: mood, tags: tags)
    }

    private func entries(_ count: Int, mood: Mood, tags: Set<MoodTag>) -> [MoodEntry] {
        (0..<count).map { _ in entry(daysAgo: 0, mood: mood, tags: tags) }
    }

    /// Chile moves clocks from 00:00 to 01:00 on 2026-09-06, so that day has no midnight.
    private func santiagoCalculatorOnDayWithoutMidnight() -> (InsightsCalculator, today: Date) {
        var santiago = Calendar(identifier: .gregorian)
        santiago.timeZone = TimeZone(identifier: "America/Santiago")!
        let today = santiago.date(from: DateComponents(year: 2026, month: 9, day: 6, hour: 12))!
        return (InsightsCalculator(calendar: santiago), today)
    }

    private func santiagoEntries(endingAt today: Date, days: Int) -> [MoodEntry] {
        (0..<days).map { entry(on: today.addingTimeInterval(-Double($0) * 24 * 60 * 60)) }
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
        let beforeMidnight = entry(on: midnight.addingTimeInterval(-halfHour), mood: .awful)
        let afterMidnight = entry(on: midnight.addingTimeInterval(halfHour), mood: .great)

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

    func testDailyAveragesForOneEntry() {
        let averages = sut.dailyAverages([entry(daysAgo: 1, mood: .good)], days: 2, endingAt: TestSupport.today)

        XCTAssertEqual(averages.map(\.average), [4, nil])
    }

    func testDailyAveragesFindsEntriesBeforeADayWithoutMidnight() {
        let (santiagoSut, today) = santiagoCalculatorOnDayWithoutMidnight()
        let entries = santiagoEntries(endingAt: today, days: 3)

        let averages = santiagoSut.dailyAverages(entries, days: 3, endingAt: today)

        XCTAssertEqual(averages.map(\.average), [3, 3, 3])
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

    func testStreakForOneEntryToday() {
        XCTAssertEqual(sut.streak([entry(daysAgo: 0)], today: TestSupport.today), 1)
    }

    func testStreakIgnoresEntriesAfterToday() {
        let tomorrow = entry(on: calendar.date(byAdding: .day, value: 1, to: TestSupport.today)!)

        XCTAssertEqual(sut.streak([tomorrow], today: TestSupport.today), 0)
    }

    func testStreakContinuesAcrossADayWithoutMidnight() {
        let (santiagoSut, today) = santiagoCalculatorOnDayWithoutMidnight()

        XCTAssertEqual(santiagoSut.streak(santiagoEntries(endingAt: today, days: 3), today: today), 3)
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

    func testMostFrequentMoodForOneEntry() {
        XCTAssertEqual(sut.mostFrequentMood([entry(daysAgo: 0, mood: .bad)]), .bad)
    }

    func testMostFrequentMoodForNoEntriesIsNil() {
        XCTAssertNil(sut.mostFrequentMood([]))
    }

    // MARK: tagImpacts

    func testTagImpactsReturnsPositiveAndNegativeDeltasAgainstTheOverallMean() {
        let all = entries(3, mood: .great, tags: [.sport]) + entries(3, mood: .bad, tags: [.sleep])

        let impacts = sut.tagImpacts(all)

        XCTAssertEqual(impacts, [TagImpact(tag: .sleep, delta: -1.5), TagImpact(tag: .sport, delta: 1.5)])
    }

    func testTagImpactsSkipsATagOnFewerThanThreeEntries() {
        let all = entries(3, mood: .great, tags: [.sport]) + entries(2, mood: .awful, tags: [.work])

        XCTAssertEqual(sut.tagImpacts(all).map(\.tag), [.sport])
    }

    func testTagImpactsSortsByMagnitudeDescending() {
        // overall mean 3: sleep entries average 2 (delta -1), friends entries average 3.5 (delta +0.5)
        let all = entries(3, mood: .bad, tags: [.sleep])
            + entries(1, mood: .good, tags: [])
            + entries(2, mood: .okay, tags: [.friends])
            + entries(2, mood: .good, tags: [.friends])

        let impacts = sut.tagImpacts(all)

        XCTAssertEqual(impacts.map(\.tag), [.sleep, .friends])
        XCTAssertEqual(impacts.map(\.delta), [-1, 0.5])
    }

    func testTagImpactsKeepsTagOrderOnEqualMagnitude() {
        let all = entries(3, mood: .great, tags: [.weather, .study]) + entries(3, mood: .bad, tags: [])

        XCTAssertEqual(sut.tagImpacts(all).map(\.tag), [.study, .weather])
    }

    func testTagImpactsForOneEntryIsEmpty() {
        XCTAssertEqual(sut.tagImpacts([entry(daysAgo: 0, mood: .great, tags: [.sport])]), [])
    }

    func testTagImpactsForNoEntriesIsEmpty() {
        XCTAssertEqual(sut.tagImpacts([]), [])
    }
}
