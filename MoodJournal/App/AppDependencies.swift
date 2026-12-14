import Foundation

struct AppDependencies {
    let repository: MoodRepository
    let calendar: Calendar
    let now: () -> Date
    let settingsStore: SettingsStore
    let notifications: NotificationScheduling

    init(repository: MoodRepository,
         calendar: Calendar = .current,
         now: @escaping () -> Date = Date.init,
         settingsStore: SettingsStore = UserDefaultsSettingsStore(),
         notifications: NotificationScheduling = UserNotificationScheduler()) {
        self.repository = repository
        self.calendar = calendar
        self.now = now
        self.settingsStore = settingsStore
        self.notifications = notifications
    }

    static var defaultStorageURL: URL {
        FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0].appendingPathComponent("entries.json")
    }

    static func make(arguments: [String] = ProcessInfo.processInfo.arguments,
                     calendar: Calendar = .current,
                     now: @escaping () -> Date = Date.init,
                     storageURL: URL = AppDependencies.defaultStorageURL,
                     queue: DispatchQueue = DispatchQueue(label: "mood.repository.io")) -> AppDependencies {
        let isUITesting = arguments.contains("-uiTesting")
        let repository: MoodRepository
        let settingsStore: SettingsStore
        let notifications: NotificationScheduling
        if isUITesting {
            let seed = arguments.contains("-seedSampleData")
            repository = InMemoryMoodRepository(entries: seed ? SampleData.entries(today: now(), calendar: calendar) : [])
            settingsStore = InMemorySettingsStore()
            notifications = AlwaysGrantingNotificationScheduler()
        } else {
            repository = FileMoodRepository(fileURL: storageURL, queue: queue)
            settingsStore = UserDefaultsSettingsStore()
            notifications = UserNotificationScheduler()
        }
        return AppDependencies(repository: repository, calendar: calendar, now: now,
                               settingsStore: settingsStore, notifications: notifications)
    }
}
