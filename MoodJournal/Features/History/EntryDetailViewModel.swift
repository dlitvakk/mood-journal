import Combine
import Foundation

final class EntryDetailViewModel {
    @Published private(set) var mood: Mood
    @Published private(set) var tags: Set<MoodTag>
    @Published private(set) var note: String
    @Published private(set) var hasChanges = false

    let entry: MoodEntry
    private let repository: MoodRepository

    init(entry: MoodEntry, repository: MoodRepository) {
        self.entry = entry
        self.repository = repository
        mood = entry.mood
        tags = entry.tags
        note = entry.note
    }

    func select(mood: Mood) {
        self.mood = mood
        updateChangeState()
    }

    func toggle(tag: MoodTag) {
        if tags.contains(tag) { tags.remove(tag) } else { tags.insert(tag) }
        updateChangeState()
    }

    func setNote(_ note: String) {
        self.note = String(note.prefix(MoodEntry.maxNoteLength))
        updateChangeState()
    }

    func save() {
        guard hasChanges else { return }
        var updated = entry
        updated.mood = mood
        updated.tags = tags
        updated.note = note
        repository.update(updated)
        hasChanges = false
    }

    func delete() {
        repository.delete(id: entry.id)
    }

    private func updateChangeState() {
        hasChanges = mood != entry.mood || tags != entry.tags || note != entry.note
    }
}
