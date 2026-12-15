import Combine
import XCTest
@testable import MoodJournal

final class InsightsViewControllerTests: XCTestCase {
    private var cancellables = Set<AnyCancellable>()
    private let queue = DispatchQueue(label: "insights.view-controller.tests")
    private let calendar = TestSupport.calendar
    private let phoneScreen = CGRect(x: 0, y: 0, width: 390, height: 844)
    private let stateTimeout: TimeInterval = 2

    override func tearDown() {
        cancellables.removeAll()
        super.tearDown()
    }

    private struct Fixture {
        let sut: InsightsViewController
        let viewModel: InsightsViewModel
        let repository: InMemoryMoodRepository
    }

    private func makeFixture(entries: [MoodEntry] = []) -> Fixture {
        let repository = InMemoryMoodRepository(entries: entries)
        let viewModel = InsightsViewModel(repository: repository,
                                          calculator: InsightsCalculator(calendar: calendar),
                                          now: { TestSupport.today },
                                          queue: queue)
        let sut = InsightsViewController(viewModel: viewModel, calendar: calendar)
        trackForMemoryLeaks(sut)
        trackForMemoryLeaks(viewModel)
        sut.loadViewIfNeeded()
        sut.view.frame = phoneScreen
        return Fixture(sut: sut, viewModel: viewModel, repository: repository)
    }

    private func waitUntil(_ viewModel: InsightsViewModel, _ predicate: @escaping (InsightsViewModel.State) -> Bool) {
        let reached = expectation(description: "state")
        viewModel.statePublisher.first(where: predicate).sink { _ in reached.fulfill() }.store(in: &cancellables)
        wait(for: [reached], timeout: stateTimeout)
        RunLoop.main.run(until: Date())
    }

    private func isLoaded(_ state: InsightsViewModel.State) -> Bool {
        if case .loaded = state { return true }
        return false
    }

    private func view<T: UIView>(_ id: String, in sut: InsightsViewController, as type: T.Type = UIView.self) -> T? {
        func search(_ view: UIView) -> T? {
            if view.accessibilityIdentifier == id, let match = view as? T { return match }
            return view.subviews.lazy.compactMap(search).first
        }
        return search(sut.view)
    }

    private func isShown(_ view: UIView?) -> Bool {
        guard var current = view else { return false }
        while true {
            if current.isHidden { return false }
            guard let parent = current.superview else { return true }
            current = parent
        }
    }

    private func texts(in view: UIView?) -> [String] {
        guard let view else { return [] }
        let own = (view as? UILabel)?.text.map { [$0] } ?? []
        return own + view.subviews.flatMap(texts)
    }

    func testTitleIsInsights() {
        XCTAssertEqual(makeFixture().sut.title, "Insights")
    }

    func testNoEntriesShowsTheEmptyStateInsteadOfTheChart() {
        let fixture = makeFixture()

        waitUntil(fixture.viewModel) { $0 == .empty }

        XCTAssertTrue(isShown(view("insights.empty", in: fixture.sut)))
        XCTAssertFalse(isShown(view("insights.chart", in: fixture.sut)))
        XCTAssertEqual(view("insights.empty", in: fixture.sut)?.accessibilityLabel,
                       "Add a few entries to see your patterns")
    }

    func testFirstEntryReplacesTheEmptyStateWithTheChart() {
        let fixture = makeFixture()
        waitUntil(fixture.viewModel) { $0 == .empty }

        fixture.repository.add(TestSupport.entry(mood: .good))
        waitUntil(fixture.viewModel, isLoaded)

        XCTAssertFalse(isShown(view("insights.empty", in: fixture.sut)))
        XCTAssertTrue(isShown(view("insights.chart", in: fixture.sut)))
    }

