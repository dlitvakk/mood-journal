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

    private func makeSUT(fileURL: URL? = nil) -> FileMoodRepository {
        let sut = FileMoodRepository(fileURL: fileURL ?? self.fileURL, queue: queue)
        trackForMemoryLeaks(sut)
        return sut
    }

    private func reloaded() -> [MoodEntry] {
        queue.sync {}
        return latest(makeSUT())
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

    func testAddedEntryIsPublishedBeforeTheWriteRuns() {
        let sut = makeSUT()
        let entry = TestSupport.entry()
        queue.sync {
            sut.add(entry)
            XCTAssertEqual(latest(sut), [entry])
        }
    }

    func testEveryChangeIsPublishedNewestFirst() {
        let sut = makeSUT()
        var received: [[MoodEntry]] = []
        let cancellable = sut.entriesPublisher.sink { received.append($0) }
        let newer = TestSupport.entry(daysAgo: 0)
        let older = TestSupport.entry(daysAgo: 2)
        sut.add(newer)
        sut.add(older)
        cancellable.cancel()
        XCTAssertEqual(received, [[], [newer], [newer, older]])
    }

    func testAddedEntryPersistsAcrossANewInstance() {
        let sut = makeSUT()
        let entry = TestSupport.entry(mood: .great, tags: [.sport, .friends], note: "Run and dinner")
        sut.add(entry)
        XCTAssertEqual(reloaded(), [entry])
    }

    func testFirstEntryCreatesTheFile() {
        let sut = makeSUT()
        XCTAssertFalse(exists(fileURL))
        sut.add(TestSupport.entry())
        queue.sync {}
        XCTAssertTrue(exists(fileURL))
    }

    func testUpdateAndDeletePersistAcrossANewInstance() {
        let kept = TestSupport.entry(daysAgo: 0, mood: .good)
        let removed = TestSupport.entry(daysAgo: 1, mood: .bad)
        let sut = makeSUT()
        sut.add(kept)
        sut.add(removed)
        var changed = kept
        changed.mood = .awful
        changed.note = "Changed"
        sut.update(changed)
        sut.delete(id: removed.id)
        XCTAssertEqual(reloaded(), [changed])
    }

    func testAddThenImmediateUpdateKeepsTheLatestVersion() {
        let sut = makeSUT()
        let entry = TestSupport.entry(mood: .okay, note: "First")
        sut.add(entry)
        var changed = entry
        changed.note = "Second"
        sut.update(changed)
        XCTAssertEqual(reloaded(), [changed])
    }

    func testUnknownIdsPublishNothingAndDoNotRewriteTheFile() throws {
        try writeEntries([TestSupport.entry()])
        let sut = makeSUT()
        try FileManager.default.removeItem(at: fileURL)
        var received: [[MoodEntry]] = []
        let cancellable = sut.entriesPublisher.sink { received.append($0) }
        sut.update(TestSupport.entry())
        sut.delete(id: UUID())
        queue.sync {}
        cancellable.cancel()
        XCTAssertEqual(received.count, 1)
        XCTAssertFalse(exists(fileURL))
    }

    func testDeleteAllPersistsAcrossANewInstance() {
        let sut = makeSUT()
        sut.add(TestSupport.entry(daysAgo: 1))
        sut.add(TestSupport.entry(daysAgo: 0))
        sut.deleteAll()
        XCTAssertEqual(reloaded(), [])
    }

    func testDeleteAllPublishesOneEmptyListAndSavesItOnce() throws {
        try writeEntries([TestSupport.entry(daysAgo: 2), TestSupport.entry(daysAgo: 1), TestSupport.entry(daysAgo: 0)])
        let sut = makeSUT()
        var received: [[MoodEntry]] = []
        let cancellable = sut.entriesPublisher.sink { received.append($0) }
        sut.deleteAll()
        queue.sync {}
        cancellable.cancel()
        XCTAssertEqual(received.count, 2)
        XCTAssertEqual(received.last, [])
    }

    func testDeleteAllLeavesAValidEmptyFileAndNoCorruptCopy() throws {
        try writeEntries([TestSupport.entry()])
        let sut = makeSUT()
        sut.deleteAll()
        queue.sync {}
        XCTAssertTrue(exists(fileURL))
        XCTAssertEqual(try Data(contentsOf: fileURL), Data("[]".utf8))
        XCTAssertEqual(reloaded(), [])
        XCTAssertFalse(exists(corruptURL))
    }

    func testDeleteAllOnEmptyRepositoryWritesNothing() {
        let sut = makeSUT()
        sut.deleteAll()
        queue.sync {}
        XCTAssertFalse(exists(fileURL))
    }

    func testMissingParentFolderIsCreatedOnFirstWrite() {
        let nested = folder.appendingPathComponent("a/b/entries.json")
        let sut = makeSUT(fileURL: nested)
        let entry = TestSupport.entry()
        sut.add(entry)
        queue.sync {}
        XCTAssertTrue(exists(nested))
        XCTAssertEqual(latest(makeSUT(fileURL: nested)), [entry])
    }

    func testFailedWriteStillPublishesTheChange() throws {
        let blocker = folder.appendingPathComponent("blocked")
        try Data().write(to: blocker)
        let unwritable = blocker.appendingPathComponent("entries.json")
        let sut = makeSUT(fileURL: unwritable)
        let entry = TestSupport.entry()
        sut.add(entry)
        queue.sync {}
        XCTAssertEqual(latest(sut), [entry])
        XCTAssertFalse(exists(unwritable))
    }

    func testNextChangeAfterAFailedWriteSavesTheCompleteList() throws {
        let blocker = folder.appendingPathComponent("blocked")
        try Data().write(to: blocker)
        let target = blocker.appendingPathComponent("entries.json")
        let sut = makeSUT(fileURL: target)
        let failed = TestSupport.entry(daysAgo: 1, note: "Write failed")
        let later = TestSupport.entry(daysAgo: 0, note: "Write succeeds")
        sut.add(failed)
        queue.sync {}
        try FileManager.default.removeItem(at: blocker)
        sut.add(later)
        queue.sync {}
        XCTAssertEqual(latest(makeSUT(fileURL: target)), [later, failed])
    }

    func testReleasedRepositoryIsDeallocatedAndItsQueuedWriteStillRuns() {
        let entry = TestSupport.entry(note: "Saved after release")
        var sut: FileMoodRepository? = FileMoodRepository(fileURL: fileURL, queue: queue)
        weak var weakSUT = sut
        queue.sync {
            sut?.add(entry)
            sut = nil
        }
        XCTAssertNil(weakSUT)
        queue.sync {}
        XCTAssertEqual(latest(makeSUT()), [entry])
    }
}
