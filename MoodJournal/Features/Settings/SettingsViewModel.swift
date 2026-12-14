import Combine
import Foundation

final class SettingsViewModel {
    struct State: Equatable {
        let isReminderOn: Bool
        let time: ReminderTime
    }

    enum Event: Equatable {
        case permissionDenied
    }

    private let store: SettingsStore
    private let scheduler: NotificationScheduling
    private let repository: MoodRepository
    private let stateSubject: CurrentValueSubject<State, Never>
    private let eventsSubject = PassthroughSubject<Event, Never>()

    init(store: SettingsStore, scheduler: NotificationScheduling, repository: MoodRepository) {
        self.store = store
        self.scheduler = scheduler
        self.repository = repository
        stateSubject = CurrentValueSubject(Self.state(from: store.reminder))
    }

    var statePublisher: AnyPublisher<State, Never> { stateSubject.eraseToAnyPublisher() }
    var eventsPublisher: AnyPublisher<Event, Never> { eventsSubject.eraseToAnyPublisher() }

    func setReminder(enabled: Bool) {
        guard enabled != store.reminder.isEnabled else { return }
        if enabled {
            scheduler.requestAuthorization { [weak self] granted in
                self?.finishTurningOn(granted: granted)
            }
        } else {
            save { $0.isEnabled = false }
            scheduler.cancelDailyReminder()
        }
    }

    func setReminderTime(_ time: ReminderTime) {
        save { $0.time = time }
        if store.reminder.isEnabled {
            scheduler.scheduleDailyReminder(at: time)
        }
    }

    func deleteAllEntries() {
        repository.deleteAll()
    }

    private func finishTurningOn(granted: Bool) {
        guard granted else {
            stateSubject.send(Self.state(from: store.reminder))
            eventsSubject.send(.permissionDenied)
            return
        }
        save { $0.isEnabled = true }
        scheduler.scheduleDailyReminder(at: store.reminder.time)
    }

    private func save(_ change: (inout ReminderSettings) -> Void) {
        var reminder = store.reminder
        change(&reminder)
        store.reminder = reminder
        stateSubject.send(Self.state(from: reminder))
    }

    private static func state(from reminder: ReminderSettings) -> State {
        State(isReminderOn: reminder.isEnabled, time: reminder.time)
    }
}
