import Foundation
@testable import MoodJournal

enum TestSupport {
    static var calendar: Calendar {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = TimeZone(secondsFromGMT: 0)!
        return calendar
    }

    static let today: Date = {
        var parts = DateComponents()
        parts.year = 2026; parts.month = 12; parts.day = 13; parts.hour = 12
        return calendar.date(from: parts)!
    }()

    static func entry(id: UUID = UUID(),
                      daysAgo: Int = 0,
                      hoursAgo: Int = 0,
                      mood: Mood = .okay,
                      tags: Set<MoodTag> = [],
                      note: String = "") -> MoodEntry {
        let date = calendar.date(byAdding: .hour, value: -(daysAgo * 24 + hoursAgo), to: today)!
        return MoodEntry(id: id, date: date, mood: mood, tags: tags, note: note)
    }
}
