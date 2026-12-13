import Combine
import XCTest
@testable import MoodJournal

final class MoodRepositoryDefaultsTests: XCTestCase {
    private final class MinimalRepository: MoodRepository {
        private let subject: CurrentValueSubject<[MoodEntry], Never>
        private(set) var deletedIDs: [UUID] = []

        init(entries: [MoodEntry]) {
            subject = CurrentValueSubject(entries)
        }

        var entriesPublisher: AnyPublisher<[MoodEntry], Never> { subject.eraseToAnyPublisher() }

        func add(_ entry: MoodEntry) {
            subject.send(subject.value + [entry])
        }

        func update(_ entry: MoodEntry) {}

        func delete(id: UUID) {
            deletedIDs.append(id)
            subject.send(subject.value.filter { $0.id != id })
        }
    }

    func testDefaultDeleteAllDeletesEveryEntryOneByOne() {
        let entries = [TestSupport.entry(daysAgo: 2), TestSupport.entry(daysAgo: 1), TestSupport.entry(daysAgo: 0)]
        let sut = MinimalRepository(entries: entries)
        trackForMemoryLeaks(sut)
        sut.deleteAll()
        var remaining: [MoodEntry] = []
        sut.entriesPublisher.sink { remaining = $0 }.cancel()
        XCTAssertEqual(remaining, [])
        XCTAssertEqual(Set(sut.deletedIDs), Set(entries.map(\.id)))
    }

    func testDefaultDeleteAllOnEmptyRepositoryDeletesNothing() {
        let sut = MinimalRepository(entries: [])
        sut.deleteAll()
        XCTAssertEqual(sut.deletedIDs, [])
    }
}
