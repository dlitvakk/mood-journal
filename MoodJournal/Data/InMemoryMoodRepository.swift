import Combine
import Foundation

final class InMemoryMoodRepository: MoodRepository {
    private let subject: CurrentValueSubject<[MoodEntry], Never>

    init(entries: [MoodEntry] = []) {
        subject = CurrentValueSubject(Self.sorted(entries))
    }

    var entriesPublisher: AnyPublisher<[MoodEntry], Never> {
        subject.eraseToAnyPublisher()
    }

    func add(_ entry: MoodEntry) {
        publish(subject.value + [entry])
    }

    func update(_ entry: MoodEntry) {
        var entries = subject.value
        guard let index = entries.firstIndex(where: { $0.id == entry.id }) else { return }
        entries[index] = entry
        publish(entries)
    }

    func delete(id: UUID) {
        let entries = subject.value
        guard entries.contains(where: { $0.id == id }) else { return }
        publish(entries.filter { $0.id != id })
    }

    func deleteAll() {
        guard !subject.value.isEmpty else { return }
        publish([])
    }

    private func publish(_ entries: [MoodEntry]) {
        subject.send(Self.sorted(entries))
    }

    private static func sorted(_ entries: [MoodEntry]) -> [MoodEntry] {
        entries.sorted { $0.date > $1.date }
    }
}
