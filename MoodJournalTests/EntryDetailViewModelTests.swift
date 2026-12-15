import XCTest
@testable import MoodJournal

final class EntryDetailViewModelTests: XCTestCase {
    func testChangesAreDetectedAndSavingUpdatesTheEntry() {
        let original = TestSupport.entry(mood: .okay, tags: [.study], note: "Original")
        let repository = InMemoryMoodRepository(entries: [original])
        let viewModel = EntryDetailViewModel(entry: original, repository: repository)

        XCTAssertFalse(viewModel.hasChanges)
        viewModel.select(mood: .great)
        viewModel.toggle(tag: .sport)
        viewModel.setNote("Updated note")
        XCTAssertTrue(viewModel.hasChanges)

        viewModel.save()

        var updated: MoodEntry?
        let subscription = repository.entriesPublisher.sink { updated = $0.first }
        XCTAssertEqual(updated?.mood, .great)
        XCTAssertEqual(updated?.tags, [.study, .sport])
        XCTAssertEqual(updated?.note, "Updated note")
        XCTAssertFalse(viewModel.hasChanges)
        withExtendedLifetime(subscription) {}
    }

    func testDeleteRemovesTheEntry() {
        let entry = TestSupport.entry()
        let repository = InMemoryMoodRepository(entries: [entry])
        let viewModel = EntryDetailViewModel(entry: entry, repository: repository)
        viewModel.delete()

        var entries: [MoodEntry] = [entry]
        let subscription = repository.entriesPublisher.sink { entries = $0 }
        XCTAssertTrue(entries.isEmpty)
        withExtendedLifetime(subscription) {}
    }

    func testDetailViewControllerIsReleased() {
        let repository = InMemoryMoodRepository()
        var controller: EntryDetailViewController? = EntryDetailViewController(
            viewModel: EntryDetailViewModel(entry: TestSupport.entry(), repository: repository),
            calendar: TestSupport.calendar
        )
        trackForMemoryLeaks(controller!)
        controller?.loadViewIfNeeded()
        controller = nil
    }

    func testViewModelIsReleased() {
        let repository = InMemoryMoodRepository()
        var viewModel: EntryDetailViewModel? = EntryDetailViewModel(entry: TestSupport.entry(), repository: repository)
        trackForMemoryLeaks(viewModel!)
        viewModel = nil
    }
}
