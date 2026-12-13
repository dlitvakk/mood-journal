import Combine
import Foundation
import os

final class FileMoodRepository: MoodRepository {
    static let corruptFileName = "entries.corrupt.json"

    private static let logger = Logger(subsystem: Bundle.main.bundleIdentifier ?? "MoodJournal", category: "storage")

    private let subject: CurrentValueSubject<[MoodEntry], Never>
    private let fileURL: URL
    private let queue: DispatchQueue

    init(fileURL: URL, queue: DispatchQueue = DispatchQueue(label: "mood.repository.io")) {
        self.fileURL = fileURL
        self.queue = queue
        let loaded = queue.sync { Self.load(from: fileURL) }
        subject = CurrentValueSubject(Self.sorted(loaded))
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
        let snapshot = Self.sorted(entries)
        subject.send(snapshot)
        let url = fileURL
        queue.async { Self.write(snapshot, to: url) }
    }

    private static func write(_ entries: [MoodEntry], to url: URL) {
        let encoder = JSONEncoder()
        encoder.dateEncodingStrategy = .iso8601
        encoder.outputFormatting = [.sortedKeys]
        do {
            let data = try encoder.encode(entries)
            try FileManager.default.createDirectory(at: url.deletingLastPathComponent(), withIntermediateDirectories: true)
            try data.write(to: url, options: .atomic)
        } catch {
            logger.error("Could not save the entries file: \(error.localizedDescription, privacy: .public)")
        }
    }

    private static func load(from url: URL) -> [MoodEntry] {
        guard FileManager.default.fileExists(atPath: url.path) else { return [] }
        let data: Data
        do {
            data = try Data(contentsOf: url)
        } catch {
            logger.error("Could not read the entries file: \(error.localizedDescription, privacy: .public)")
            return []
        }
        let decoder = JSONDecoder()
        decoder.dateDecodingStrategy = .iso8601
        do {
            return try decoder.decode([MoodEntry].self, from: data)
        } catch {
            logger.error("The entries file is corrupt and will be set aside: \(error.localizedDescription, privacy: .public)")
            setAside(url)
            return []
        }
    }

    private static func setAside(_ url: URL) {
        let destination = url.deletingLastPathComponent().appendingPathComponent(corruptFileName)
        do {
            if FileManager.default.fileExists(atPath: destination.path) {
                try FileManager.default.removeItem(at: destination)
            }
            try FileManager.default.moveItem(at: url, to: destination)
        } catch {
            logger.error("Could not set the corrupt file aside: \(error.localizedDescription, privacy: .public)")
        }
    }

    private static func sorted(_ entries: [MoodEntry]) -> [MoodEntry] {
        entries.sorted { $0.date > $1.date }
    }
}
