import Combine
import Foundation

protocol MoodRepository: AnyObject {
    /// Emits the current list right after subscription, then every change.
    /// Entries are sorted from newest to oldest. Values arrive on the main thread.
    var entriesPublisher: AnyPublisher<[MoodEntry], Never> { get }
    func add(_ entry: MoodEntry)
    /// An entry with an unknown id is ignored.
    func update(_ entry: MoodEntry)
    /// An unknown id is ignored.
    func delete(id: UUID)
    /// Publishes one empty list. Does nothing when there are no entries.
    func deleteAll()
}

extension MoodRepository {
    func deleteAll() {
        var current: [MoodEntry] = []
        entriesPublisher.sink { current = $0 }.cancel()
        current.forEach { delete(id: $0.id) }
    }
}
