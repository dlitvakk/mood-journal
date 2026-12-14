# Proposal

## Why

The Settings tab is a placeholder. PLAN.md A5 asks for a real Settings screen: a daily reminder the user can switch on and set a time for, and a way to delete all entries. A daily local notification is the main mechanism that brings the user back to log their mood, so it has to behave correctly when permission is denied. The delete-all action depends on `MoodRepository.deleteAll()`, which is already merged.

## What Changes

- New Settings screen (`SettingsViewController` + `SettingsViewModel`, an inset-grouped table): a "Daily reminder" switch, a "Reminder time" row with a compact time picker that appears only while the reminder is on, and a "Delete all entries" button.
- The reminder state (on/off and time) is stored in `UserDefaults` behind a `SettingsStore` protocol; the default time is 20:00 and the reminder is off until the user turns it on.
- Reminders are scheduled through a `NotificationScheduling` protocol backed by `UNUserNotificationCenter`: one repeating daily notification, replaced when the time changes and removed when the switch is turned off. The notification says "Mood Journal" / "How are you feeling today? Take a moment to check in."
- Turning the switch on asks for notification permission. If it is denied, the switch goes back to off and an alert explains this and offers to open the system Settings.
- "Delete all entries" shows a destructive confirmation alert and, if confirmed, calls `deleteAll()`.
- Accessibility identifiers: `settings.reminderSwitch`, `settings.timePicker`, `settings.deleteAll`.
- `AppDependencies` carries the settings store and the scheduler (new parameters with defaults, so existing call sites keep compiling); with `-uiTesting` they are an in-memory store and a scheduler that always grants permission and never touches the system.
- The Settings tab shows the new screen instead of the placeholder.
- The app palette follows the Figma Today mockups instead of the system grays: a soft lilac background (`#F6F1FA`) with white cards in light mode, a deep navy background (`#25274A`) with `#2C2B42` cards in dark mode, violet-tinted text colors, and a destructive red that stays readable. New shared tokens `Theme.textPrimary`, `Theme.textSecondary` and `Theme.destructive` join the updated `Theme.background` and `Theme.card`; the navigation bar titles use the primary text color. Every screen that already uses `Theme.background` (including the placeholders) takes the new look automatically.

Owner: Student A. Task covered: A5, part 2 (A5, part 1 is the archived change `repository-delete-all`).

Out of scope: the Today screen layout and mascot (Student B), restyling the system tab bar, a custom font, other preferences (theme, export), rescheduling after the user changes the system notification permission outside the app, notification actions or deep links, undo for delete all.

## Capabilities

### New Capabilities
- `settings`: the reminder settings, notification scheduling and the Settings screen.

### Modified Capabilities
- `app-shell`: the Settings tab shows the Settings screen, and the settings dependencies are composed with the other dependencies.

## Impact

- New: `MoodJournal/Features/Settings/` (view controller, view model), `MoodJournal/Services/` (settings store, notification scheduler), and tests including a UI test.
- Changed: `AppDependencies.swift`, `TabBarController.swift` (only `makeSettings`).
- Needs `UserNotifications`; no entitlement or `Info.plist` key is required for local notifications.
- Student B's Today screen is unaffected.
