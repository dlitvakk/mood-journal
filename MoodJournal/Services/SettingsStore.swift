import Foundation

struct ReminderTime: Equatable {
    var hour: Int
    var minute: Int

    static let evening = ReminderTime(hour: 20, minute: 0)

    var isValid: Bool {
        (0..<24).contains(hour) && (0..<60).contains(minute)
    }
}

struct ReminderSettings: Equatable {
    var isEnabled: Bool
    var time: ReminderTime

    static let `default` = ReminderSettings(isEnabled: false, time: .evening)
}

protocol SettingsStore: AnyObject {
    var reminder: ReminderSettings { get set }
}

final class InMemorySettingsStore: SettingsStore {
    var reminder: ReminderSettings

    init(reminder: ReminderSettings = .default) {
        self.reminder = reminder
    }
}

final class UserDefaultsSettingsStore: SettingsStore {
    private enum Key {
        static let enabled = "reminder.enabled"
        static let hour = "reminder.hour"
        static let minute = "reminder.minute"
    }

    private let defaults: UserDefaults

    init(defaults: UserDefaults = .standard) {
        self.defaults = defaults
    }

    var reminder: ReminderSettings {
        get {
            let saved = ReminderTime(hour: defaults.object(forKey: Key.hour) as? Int ?? ReminderTime.evening.hour,
                                     minute: defaults.object(forKey: Key.minute) as? Int ?? ReminderTime.evening.minute)
            return ReminderSettings(isEnabled: defaults.bool(forKey: Key.enabled),
                                    time: saved.isValid ? saved : .evening)
        }
        set {
            defaults.set(newValue.isEnabled, forKey: Key.enabled)
            defaults.set(newValue.time.hour, forKey: Key.hour)
            defaults.set(newValue.time.minute, forKey: Key.minute)
        }
    }
}
