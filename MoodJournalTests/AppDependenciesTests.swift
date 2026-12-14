import Combine
import XCTest
@testable import MoodJournal

final class AppDependenciesTests: XCTestCase {
    private var folder: URL!
    private var queue: DispatchQueue!

    override func setUpWithError() throws {
        try super.setUpWithError()
        folder = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString, isDirectory: true)
        queue = DispatchQueue(label: "test.app.dependencies.io")
    }

    override func tearDownWithError() throws {
        try? FileManager.default.removeItem(at: folder)
        queue = nil
        try super.tearDownWithError()
    }

    private var storageURL: URL { folder.appendingPathComponent("entries.json") }

    private func makeDependencies(arguments: [String]) -> AppDependencies {
        let dependencies = AppDependencies.make(arguments: arguments, calendar: TestSupport.calendar,
                                                now: { TestSupport.today }, storageURL: storageURL, queue: queue)
        trackForMemoryLeaks(dependencies.repository)
        return dependencies
    }

    private func entries(from dependencies: AppDependencies) -> [MoodEntry] {
        var result: [MoodEntry] = []
        dependencies.repository.entriesPublisher.sink { result = $0 }.cancel()
        return result
    }

    func testNormalLaunchStartsEmptyWhenNoFileExists() {
        XCTAssertTrue(entries(from: makeDependencies(arguments: [])).isEmpty)
    }

    func testNormalLaunchUsesTheFileBackedRepository() {
        XCTAssertTrue(makeDependencies(arguments: []).repository is FileMoodRepository)
    }

    func testNormalLaunchKeepsDataForTheNextLaunch() {
        let entry = TestSupport.entry(mood: .good, note: "Kept")
        makeDependencies(arguments: []).repository.add(entry)
        queue.sync {}
        XCTAssertEqual(entries(from: makeDependencies(arguments: [])), [entry])
    }

    func testDefaultStorageIsEntriesJsonInDocuments() throws {
        let documents = try XCTUnwrap(FileManager.default.urls(for: .documentDirectory, in: .userDomainMask).first)
        XCTAssertEqual(AppDependencies.defaultStorageURL, documents.appendingPathComponent("entries.json"))
    }

    func testUITestingLaunchIsInMemoryAndNeverCreatesTheFile() {
        let dependencies = makeDependencies(arguments: ["-uiTesting"])
        XCTAssertTrue(dependencies.repository is InMemoryMoodRepository)
        dependencies.repository.add(TestSupport.entry())
        queue.sync {}
        XCTAssertFalse(FileManager.default.fileExists(atPath: storageURL.path))
    }

    func testUITestingLaunchStartsEmpty() {
        XCTAssertTrue(entries(from: makeDependencies(arguments: ["-uiTesting"])).isEmpty)
    }

    func testUITestingWithSeedFillsSampleData() {
        let dependencies = makeDependencies(arguments: ["-uiTesting", "-seedSampleData"])
        XCTAssertEqual(entries(from: dependencies).count,
                       SampleData.entries(today: TestSupport.today, calendar: TestSupport.calendar).count)
    }

    func testSeedFlagAloneIsIgnoredOutsideUITesting() {
        XCTAssertTrue(entries(from: makeDependencies(arguments: ["-seedSampleData"])).isEmpty)
    }

    func testClockAndCalendarAreInjected() {
        let dependencies = makeDependencies(arguments: [])
        XCTAssertEqual(dependencies.now(), TestSupport.today)
        XCTAssertEqual(dependencies.calendar, TestSupport.calendar)
    }

    func testNormalLaunchUsesTheSavedSettingsAndTheSystemScheduler() {
        let dependencies = makeDependencies(arguments: [])
        XCTAssertTrue(dependencies.settingsStore is UserDefaultsSettingsStore)
        XCTAssertTrue(dependencies.notifications is UserNotificationScheduler)
    }

    func testUITestingUsesInMemorySettingsAndASchedulerThatNeverAsksTheSystem() {
        let dependencies = makeDependencies(arguments: ["-uiTesting"])
        XCTAssertTrue(dependencies.settingsStore is InMemorySettingsStore)
        XCTAssertTrue(dependencies.notifications is AlwaysGrantingNotificationScheduler)
    }

    func testCreatingWithOnlyARepositoryStillProvidesSettingsAndAScheduler() {
        let dependencies = AppDependencies(repository: InMemoryMoodRepository())
        XCTAssertEqual(dependencies.settingsStore.reminder.time, .evening)
        XCTAssertNotNil(dependencies.notifications)
    }
}
