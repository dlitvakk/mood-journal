import Combine
import XCTest
@testable import MoodJournal

final class InsightsViewModelTests: XCTestCase {
    private var cancellables = Set<AnyCancellable>()
    private let queue = DispatchQueue(label: "insights.view-model.tests")
    private let maxTopTags = 3

    override func tearDown() {
        cancellables.removeAll()
        super.tearDown()
    }

    private func makeSUT(entries: [MoodEntry] = []) -> (InsightsViewModel, InMemoryMoodRepository) {
        let repository = InMemoryMoodRepository(entries: entries)
        let sut = InsightsViewModel(repository: repository,
                                    calculator: InsightsCalculator(calendar: TestSupport.calendar),
                                    now: { TestSupport.today },
                                    queue: queue)
        trackForMemoryLeaks(sut)
        return (sut, repository)
    }

    private func states(of sut: InsightsViewModel) -> () -> [InsightsViewModel.State] {
        var received: [InsightsViewModel.State] = []
        sut.statePublisher.sink { received.append($0) }.store(in: &cancellables)
        return { received }
    }

    private func waitForState(of sut: InsightsViewModel,
                              where predicate: @escaping (InsightsViewModel.State) -> Bool,
                              file: StaticString = #filePath, line: UInt = #line) -> InsightsViewModel.State? {
        let found = expectation(description: "state")
        var match: InsightsViewModel.State?
        sut.statePublisher.first(where: predicate).sink { state in
            match = state
            found.fulfill()
        }.store(in: &cancellables)
        wait(for: [found], timeout: 2)
        return match
    }

    private func summary(_ state: InsightsViewModel.State?) -> InsightsViewModel.Summary? {
        if case .loaded(let summary) = state { return summary }
        return nil
    }

    private func isLoaded(_ state: InsightsViewModel.State) -> Bool { summary(state) != nil }

    func testStateIsLoadingUntilTheBackgroundQueueRuns() {
        queue.suspend()
        let (sut, _) = makeSUT(entries: [TestSupport.entry()])
        let received = states(of: sut)

        RunLoop.main.run(until: Date().addingTimeInterval(0.1))

        XCTAssertEqual(received(), [.loading])
        queue.resume()
    }

    func testNoEntriesGivesTheEmptyState() {
        let (sut, _) = makeSUT()

        XCTAssertEqual(waitForState(of: sut) { $0 != .loading }, .empty)
    }

    func testDefaultSummaryCoversTheLastWeek() {
        let entries = [TestSupport.entry(daysAgo: 0, mood: .great, tags: [.sport]),
                       TestSupport.entry(daysAgo: 1, mood: .great, tags: [.sport]),
                       TestSupport.entry(daysAgo: 2, mood: .bad, tags: [.sport])]
        let (sut, _) = makeSUT(entries: entries)

        let loaded = summary(waitForState(of: sut, where: isLoaded))

        XCTAssertEqual(loaded?.period, .week)
        XCTAssertEqual(loaded?.days.count, InsightsViewModel.Period.week.rawValue)
        XCTAssertEqual(loaded?.days.last?.average, 5)
        XCTAssertEqual(loaded?.streak, 3)
        XCTAssertEqual(loaded?.mostFrequentMood, .great)
        XCTAssertEqual(loaded?.topTags.map(\.tag), [.sport])
    }

    func testTopTagsAreCappedAtThree() {
        let manyTags: Set<MoodTag> = [.sleep, .study, .work, .friends]
        let entries = (0..<3).map { TestSupport.entry(daysAgo: $0, mood: .great, tags: manyTags) }
            + (0..<3).map { TestSupport.entry(daysAgo: $0, mood: .awful) }
        let (sut, _) = makeSUT(entries: entries)

        let loaded = summary(waitForState(of: sut, where: isLoaded))

        XCTAssertEqual(loaded?.topTags.count, maxTopTags)
    }

    func testOnlyOldEntriesStillGiveAnEmptyLoadedWeek() {
        let oldEntries = (0..<3).map { _ in TestSupport.entry(daysAgo: 20, mood: .good, tags: [.work]) }
        let (sut, _) = makeSUT(entries: oldEntries)

        let loaded = summary(waitForState(of: sut, where: isLoaded))

        XCTAssertEqual(loaded?.days.compactMap(\.average), [])
        XCTAssertEqual(loaded?.streak, 0)
        XCTAssertNil(loaded?.mostFrequentMood)
        XCTAssertEqual(loaded?.topTags, [])
    }

    func testSelectingMonthPublishesThirtyDays() {
        let (sut, _) = makeSUT(entries: [TestSupport.entry()])
        _ = waitForState(of: sut, where: isLoaded)

        sut.select(.month)

        let loaded = summary(waitForState(of: sut) { self.summary($0)?.period == .month })
        XCTAssertEqual(loaded?.days.count, InsightsViewModel.Period.month.rawValue)
    }

    func testAddingAnEntryPublishesANewSummary() {
        let (sut, repository) = makeSUT()
        _ = waitForState(of: sut) { $0 == .empty }

        repository.add(TestSupport.entry(mood: .awful))

        let loaded = summary(waitForState(of: sut, where: isLoaded))
        XCTAssertEqual(loaded?.mostFrequentMood, .awful)
    }

    func testStatesArriveOnTheMainThread() {
        let (sut, _) = makeSUT(entries: [TestSupport.entry()])
        let delivered = expectation(description: "loaded on main")
        sut.statePublisher.first(where: isLoaded).sink { _ in
            XCTAssertTrue(Thread.isMainThread)
            delivered.fulfill()
        }.store(in: &cancellables)

        wait(for: [delivered], timeout: 2)
    }
}
