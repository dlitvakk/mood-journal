import Combine
import XCTest
@testable import MoodJournal

final class SettingsViewModelTests: XCTestCase {
    private var cancellables = Set<AnyCancellable>()

    override func tearDown() {
        cancellables.removeAll()
        super.tearDown()
    }

    private struct Fixture {
        let sut: SettingsViewModel
        let store: InMemorySettingsStore
        let scheduler: FakeNotificationScheduler
        let repository: SpyMoodRepository
    }

    private func makeFixture(reminder: ReminderSettings = .default) -> Fixture {
        let store = InMemorySettingsStore(reminder: reminder)
        let scheduler = FakeNotificationScheduler()
        let repository = SpyMoodRepository()
        let sut = SettingsViewModel(store: store, scheduler: scheduler, repository: repository)
        trackForMemoryLeaks(sut)
        return Fixture(sut: sut, store: store, scheduler: scheduler, repository: repository)
    }

    private func states(of sut: SettingsViewModel) -> () -> [SettingsViewModel.State] {
        var received: [SettingsViewModel.State] = []
        sut.statePublisher.sink { received.append($0) }.store(in: &cancellables)
        return { received }
    }

    private func events(of sut: SettingsViewModel) -> () -> [SettingsViewModel.Event] {
        var received: [SettingsViewModel.Event] = []
        sut.eventsPublisher.sink { received.append($0) }.store(in: &cancellables)
        return { received }
    }

    func testInitialStateComesFromTheStore() {
        let fixture = makeFixture(reminder: ReminderSettings(isEnabled: true, time: ReminderTime(hour: 7, minute: 30)))
        let received = states(of: fixture.sut)
        XCTAssertEqual(received(), [SettingsViewModel.State(isReminderOn: true, time: ReminderTime(hour: 7, minute: 30))])
    }

    func testTurningOnWithPermissionSavesSchedulesAndPublishesOn() {
        let fixture = makeFixture()
        let received = states(of: fixture.sut)
        fixture.sut.setReminder(enabled: true)
        XCTAssertEqual(fixture.store.reminder, ReminderSettings(isEnabled: true, time: .evening))
        XCTAssertEqual(fixture.scheduler.scheduled, [.evening])
        XCTAssertEqual(received().last, SettingsViewModel.State(isReminderOn: true, time: .evening))
    }

    func testTurningOnWithoutPermissionKeepsItOffSchedulesNothingAndReportsTheDenial() {
        let fixture = makeFixture()
        fixture.scheduler.grants = false
        let receivedStates = states(of: fixture.sut)
        let receivedEvents = events(of: fixture.sut)
        fixture.sut.setReminder(enabled: true)
        XCTAssertFalse(fixture.store.reminder.isEnabled)
        XCTAssertEqual(fixture.scheduler.scheduled, [])
        XCTAssertEqual(receivedEvents(), [.permissionDenied])
        XCTAssertEqual(receivedStates().count, 2)
        XCTAssertEqual(receivedStates().last, SettingsViewModel.State(isReminderOn: false, time: .evening))
    }

    func testTurningOnWhileAlreadyOnDoesNothing() {
        let fixture = makeFixture(reminder: ReminderSettings(isEnabled: true, time: .evening))
        fixture.sut.setReminder(enabled: true)
        XCTAssertEqual(fixture.scheduler.authorizationRequests, 0)
        XCTAssertEqual(fixture.scheduler.scheduled, [])
    }

    func testTurningOffSavesAndCancelsAndKeepsTheTime() {
        let fixture = makeFixture(reminder: ReminderSettings(isEnabled: true, time: ReminderTime(hour: 6, minute: 45)))
        let received = states(of: fixture.sut)
        fixture.sut.setReminder(enabled: false)
        XCTAssertEqual(fixture.store.reminder, ReminderSettings(isEnabled: false, time: ReminderTime(hour: 6, minute: 45)))
        XCTAssertEqual(fixture.scheduler.cancelCount, 1)
        XCTAssertEqual(received().last, SettingsViewModel.State(isReminderOn: false, time: ReminderTime(hour: 6, minute: 45)))
    }

    func testTurningOffWhileAlreadyOffDoesNothing() {
        let fixture = makeFixture()
        fixture.sut.setReminder(enabled: false)
        XCTAssertEqual(fixture.scheduler.cancelCount, 0)
    }

    func testChangingTheTimeWhileOnSavesAndReschedules() {
        let fixture = makeFixture(reminder: ReminderSettings(isEnabled: true, time: .evening))
        let received = states(of: fixture.sut)
        fixture.sut.setReminderTime(ReminderTime(hour: 6, minute: 45))
        XCTAssertEqual(fixture.store.reminder.time, ReminderTime(hour: 6, minute: 45))
        XCTAssertEqual(fixture.scheduler.scheduled, [ReminderTime(hour: 6, minute: 45)])
        XCTAssertEqual(received().last?.time, ReminderTime(hour: 6, minute: 45))
    }

    func testChangingTheTimeWhileOffSavesWithoutScheduling() {
        let fixture = makeFixture()
        fixture.sut.setReminderTime(ReminderTime(hour: 9, minute: 0))
        XCTAssertEqual(fixture.store.reminder, ReminderSettings(isEnabled: false, time: ReminderTime(hour: 9, minute: 0)))
        XCTAssertEqual(fixture.scheduler.scheduled, [])
    }

    func testTurningOnLaterUsesTheTimeChosenWhileOff() {
        let fixture = makeFixture()
        fixture.sut.setReminderTime(ReminderTime(hour: 9, minute: 0))
        fixture.sut.setReminder(enabled: true)
        XCTAssertEqual(fixture.scheduler.scheduled, [ReminderTime(hour: 9, minute: 0)])
    }

    func testDeleteAllEntriesCallsTheRepositoryOnce() {
        let fixture = makeFixture()
        fixture.sut.deleteAllEntries()
        XCTAssertEqual(fixture.repository.deleteAllCount, 1)
    }

    func testLateAnswerAfterTheViewModelIsGoneDoesNothing() {
        let store = InMemorySettingsStore()
        let scheduler = FakeNotificationScheduler()
        scheduler.answersImmediately = false
        var sut: SettingsViewModel? = SettingsViewModel(store: store, scheduler: scheduler, repository: SpyMoodRepository())
        weak var weakSUT = sut
        sut?.setReminder(enabled: true)
        sut = nil
        XCTAssertNil(weakSUT)
        scheduler.pendingAnswers.forEach { $0(true) }
        XCTAssertFalse(store.reminder.isEnabled)
        XCTAssertEqual(scheduler.scheduled, [])
    }
}
