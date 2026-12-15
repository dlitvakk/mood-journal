import XCTest
import Combine
@testable import MoodJournal

final class HistoryViewModelTests: XCTestCase {
    private var subscriptions = Set<AnyCancellable>()

    func testGroupsEntriesByLocalCalendarDayAcrossMidnight() {
        let calendar = TestSupport.calendar
        let today = TestSupport.today
        let beforeMidnight = calendar.date(byAdding: .minute, value: -1, to: calendar.startOfDay(for: today))!
        let todayEntry = MoodEntry(id: UUID(), date: today, mood: .good, tags: [], note: "Today")
        let yesterdayEntry = MoodEntry(id: UUID(), date: beforeMidnight, mood: .bad, tags: [], note: "Yesterday")
        let repository = InMemoryMoodRepository(entries: [todayEntry, yesterdayEntry])
        let viewModel = HistoryViewModel(repository: repository, calendar: calendar, now: { today })

        XCTAssertEqual(viewModel.sections.map(\.title), ["Today", "Yesterday"])
        XCTAssertEqual(viewModel.sections.map { $0.entries.count }, [1, 1])
    }

    func testSearchIsCaseInsensitiveAndSearchAndMoodFilterCombine() {
        let repository = InMemoryMoodRepository(entries: [
            TestSupport.entry(mood: .great, note: "Morning Run"),
            TestSupport.entry(hoursAgo: 1, mood: .bad, note: "Morning meeting"),
            TestSupport.entry(daysAgo: 1, mood: .great, note: "Evening walk")
        ])
        let viewModel = HistoryViewModel(repository: repository, calendar: TestSupport.calendar,
                                         now: { TestSupport.today })
        let filtered = expectation(description: "debounced search applied")
        viewModel.$visibleEntries.dropFirst().sink { entries in
            if entries.count == 2 { filtered.fulfill() }
        }.store(in: &subscriptions)

        viewModel.search("MORNING")
        wait(for: [filtered], timeout: 2)
        XCTAssertEqual(Set(viewModel.visibleEntries.map(\.note)), ["Morning Run", "Morning meeting"])

        viewModel.filter(by: .great)
        XCTAssertEqual(viewModel.visibleEntries.map(\.note), ["Morning Run"])
    }

    func testDebouncePublishesOnlyLatestSearchValue() {
        let repository = InMemoryMoodRepository(entries: [
            TestSupport.entry(note: "first"),
            TestSupport.entry(hoursAgo: 1, note: "final")
        ])
        let viewModel = HistoryViewModel(repository: repository, calendar: TestSupport.calendar,
                                         now: { TestSupport.today })
        let applied = expectation(description: "latest query applied")
        viewModel.search("f")
        viewModel.search("fi")
        viewModel.search("final")
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.45) {
            XCTAssertEqual(viewModel.visibleEntries.map(\.note), ["final"])
            applied.fulfill()
        }
        wait(for: [applied], timeout: 2)
    }

    func testHistoryViewControllerIsReleased() {
        let repository = InMemoryMoodRepository()
        let viewModel = HistoryViewModel(repository: repository, calendar: TestSupport.calendar)
        var controller: HistoryViewController? = HistoryViewController(
            viewModel: viewModel, repository: repository, calendar: TestSupport.calendar
        )
        trackForMemoryLeaks(controller!)
        controller?.loadViewIfNeeded()
        controller = nil
    }

    func testViewModelIsReleased() {
        let repository = InMemoryMoodRepository()
        var viewModel: HistoryViewModel? = HistoryViewModel(repository: repository, calendar: TestSupport.calendar)
        trackForMemoryLeaks(viewModel!)
        viewModel = nil
    }
}
