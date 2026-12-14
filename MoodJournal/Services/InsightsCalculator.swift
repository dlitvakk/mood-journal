import Foundation

struct DayAverage: Equatable {
    let day: Date
    let average: Double?
}

struct TagImpact: Equatable {
    let tag: MoodTag
    let delta: Double
}

struct InsightsCalculator {
    static let minimumEntriesPerTag = 3

    let calendar: Calendar

    func dailyAverages(_ entries: [MoodEntry], days: Int, endingAt today: Date) -> [DayAverage] {
        guard days > 0 else { return [] }
        let byDay = Dictionary(grouping: entries) { calendar.startOfDay(for: $0.date) }
        let lastDay = calendar.startOfDay(for: today)
        return (0..<days).reversed().map { daysBack in
            let day = self.day(daysBack, before: lastDay)
            return DayAverage(day: day, average: byDay[day].map(Self.meanMood))
        }
    }

    func streak(_ entries: [MoodEntry], today: Date) -> Int {
        let loggedDays = Set(entries.map { calendar.startOfDay(for: $0.date) })
        var day = calendar.startOfDay(for: today)
        if !loggedDays.contains(day) {
            day = self.day(1, before: day)
        }
        var count = 0
        while loggedDays.contains(day) {
            count += 1
            day = self.day(1, before: day)
        }
        return count
    }

    func mostFrequentMood(_ entries: [MoodEntry]) -> Mood? {
        let counts = Dictionary(grouping: entries, by: \.mood).mapValues(\.count)
        return counts.max { ($0.value, $0.key) < ($1.value, $1.key) }?.key
    }

    func tagImpacts(_ entries: [MoodEntry]) -> [TagImpact] {
        guard !entries.isEmpty else { return [] }
        let overall = Self.meanMood(entries)
        let impacts = MoodTag.allCases.compactMap { tag -> TagImpact? in
            let tagged = entries.filter { $0.tags.contains(tag) }
            guard tagged.count >= Self.minimumEntriesPerTag else { return nil }
            return TagImpact(tag: tag, delta: Self.meanMood(tagged) - overall)
        }
        // Equal magnitudes keep the MoodTag.allCases order.
        return impacts.enumerated()
            .sorted { (abs($0.element.delta), -$0.offset) > (abs($1.element.delta), -$1.offset) }
            .map(\.element)
    }

    // Re-taking startOfDay matters where daylight saving skips midnight: there the day starts at 01:00.
    private func day(_ count: Int, before day: Date) -> Date {
        calendar.startOfDay(for: calendar.date(byAdding: .day, value: -count, to: day)!)
    }

    private static func meanMood(_ entries: [MoodEntry]) -> Double {
        Double(entries.reduce(0) { $0 + $1.mood.rawValue }) / Double(entries.count)
    }
}
