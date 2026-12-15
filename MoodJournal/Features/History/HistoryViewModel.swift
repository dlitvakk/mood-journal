import Combine
import Foundation

struct HistorySection: Equatable, Identifiable {
    let id: Date
    let title: String
    let entries: [MoodEntry]
}

final class HistoryViewModel {
    enum MoodFilter: Int, CaseIterable {
        case all, awful, bad, okay, good, great

        var mood: Mood? {
            guard self != .all else { return nil }
            return Mood(rawValue: rawValue)
        }

        var title: String { mood?.title ?? "All" }
    }

    @Published private(set) var sections: [HistorySection] = []
    @Published private(set) var visibleEntries: [MoodEntry] = []
    @Published private(set) var isEmpty = true

    private let calendar: Calendar
    private let now: () -> Date
    private let searchSubject = PassthroughSubject<String, Never>()
    private var allEntries: [MoodEntry] = []
    private var searchText = ""
    private var moodFilter: MoodFilter = .all
    private var subscriptions = Set<AnyCancellable>()

    init(repository: MoodRepository,
         calendar: Calendar,
         now: @escaping () -> Date = Date.init,
         scheduler: DispatchQueue = .main) {
        self.calendar = calendar
        self.now = now

        repository.entriesPublisher
            .sink { [weak self] entries in
                self?.allEntries = entries
                self?.applyFilters()
            }
            .store(in: &subscriptions)

        searchSubject
            .map { $0.trimmingCharacters(in: .whitespacesAndNewlines) }
            .removeDuplicates()
            .debounce(for: .milliseconds(300), scheduler: scheduler)
            .sink { [weak self] query in
                guard let self else { return }
                self.searchText = query
                self.applyFilters()
            }
            .store(in: &subscriptions)
    }

    func search(_ text: String) {
        searchSubject.send(text)
    }

    func filter(by filter: MoodFilter) {
        guard moodFilter != filter else { return }
        moodFilter = filter
        applyFilters()
    }

    private func applyFilters() {
        let query = searchText.folding(options: [.caseInsensitive, .diacriticInsensitive], locale: .current)
        let filtered = allEntries.filter { entry in
            let matchesQuery = query.isEmpty ||
                entry.note.folding(options: [.caseInsensitive, .diacriticInsensitive], locale: .current).contains(query)
            let matchesMood = moodFilter.mood.map { entry.mood == $0 } ?? true
            return matchesQuery && matchesMood
        }
        visibleEntries = filtered
        isEmpty = filtered.isEmpty
        sections = Self.makeSections(filtered, calendar: calendar, today: now())
    }

    private static func makeSections(_ entries: [MoodEntry], calendar: Calendar, today: Date) -> [HistorySection] {
        let grouped = Dictionary(grouping: entries) { calendar.startOfDay(for: $0.date) }
        let todayStart = calendar.startOfDay(for: today)
        let yesterdayStart = calendar.date(byAdding: .day, value: -1, to: todayStart)!
        return grouped.keys.sorted(by: >).map { day in
            let title: String
            if calendar.isDate(day, inSameDayAs: todayStart) {
                title = "Today"
            } else if calendar.isDate(day, inSameDayAs: yesterdayStart) {
                title = "Yesterday"
            } else {
                let formatter = DateFormatter()
                formatter.calendar = calendar
                formatter.locale = Locale(identifier: "en_US_POSIX")
                formatter.timeZone = calendar.timeZone
                formatter.dateFormat = "MMMM d"
                title = formatter.string(from: day)
            }
            return HistorySection(id: day, title: title,
                                  entries: grouped[day, default: []].sorted { $0.date > $1.date })
        }
    }
}
