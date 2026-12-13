import Combine
import XCTest
@testable import MoodJournal

final class InMemoryMoodRepositoryTests: XCTestCase {
    private var cancellables = Set<AnyCancellable>()

    override func tearDown() {
        cancellables.removeAll()
        super.tearDown()
    }

    private func makeSUT(_ entries: [MoodEntry] = []) -> InMemoryMoodRepository {
        let sut = InMemoryMoodRepository(entries: entries)
        trackForMemoryLeaks(sut)
        return sut
    }

    private func latest(_ sut: InMemoryMoodRepository) -> [MoodEntry] {
        var result: [MoodEntry] = []
        sut.entriesPublisher.sink { result = $0 }.cancel()
        return result
    }

    func testPublishesCurrentListImmediatelyOnSubscription() {
        let entry = TestSupport.entry()
        let sut = makeSUT([entry])
        var received: [[MoodEntry]] = []
        sut.entriesPublisher.sink { received.append($0) }.store(in: &cancellables)
        XCTAssertEqual(received, [[entry]])
    }

    func testStartsEmpty() {
        XCTAssertEqual(latest(makeSUT()), [])
    }

    func testInitialEntriesAreSortedNewestFirst() {
        let old = TestSupport.entry(daysAgo: 3)
        let new = TestSupport.entry(daysAgo: 0)
        let mid = TestSupport.entry(daysAgo: 1)
        XCTAssertEqual(latest(makeSUT([old, new, mid])), [new, mid, old])
    }

    func testAddInsertsInDateOrderAndPublishesEveryChange() {
        let sut = makeSUT()
        var received: [[MoodEntry]] = []
        sut.entriesPublisher.sink { received.append($0) }.store(in: &cancellables)
        let older = TestSupport.entry(daysAgo: 2)
        let newer = TestSupport.entry(daysAgo: 0)
        sut.add(older)
        sut.add(newer)
        XCTAssertEqual(received, [[], [older], [newer, older]])
    }

    func testSeveralEntriesOnTheSameDayAreAllKept() {
        let morning = TestSupport.entry(hoursAgo: 6, mood: .good)
        let evening = TestSupport.entry(hoursAgo: 0, mood: .bad)
        let sut = makeSUT()
        sut.add(morning)
        sut.add(evening)
        XCTAssertEqual(latest(sut), [evening, morning])
    }

    func testUpdateReplacesEntryWithSameId() {
        let original = TestSupport.entry(mood: .bad, note: "old")
        let sut = makeSUT([original])
        var changed = original
        changed.mood = .great
        changed.note = "new"
        sut.update(changed)
        XCTAssertEqual(latest(sut), [changed])
    }

    func testUpdateKeepsNewestFirstOrderWhenDateChanges() {
        let a = TestSupport.entry(daysAgo: 0)
        let b = TestSupport.entry(daysAgo: 2)
        let sut = makeSUT([a, b])
        var moved = b
        moved.date = TestSupport.today.addingTimeInterval(3600)
        sut.update(moved)
        XCTAssertEqual(latest(sut).map(\.id), [b.id, a.id])
    }

    func testUpdateWithUnknownIdIsIgnoredAndDoesNotPublish() {
        let sut = makeSUT([TestSupport.entry()])
        var count = 0
        sut.entriesPublisher.sink { _ in count += 1 }.store(in: &cancellables)
        sut.update(TestSupport.entry())
        XCTAssertEqual(count, 1, "only the initial value")
    }

    func testDeleteRemovesEntry() {
        let keep = TestSupport.entry(daysAgo: 1)
        let drop = TestSupport.entry(daysAgo: 0)
        let sut = makeSUT([keep, drop])
        sut.delete(id: drop.id)
        XCTAssertEqual(latest(sut), [keep])
    }

    func testDeleteWithUnknownIdIsIgnoredAndDoesNotPublish() {
        let entry = TestSupport.entry()
        let sut = makeSUT([entry])
        var count = 0
        sut.entriesPublisher.sink { _ in count += 1 }.store(in: &cancellables)
        sut.delete(id: UUID())
        XCTAssertEqual(count, 1)
        XCTAssertEqual(latest(sut), [entry])
    }

    func testNewSubscriberGetsLatestStateNotHistory() {
        let sut = makeSUT()
        sut.add(TestSupport.entry(daysAgo: 1))
        let newest = TestSupport.entry(daysAgo: 0)
        sut.add(newest)
        var received: [[MoodEntry]] = []
        sut.entriesPublisher.sink { received.append($0) }.store(in: &cancellables)
        XCTAssertEqual(received.count, 1)
        XCTAssertEqual(received.first?.first, newest)
    }

    func testDeleteAllPublishesOneEmptyList() {
        let sut = makeSUT([TestSupport.entry(daysAgo: 2), TestSupport.entry(daysAgo: 1), TestSupport.entry(daysAgo: 0)])
        var received: [[MoodEntry]] = []
        sut.entriesPublisher.sink { received.append($0) }.store(in: &cancellables)
        sut.deleteAll()
        XCTAssertEqual(received.count, 2)
        XCTAssertEqual(received.last, [])
    }

    func testDeleteAllOnEmptyRepositoryPublishesNothing() {
        let sut = makeSUT()
        var received: [[MoodEntry]] = []
        sut.entriesPublisher.sink { received.append($0) }.store(in: &cancellables)
        sut.deleteAll()
        XCTAssertEqual(received, [[]])
    }

    func testEntryAddedAfterDeleteAllIsTheOnlyOne() {
        let sut = makeSUT([TestSupport.entry(daysAgo: 1)])
        sut.deleteAll()
        let entry = TestSupport.entry()
        sut.add(entry)
        XCTAssertEqual(latest(sut), [entry])
    }
}
