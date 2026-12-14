import Combine
import Foundation

@MainActor
final class TodayViewModel {
    struct Form: Equatable {
        var mood: Mood?
        var tags: Set<MoodTag> = []
        var note = ""
    }

    struct State: Equatable {
        var form = Form()
        var mascot: MascotState

        var canSave: Bool { form.mood != nil }
        var visibleMood: Mood? { form.mood ?? mascot.mood }
    }

    @Published private(set) var state: State

    private let repository: MoodRepository
    private let engine: MascotEngine
    private let calendar: Calendar
    private let now: () -> Date
    private var subscription: AnyCancellable?
    private var entries: [MoodEntry] = []
    private var shownEntry: MoodEntry?

    init(repository: MoodRepository, engine: MascotEngine, calendar: Calendar = .current, now: @escaping () -> Date = Date.init) {
        self.repository = repository
        self.engine = engine
        self.calendar = calendar
        self.now = now
        state = State(mascot: engine.initialState(lastEntry: nil))
        subscription = repository.entriesPublisher.sink { [weak self] entries in
            self?.entries = entries
            self?.refresh()
        }
    }

    func selectMood(_ mood: Mood) {
        guard state.form.mood != mood else { return }
        state.form.mood = mood
    }

    func toggleTag(_ tag: MoodTag) {
        if state.form.tags.contains(tag) {
            state.form.tags.remove(tag)
        } else {
            state.form.tags.insert(tag)
        }
    }

    func updateNote(_ note: String) {
        let limited = String(note.prefix(MoodEntry.maxNoteLength))
        guard state.form.note != limited else { return }
        state.form.note = limited
    }

    func refresh() {
        let date = now()
        let first = entries.first { calendar.isDate($0.date, inSameDayAs: date) }
        let latest = entries.first { $0.id == shownEntry?.id && $0.date == first?.date } ?? first
        guard latest?.id != shownEntry?.id || latest?.mood != shownEntry?.mood else { return }
        shownEntry = latest
        state.mascot = engine.initialState(lastEntry: latest)
    }

    @discardableResult
    func save() -> MascotState? {
        guard let mood = state.form.mood else { return nil }
        let entry = MoodEntry(
            id: UUID(), date: now(), mood: mood, tags: state.form.tags,
            note: state.form.note.trimmingCharacters(in: .whitespacesAndNewlines)
        )
        let reaction = engine.reaction(to: mood)
        shownEntry = entry
        state = State(mascot: reaction)
        repository.add(entry)
        return reaction
    }
}
