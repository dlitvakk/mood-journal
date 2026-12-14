import UserNotifications
import XCTest
@testable import MoodJournal

final class NotificationSchedulerTests: XCTestCase {
    private final class FakeCenter: UserNotificationCenter {
        var pending: [String: UNNotificationRequest] = [:]
        var grantsAuthorization = true
        private(set) var requestedOptions: [UNAuthorizationOptions] = []

        func requestAuthorization(options: UNAuthorizationOptions, completionHandler: @escaping (Bool, Error?) -> Void) {
            requestedOptions.append(options)
            let granted = grantsAuthorization
            DispatchQueue.global().async { completionHandler(granted, nil) }
        }

        func add(_ request: UNNotificationRequest, withCompletionHandler completionHandler: ((Error?) -> Void)?) {
            pending[request.identifier] = request
            completionHandler?(nil)
        }

        func removePendingNotificationRequests(withIdentifiers identifiers: [String]) {
            identifiers.forEach { pending[$0] = nil }
        }
    }

    private func makeSUT(center: FakeCenter = FakeCenter()) -> (UserNotificationScheduler, FakeCenter) {
        let sut = UserNotificationScheduler(center: center)
        trackForMemoryLeaks(sut)
        return (sut, center)
    }

    private func trigger(of center: FakeCenter) -> UNCalendarNotificationTrigger? {
        center.pending.values.first?.trigger as? UNCalendarNotificationTrigger
    }

    func testSchedulesOneRepeatingDailyNotificationAtTheChosenTime() {
        let (sut, center) = makeSUT()
        sut.scheduleDailyReminder(at: ReminderTime(hour: 21, minute: 15))
        XCTAssertEqual(center.pending.count, 1)
        let trigger = trigger(of: center)
        XCTAssertEqual(trigger?.repeats, true)
        XCTAssertEqual(trigger?.dateComponents.hour, 21)
        XCTAssertEqual(trigger?.dateComponents.minute, 15)
    }

    func testNotificationHasTheAgreedTitleAndBody() {
        let (sut, center) = makeSUT()
        sut.scheduleDailyReminder(at: .evening)
        let content = center.pending.values.first?.content
        XCTAssertEqual(content?.title, "Mood Journal")
        XCTAssertEqual(content?.body, "How are you feeling today? Take a moment to check in.")
    }

    func testSchedulingAgainReplacesThePreviousNotification() {
        let (sut, center) = makeSUT()
        sut.scheduleDailyReminder(at: ReminderTime(hour: 21, minute: 15))
        sut.scheduleDailyReminder(at: ReminderTime(hour: 8, minute: 0))
        XCTAssertEqual(center.pending.count, 1)
        XCTAssertEqual(trigger(of: center)?.dateComponents.hour, 8)
        XCTAssertEqual(trigger(of: center)?.dateComponents.minute, 0)
    }

    func testCancellingRemovesTheNotification() {
        let (sut, center) = makeSUT()
        sut.scheduleDailyReminder(at: .evening)
        sut.cancelDailyReminder()
        XCTAssertTrue(center.pending.isEmpty)
    }

    func testCancellingWithNothingScheduledIsHarmless() {
        let (sut, center) = makeSUT()
        sut.cancelDailyReminder()
        XCTAssertTrue(center.pending.isEmpty)
    }

    func testAuthorizationAsksForAlertsAndSoundAndReportsTheAnswerOnTheMainThread() {
        for granted in [true, false] {
            let center = FakeCenter()
            center.grantsAuthorization = granted
            let (sut, _) = makeSUT(center: center)
            let answered = expectation(description: "answer \(granted)")
            sut.requestAuthorization { result in
                XCTAssertTrue(Thread.isMainThread)
                XCTAssertEqual(result, granted)
                answered.fulfill()
            }
            wait(for: [answered], timeout: 2)
            XCTAssertEqual(center.requestedOptions, [[.alert, .sound]])
        }
    }

    func testUITestingSchedulerAlwaysGrantsAndDoesNothingElse() {
        let sut = AlwaysGrantingNotificationScheduler()
        trackForMemoryLeaks(sut)
        var granted: Bool?
        sut.requestAuthorization { granted = $0 }
        sut.scheduleDailyReminder(at: .evening)
        sut.cancelDailyReminder()
        XCTAssertEqual(granted, true)
    }
}