    func testCardsDescribeStreakAndMostFrequentMood() {
        let fixture = makeFixture(entries: [TestSupport.entry(daysAgo: 0, mood: .great),
                                            TestSupport.entry(daysAgo: 1, mood: .great),
                                            TestSupport.entry(daysAgo: 2, mood: .bad)])

        waitUntil(fixture.viewModel, isLoaded)

        XCTAssertEqual(view("insights.streak", in: fixture.sut)?.accessibilityLabel, "Streak: 3 days")
        XCTAssertEqual(view("insights.topMood", in: fixture.sut)?.accessibilityLabel, "Most often: Great")
        XCTAssertEqual(view("insights.chart", in: fixture.sut)?.accessibilityLabel, "Average mood over 7 days: Good")
    }

    func testStreakOfOneDayIsSingular() {
        let fixture = makeFixture(entries: [TestSupport.entry(daysAgo: 0)])

        waitUntil(fixture.viewModel, isLoaded)

        XCTAssertEqual(view("insights.streak", in: fixture.sut)?.accessibilityLabel, "Streak: 1 day")
    }

    func testTagsCardListsSignedDeltasWithOneDecimal() {
        // overall mean 3.5: sport entries are great (+1.5), sleep entries are bad (−1.5)
        let entries = (0..<3).map { TestSupport.entry(daysAgo: $0, mood: .great, tags: [.sport]) }
            + (0..<3).map { TestSupport.entry(daysAgo: $0, mood: .bad, tags: [.sleep]) }
        let fixture = makeFixture(entries: entries)

        waitUntil(fixture.viewModel, isLoaded)

        XCTAssertEqual(texts(in: view("insights.tags", in: fixture.sut)),
                       ["What affects you", "Sleep −1.5", "Sport +1.5"])
    }

    func testDeltaTextRoundsBeforeChoosingTheSign() {
        XCTAssertEqual(InsightsViewController.deltaText(1.26), "+1.3")
        XCTAssertEqual(InsightsViewController.deltaText(-0.8), "−0.8")
        XCTAssertEqual(InsightsViewController.deltaText(-0.04), "0.0")
        XCTAssertEqual(InsightsViewController.deltaText(0), "0.0")
    }

    func testTagsCardShowsAHintWhenNoTagQualifies() {
        let fixture = makeFixture(entries: [TestSupport.entry(daysAgo: 0, tags: [.work])])

        waitUntil(fixture.viewModel, isLoaded)

        XCTAssertEqual(texts(in: view("insights.tags", in: fixture.sut)),
                       ["What affects you", "Tag a few entries to see what affects your mood"])
    }

    func testChoosingThirtyDaysRedrawsTheChartForAMonth() throws {
        let fixture = makeFixture(entries: [TestSupport.entry()])
        waitUntil(fixture.viewModel, isLoaded)
        let period = try XCTUnwrap(view("insights.period", in: fixture.sut, as: UISegmentedControl.self))

        period.selectedSegmentIndex = InsightsViewModel.Period.allCases.firstIndex(of: .month)!
        period.sendActions(for: .valueChanged)
        waitUntil(fixture.viewModel) { if case .loaded(let summary) = $0 { return summary.period == .month }; return false }

        let chart = try XCTUnwrap(view("insights.chart", in: fixture.sut, as: MoodChartView.self))
        XCTAssertEqual(chart.bars.count, InsightsViewModel.Period.month.rawValue)
        XCTAssertEqual(chart.accessibilityLabel, "Average mood over 30 days: Okay")
    }

    func testPeriodControlOffersBothPeriodsAndStartsOnSevenDays() throws {
        let period = try XCTUnwrap(view("insights.period", in: makeFixture().sut, as: UISegmentedControl.self))

        XCTAssertEqual(period.numberOfSegments, 2)
        XCTAssertEqual(period.titleForSegment(at: 0), "7 days")
        XCTAssertEqual(period.titleForSegment(at: 1), "30 days")
        XCTAssertEqual(period.selectedSegmentIndex, 0)
    }

    func testMascotsInInsightsDoNotReuseTheTodayIdentifier() {
        let fixture = makeFixture()
        waitUntil(fixture.viewModel) { $0 == .empty }

        XCTAssertNil(view("today.mascot", in: fixture.sut))
    }
}
