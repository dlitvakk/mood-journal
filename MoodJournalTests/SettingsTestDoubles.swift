import Combine
import Foundation
@testable import MoodJournal

final class FakeNotificationScheduler: NotificationScheduling {
    var grants = true
    var answersImmediately = true
    private(set) var pendingAnswers: [(Bool) -> Void] = []
    private(set) var scheduled: [ReminderTime] = []
    private(set) var cancelCount = 0
    private(set) var authorizationRequests = 0

    func requestAuthorization(completion: @escaping (Bool) -> Void) {
        authorizationRequests += 1
        if answersImmediately { completion(grants) } else { pendingAnswers.append(completion) }
    }

    func scheduleDailyReminder(at time: ReminderTime) { scheduled.append(time) }
    func cancelDailyReminder() { cancelCount += 1 }
}

final class SpyMoodRepository: MoodRepository {
    private(set) var deleteAllCount = 0
    var entriesPublisher: AnyPublisher<[MoodEntry], Never> { Just([]).eraseToAnyPublisher() }
    func add(_ entry: MoodEntry) {}
    func update(_ entry: MoodEntry) {}
    func delete(id: UUID) {}
    func deleteAll() { deleteAllCount += 1 }
}
