import Foundation

struct AppDependencies {
    let repository: MoodRepository
    let calendar: Calendar
    let now: () -> Date

    init(repository: MoodRepository, calendar: Calendar = .current, now: @escaping () -> Date = Date.init) {
        self.repository = repository
        self.calendar = calendar
        self.now = now
    }

    static func make(arguments: [String] = ProcessInfo.processInfo.arguments,
                     calendar: Calendar = .current,
                     now: @escaping () -> Date = Date.init) -> AppDependencies {
        let isUITesting = arguments.contains("-uiTesting")
        let seed = isUITesting && arguments.contains("-seedSampleData")
        let entries = seed ? SampleData.entries(today: now(), calendar: calendar) : []
        let repository = InMemoryMoodRepository(entries: entries)
        return AppDependencies(repository: repository, calendar: calendar, now: now)
    }
}
