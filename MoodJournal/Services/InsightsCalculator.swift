import Foundation

struct DayAverage: Equatable {
    let day: Date
    let average: Double?
}

struct InsightsCalculator {
    let calendar: Calendar

    func dailyAverages(_ entries: [MoodEntry], days: Int, endingAt today: Date) -> [DayAverage] {
        guard days > 0 else { return [] }
        let byDay = Dictionary(grouping: entries) { calendar.startOfDay(for: $0.date) }
        let lastDay = calendar.startOfDay(for: today)
        return (0..<days).reversed().map { daysBack in
            let day = calendar.date(byAdding: .day, value: -daysBack, to: lastDay)!
            return DayAverage(day: day, average: byDay[day].map(Self.meanMood))
        }
    }

    func streak(_ entries: [MoodEntry], today: Date) -> Int {
        let loggedDays = Set(entries.map { calendar.startOfDay(for: $0.date) })
        var day = calendar.startOfDay(for: today)
        if !loggedDays.contains(day) {
            day = calendar.date(byAdding: .day, value: -1, to: day)!
        }
        var count = 0
        while loggedDays.contains(day) {
            count += 1
            day = calendar.date(byAdding: .day, value: -1, to: day)!
        }
        return count
    }

    func mostFrequentMood(_ entries: [MoodEntry]) -> Mood? {
        let counts = Dictionary(grouping: entries, by: \.mood).mapValues(\.count)
        return counts.max { ($0.value, $0.key) < ($1.value, $1.key) }?.key
    }

    private static func meanMood(_ entries: [MoodEntry]) -> Double {
        Double(entries.reduce(0) { $0 + $1.mood.rawValue }) / Double(entries.count)
    }
}
