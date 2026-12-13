import Foundation

enum SampleData {
    static func entries(today: Date, calendar: Calendar) -> [MoodEntry] {
        // (days ago, hour, mood, tags, note)
        let rows: [(Int, Int, Mood, Set<MoodTag>, String)] = [
            (0, 9, .good, [.sleep, .study], "Slept well, great morning lecture."),
            (0, 20, .great, [.sport, .friends], "A run, then dinner with friends."),
            (1, 12, .okay, [.work], ""),
            (2, 8, .bad, [.sleep, .weather], "Rain and too little sleep."),
            (2, 19, .okay, [.family], "A quiet evening at home."),
            (3, 10, .good, [.study, .friends], ""),
            (4, 18, .great, [.sport], "New personal best."),
            (5, 9, .awful, [.sleep, .health], "Not feeling well."),
            (6, 21, .okay, [.work, .weather], ""),
            (7, 11, .good, [.family, .friends], "Lunch with family."),
            (8, 8, .good, [.sleep, .sport], ""),
            (9, 15, .bad, [.study, .work], "Deadlines."),
            (10, 13, .okay, [.health], ""),
            (11, 17, .good, [.friends], "Coffee with a friend."),
            (12, 10, .great, [.sport, .sleep], "Wonderful morning."),
            (13, 20, .okay, [.family, .weather], "")
        ]
        let startOfToday = calendar.startOfDay(for: today)
        return rows.enumerated().compactMap { index, row in
            guard let day = calendar.date(byAdding: .day, value: -row.0, to: startOfToday),
                  let date = calendar.date(byAdding: .hour, value: row.1, to: day) else { return nil }
            return MoodEntry(id: stableID(index), date: date, mood: row.2, tags: row.3, note: row.4)
        }
    }

    private static func stableID(_ index: Int) -> UUID {
        UUID(uuidString: String(format: "00000000-0000-0000-0000-%012d", index + 1)) ?? UUID()
    }
}
