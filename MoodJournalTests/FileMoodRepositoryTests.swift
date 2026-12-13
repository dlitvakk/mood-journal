import Combine
import XCTest
@testable import MoodJournal

final class FileMoodRepositoryTests: XCTestCase {
    private var folder: URL!
    private var queue: DispatchQueue!

    override func setUpWithError() throws {
        try super.setUpWithError()
        folder = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString, isDirectory: true)
        try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
        queue = DispatchQueue(label: "test.mood.repository.io")
    }

    override func tearDownWithError() throws {
        try? FileManager.default.removeItem(at: folder)
        queue = nil
        try super.tearDownWithError()
    }

    private var fileURL: URL { folder.appendingPathComponent("entries.json") }
    private var corruptURL: URL { folder.appendingPathComponent("entries.corrupt.json") }

    private func makeSUT() -> FileMoodRepository {
        let sut = FileMoodRepository(fileURL: fileURL, queue: queue)
        trackForMemoryLeaks(sut)
        return sut
    }

    private func latest(_ sut: FileMoodRepository) -> [MoodEntry] {
        var result: [MoodEntry] = []
        sut.entriesPublisher.sink { result = $0 }.cancel()
        return result
    }

    private func writeEntries(_ entries: [MoodEntry]) throws {
        let encoder = JSONEncoder()
        encoder.dateEncodingStrategy = .iso8601
        try encoder.encode(entries).write(to: fileURL)
    }

    private func exists(_ url: URL) -> Bool {
        FileManager.default.fileExists(atPath: url.path)
    }

    func testMissingFileGivesEmptyList() {
        let sut = makeSUT()
        XCTAssertEqual(latest(sut), [])
    }

    func testMissingFileCreatesNeitherFileNorCorruptCopy() {
        _ = makeSUT()
        queue.sync {}
        XCTAssertFalse(exists(fileURL))
        XCTAssertFalse(exists(corruptURL))
    }

    func testFirstListHoldsSavedEntriesWithoutAnEmptyListBefore() throws {
        let entry = TestSupport.entry(mood: .great, tags: [.sport, .friends], note: "Run")
        try writeEntries([entry])
        let sut = makeSUT()
        var received: [[MoodEntry]] = []
        let cancellable = sut.entriesPublisher.sink { received.append($0) }
        cancellable.cancel()
        XCTAssertEqual(received, [[entry]])
    }

    func testLoadedEntriesAreSortedNewestFirst() throws {
        let oldest = TestSupport.entry(daysAgo: 3)
        let newest = TestSupport.entry(daysAgo: 0)
        let middle = TestSupport.entry(daysAgo: 1)
        try writeEntries([oldest, newest, middle])
        let sut = makeSUT()
        XCTAssertEqual(latest(sut), [newest, middle, oldest])
    }

    func testBrokenJSONGivesEmptyList() throws {
        try Data("{ not json".utf8).write(to: fileURL)
        let sut = makeSUT()
        XCTAssertEqual(latest(sut), [])
    }

    func testBrokenJSONIsMovedToCorruptCopyWithOriginalBytes() throws {
        let broken = Data("{ not json".utf8)
        try broken.write(to: fileURL)
        _ = makeSUT()
        XCTAssertFalse(exists(fileURL))
        XCTAssertEqual(try Data(contentsOf: corruptURL), broken)
    }

    func testNewerCorruptFileReplacesOlderCorruptCopy() throws {
        try Data("old".utf8).write(to: corruptURL)
        let newer = Data("[{".utf8)
        try newer.write(to: fileURL)
        _ = makeSUT()
        XCTAssertEqual(try Data(contentsOf: corruptURL), newer)
        XCTAssertFalse(exists(fileURL))
    }

    func testValidFileIsNotMovedOrChanged() throws {
        try writeEntries([TestSupport.entry()])
        let before = try Data(contentsOf: fileURL)
        _ = makeSUT()
        XCTAssertEqual(try Data(contentsOf: fileURL), before)
        XCTAssertFalse(exists(corruptURL))
    }

    func testUnreadablePathGivesEmptyListAndIsLeftInPlace() throws {
        try FileManager.default.createDirectory(at: fileURL, withIntermediateDirectories: true)
        let sut = makeSUT()
        XCTAssertEqual(latest(sut), [])
        XCTAssertTrue(exists(fileURL))
        XCTAssertFalse(exists(corruptURL))
    }
}
