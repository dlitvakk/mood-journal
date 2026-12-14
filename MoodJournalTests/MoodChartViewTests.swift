import XCTest
@testable import MoodJournal

final class MoodChartViewTests: XCTestCase {
    private let calendar = TestSupport.calendar
    private let chartSize = CGRect(x: 0, y: 0, width: 320, height: 160)
    private let week = 7

    private func makeSUT(trackingLeaks: Bool = true) -> MoodChartView {
        let sut = MoodChartView(calendar: calendar, reduceMotion: { true })
        sut.frame = chartSize
        if trackingLeaks { trackForMemoryLeaks(sut) }
        return sut
    }

    private func days(_ averages: [Double?]) -> [DayAverage] {
        let lastDay = calendar.startOfDay(for: TestSupport.today)
        return averages.enumerated().map { index, average in
            let day = calendar.date(byAdding: .day, value: index - (averages.count - 1), to: lastDay)!
            return DayAverage(day: day, average: average)
        }
    }

    private func isDashed(_ bar: CAShapeLayer) -> Bool { bar.lineDashPattern != nil }

    func testDrawsOneBarPerDayWithDashedOutlinesForEmptyDays() {
        let sut = makeSUT()

        sut.update(days: days([3, nil, 4, 5, nil, 2, 1]), animated: false)
        sut.layoutIfNeeded()

        XCTAssertEqual(sut.bars.count, week)
        let emptyDays = 2
        XCTAssertEqual(sut.bars.filter(isDashed).count, emptyDays)
        XCTAssertTrue(sut.bars.filter(isDashed).allSatisfy { $0.fillColor == nil })
    }

    func testBarUsesTheNearestMoodColor() {
        let sut = makeSUT()

        sut.update(days: days([4.6]), animated: false)
        sut.layoutIfNeeded()

        let expected = Mood.great.color.resolvedColor(with: sut.traitCollection).cgColor
        XCTAssertEqual(sut.bars.first?.fillColor, expected)
    }

    func testHigherAveragesDrawTallerBars() {
        let sut = makeSUT()

        sut.update(days: days([1, 5]), animated: false)
        sut.layoutIfNeeded()

        let heights = sut.bars.map { $0.path?.boundingBox.height ?? 0 }
        XCTAssertGreaterThan(heights[1], heights[0])
        XCTAssertGreaterThan(heights[0], 0)
    }

    func testLargestTextSizeLeavesMostOfTheHeightToTheBars() {
        // The window keeps its subview until the test ends, so this test skips the leak check.
        let sut = makeSUT(trackingLeaks: false)
        let window = UIWindow(frame: chartSize)
        window.traitOverrides.preferredContentSizeCategory = .accessibilityExtraExtraExtraLarge
        window.addSubview(sut)
        window.isHidden = false
        addTeardownBlock { window.isHidden = true }
        let minimumPlotShare: CGFloat = 0.75

        sut.update(days: days(Array(repeating: Double(Mood.great.rawValue), count: week)), animated: false)
        sut.layoutIfNeeded()

        let tallest = sut.bars.map { $0.path?.boundingBox.height ?? 0 }.max() ?? 0
        XCTAssertGreaterThan(tallest, chartSize.height * minimumPlotShare)
    }

    func testWeekdayLabelsGrowWhenTheTextSizeChanges() {
        let sut = makeSUT(trackingLeaks: false)
        let window = UIWindow(frame: chartSize)
        window.traitOverrides.preferredContentSizeCategory = .extraSmall
        window.addSubview(sut)
        window.isHidden = false
        addTeardownBlock { window.isHidden = true }
        sut.update(days: days(Array(repeating: Double(Mood.good.rawValue), count: week)), animated: false)
        sut.layoutIfNeeded()

        window.traitOverrides.preferredContentSizeCategory = .extraExtraExtraLarge
        sut.layoutIfNeeded()

        let label = try? XCTUnwrap(sut.weekdayLabels.first)
        XCTAssertGreaterThanOrEqual(label?.frame.height ?? 0, label?.font.lineHeight ?? .infinity)
    }

    func testBarsGrowWhenAnimatedAndMotionIsAllowed() {
        let sut = MoodChartView(calendar: calendar, reduceMotion: { false })
        sut.frame = chartSize

        sut.update(days: days([3, 4]), animated: true)
        sut.layoutIfNeeded()

        XCTAssertTrue(sut.bars.allSatisfy { $0.animation(forKey: "grow") != nil })
    }

    func testBarsDoNotAnimateWithReduceMotion() {
        let sut = makeSUT()

        sut.update(days: days([3, 4]), animated: true)
        sut.layoutIfNeeded()

        XCTAssertTrue(sut.bars.allSatisfy { $0.animation(forKey: "grow") == nil })
    }

    func testVoiceOverSummarizesTheAverageMood() {
        let sut = makeSUT()

        sut.update(days: days([4, 4, 4, 4, 5, nil, nil]), animated: false)

        XCTAssertTrue(sut.isAccessibilityElement)
        XCTAssertEqual(sut.accessibilityIdentifier, "insights.chart")
        XCTAssertEqual(sut.accessibilityLabel, "Average mood over 7 days: Good")
    }

    func testVoiceOverSaysWhenThePeriodHasNoEntries() {
        let sut = makeSUT()

        sut.update(days: days(Array(repeating: nil, count: week)), animated: false)

        XCTAssertEqual(sut.accessibilityLabel, "No entries in the last 7 days")
    }

    func testUpdatingReplacesTheBars() {
        let sut = makeSUT()
        sut.update(days: days(Array(repeating: 3, count: week)), animated: false)

        sut.update(days: days(Array(repeating: 3, count: 30)), animated: true)
        sut.layoutIfNeeded()

        XCTAssertEqual(sut.bars.count, 30)
        XCTAssertEqual(sut.layer.sublayers?.compactMap { $0 as? CAShapeLayer }.count, 30)
    }
}
