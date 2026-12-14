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

    private static func meanMood(_ entries: [MoodEntry]) -> Double {
        Double(entries.reduce(0) { $0 + $1.mood.rawValue }) / Double(entries.count)
    }
}
