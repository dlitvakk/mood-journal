import Foundation
import UserNotifications

protocol NotificationScheduling: AnyObject {
    /// The answer is delivered on the main queue.
    func requestAuthorization(completion: @escaping (Bool) -> Void)
    func scheduleDailyReminder(at time: ReminderTime)
    func cancelDailyReminder()
}

protocol UserNotificationCenter {
    func requestAuthorization(options: UNAuthorizationOptions, completionHandler: @escaping (Bool, Error?) -> Void)
    func add(_ request: UNNotificationRequest, withCompletionHandler completionHandler: ((Error?) -> Void)?)
    func removePendingNotificationRequests(withIdentifiers identifiers: [String])
}

extension UNUserNotificationCenter: UserNotificationCenter {}

final class UserNotificationScheduler: NotificationScheduling {
    private static let identifier = "daily-reminder"

    private let injectedCenter: UserNotificationCenter?

    init(center: UserNotificationCenter? = nil) {
        injectedCenter = center
    }

    private var center: UserNotificationCenter {
        injectedCenter ?? UNUserNotificationCenter.current()
    }

    func requestAuthorization(completion: @escaping (Bool) -> Void) {
        center.requestAuthorization(options: [.alert, .sound]) { granted, _ in
            DispatchQueue.main.async { completion(granted) }
        }
    }

    func scheduleDailyReminder(at time: ReminderTime) {
        let content = UNMutableNotificationContent()
        content.title = "Mood Journal"
        content.body = "How are you feeling today? Take a moment to check in."
        content.sound = .default
        let components = DateComponents(hour: time.hour, minute: time.minute)
        let trigger = UNCalendarNotificationTrigger(dateMatching: components, repeats: true)
        center.add(UNNotificationRequest(identifier: Self.identifier, content: content, trigger: trigger),
                   withCompletionHandler: nil)
    }

    func cancelDailyReminder() {
        center.removePendingNotificationRequests(withIdentifiers: [Self.identifier])
    }
}

final class AlwaysGrantingNotificationScheduler: NotificationScheduling {
    func requestAuthorization(completion: @escaping (Bool) -> Void) { completion(true) }
    func scheduleDailyReminder(at time: ReminderTime) {}
    func cancelDailyReminder() {}
}
