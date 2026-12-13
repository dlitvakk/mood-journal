import Combine
import Foundation
import os

final class FileMoodRepository {
    static let corruptFileName = "entries.corrupt.json"

    private static let logger = Logger(subsystem: Bundle.main.bundleIdentifier ?? "MoodJournal", category: "storage")

    private let subject: CurrentValueSubject<[MoodEntry], Never>

    init(fileURL: URL, queue: DispatchQueue = DispatchQueue(label: "mood.repository.io")) {
        let loaded = queue.sync { Self.load(from: fileURL) }
        subject = CurrentValueSubject(Self.sorted(loaded))
    }

    var entriesPublisher: AnyPublisher<[MoodEntry], Never> {
        subject.eraseToAnyPublisher()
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
