# Spec Delta

## ADDED Requirements

### Requirement: Reminder settings are stored and default to off at 20:00
The app SHALL keep the daily reminder state (on or off, hour and minute) in a `SettingsStore`. A fresh store SHALL report the reminder as off with the time 20:00. The `UserDefaults`-backed store SHALL return what was saved, including after a new store is created on the same defaults.

#### Scenario: Defaults
- **WHEN** nothing has been saved
- **THEN** the reminder is off and the time is 20:00

#### Scenario: Saved values survive
- **WHEN** the reminder is switched on at 07:30 and a new store is created on the same defaults
- **THEN** it reports on at 07:30

### Requirement: The daily reminder is one repeating local notification
A `NotificationScheduling` implementation SHALL schedule at most one repeating daily notification at the chosen hour and minute, titled "Mood Journal" with the body "How are you feeling today? Take a moment to check in.". Scheduling again SHALL replace the previous one, and cancelling SHALL remove it.

#### Scenario: Scheduling
- **WHEN** a reminder is scheduled for 21:15
- **THEN** exactly one pending repeating notification exists, firing daily at 21:15

#### Scenario: Rescheduling replaces
- **WHEN** a reminder is scheduled for 21:15 and then for 08:00
- **THEN** exactly one pending notification exists, at 08:00

#### Scenario: Cancelling
- **WHEN** the reminder is cancelled
- **THEN** no pending reminder notification remains

### Requirement: Turning the reminder on needs permission
When the user turns the reminder on, the view model SHALL ask for notification permission. If it is granted, the view model SHALL save the reminder as on, schedule it at the saved time and report it as on. If it is denied, the view model SHALL keep the reminder off, schedule nothing, and tell the screen to explain the denial.

#### Scenario: Permission granted
- **WHEN** the user turns the reminder on and permission is granted
- **THEN** the reminder is saved as on and scheduled at the saved time

#### Scenario: Permission denied
- **WHEN** the user turns the reminder on and permission is denied
- **THEN** the reminder stays off, nothing is scheduled and the screen is told permission was denied

### Requirement: Changing the time and turning off keep the schedule in step
While the reminder is on, changing the time SHALL save it and reschedule. While it is off, changing the time SHALL save it without scheduling. Turning the reminder off SHALL save it as off and cancel the notification.

#### Scenario: Time changed while on
- **WHEN** the reminder is on and the time is changed to 06:45
- **THEN** it is saved and the notification is rescheduled for 06:45

#### Scenario: Time changed while off
- **WHEN** the reminder is off and the time is changed
- **THEN** the time is saved and nothing is scheduled

#### Scenario: Turned off
- **WHEN** the user turns the reminder off
- **THEN** it is saved as off and the scheduled notification is cancelled

### Requirement: Settings screen layout and identifiers
The Settings screen SHALL be an inset-grouped list with a "Daily reminder" switch (`settings.reminderSwitch`), a "Reminder time" row with a compact time picker (`settings.timePicker`) shown only while the reminder is on, and a destructive "Delete all entries" button (`settings.deleteAll`). It SHALL reflect the stored state when it appears, support Dynamic Type and light and dark appearance, and be released without leaking.

#### Scenario: Reminder off
- **WHEN** the screen appears with the reminder off
- **THEN** the switch is off and the time picker is not shown

#### Scenario: Reminder on
- **WHEN** the screen appears with the reminder on at 07:30
- **THEN** the switch is on and the time picker shows 07:30

#### Scenario: Switching on reveals the picker
- **WHEN** the user turns the switch on and permission is granted
- **THEN** the time picker appears

#### Scenario: Denied permission explains itself
- **WHEN** the user turns the switch on and permission is denied
- **THEN** the switch returns to off and an alert offers to open the system Settings or cancel

### Requirement: Delete all entries needs confirmation
Tapping "Delete all entries" SHALL show a destructive confirmation alert titled "Delete all entries?" with a message that every entry on this device is removed and this cannot be undone. Confirming SHALL call `deleteAll()` on the repository once; cancelling SHALL change nothing.

#### Scenario: Confirm
- **WHEN** the user taps "Delete all entries" and then confirms
- **THEN** the repository's `deleteAll()` has been called once

#### Scenario: Cancel
- **WHEN** the user taps "Delete all entries" and then cancels
- **THEN** no entry is deleted

### Requirement: Settings follows the app palette
The Settings screen SHALL use the shared palette: the app background behind the list, the card color for rows, the primary text color for row titles, the secondary text color for the footer, the accent for the switch and the destructive color for "Delete all entries".

#### Scenario: Palette in use
- **WHEN** the screen loads
- **THEN** the table background is the app background, rows use the card color, row titles use the primary text color and the delete title uses the destructive color
