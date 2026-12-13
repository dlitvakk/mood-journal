# Tasks

## 1. Reminder settings store

- [x] 1.1 Write the tests first: `SettingsStore` defaults (off, 20:00), saved values survive a new store on the same `UserDefaults` suite, in-memory store behaves the same; see them fail
- [x] 1.2 Add `ReminderTime`, the `SettingsStore` protocol, `UserDefaultsSettingsStore` and `InMemorySettingsStore`; verify the tests pass

## 2. Notification scheduling

- [x] 2.1 Write the tests first: the system scheduler schedules one repeating daily notification with the agreed title and body, replaces it on rescheduling and removes it on cancel (through a fake notification center), and always calls back on the main queue; see them fail
- [x] 2.2 Add the `NotificationScheduling` protocol, the `UNUserNotificationCenter`-backed implementation behind a small center protocol, and the always-granting UI-testing scheduler; verify the tests pass

## 3. Settings view model

- [ ] 3.1 Write the tests first with fake store, scheduler and repository: initial state, turning on (granted and denied), turning off, changing the time while on and off, delete all calls the repository once; see them fail
- [ ] 3.2 Implement `SettingsViewModel` with the state publisher, the event publisher and weak captures; verify the tests pass

## 4. Settings screen

- [ ] 4.1 Write the tests first: switch and picker reflect the stored state, the picker row appears and disappears with the switch, a denial resets the switch and presents the explanation alert, the delete button presents the destructive confirmation and calls the view model only after confirming, identifiers are set, the controller is released without leaking; see them fail
- [ ] 4.2 Implement `SettingsViewController` (inset-grouped table, rounded fonts, Dynamic Type); verify the tests pass

## 5. Wiring and verification

- [ ] 5.1 Write the tests first: `AppDependencies` provides a store and scheduler by default and in-memory ones with `-uiTesting`, the Settings tab root is the Settings screen, a UI test turns the reminder on and sees the picker and cancels a delete-all confirmation; see them fail
- [ ] 5.2 Add the dependencies and replace the placeholder in `makeSettings`; verify the tests pass
- [ ] 5.3 Run the full suite with coverage and look at the screen on the simulator in light and dark mode and at the largest Dynamic Type size; verify it passes, coverage stays above 50% and the layout holds
- [ ] 5.4 Run `openspec validate settings-reminders --strict`; verify it passes

## Workflow follow-up

- Open the pull request and wait for the `test` check to pass.
- Archive the change after the pull request is merged.
