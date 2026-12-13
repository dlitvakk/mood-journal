import Foundation

struct MoodEntry: Codable, Equatable, Identifiable {
    static let maxNoteLength = 280

    let id: UUID
    var date: Date
    var mood: Mood
    var tags: Set<MoodTag>
    var note: String
}
