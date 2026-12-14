# Design

## Context

`TabBarController.makeSettings()` shows a placeholder. `AppDependencies` holds the repository, calendar and clock. Tests inject fakes through initializers, and UI tests launch with `-uiTesting`. The Figma file has no Settings screen, so it follows the style of the app so far: inset-grouped system list, rounded fonts, lilac accent. See proposal.md.

## Goals / Non-Goals

**Goals:**
- A view model with no UIKit that is fully testable with fakes.
- A permission-denied path that never leaves the switch lying about the state.
- No system permission prompt in UI tests.

**Non-Goals:**
- Reacting to permission changes made in the system Settings while the app is closed; any other preference.

## Decisions

- **Three small pieces behind protocols.** `SettingsStore` (read and write the reminder state), `NotificationScheduling` (request permission, schedule, cancel) and `SettingsViewModel` (decisions). The view controller only renders state and forwards taps. Alternative: talk to `UserDefaults` and `UNUserNotificationCenter` directly from the view controller, rejected because none of the logic could be unit tested.
- **Reminder time is an `hour` and `minute` pair, not a `Date`.** A daily trigger only needs hour and minute, and a `Date` would drag in a calendar and time zone for no benefit. The view controller converts to and from the picker's `Date` with the current calendar.
- **One notification with a fixed identifier.** `UNCalendarNotificationTrigger` with `repeats: true` and the identifier `daily-reminder`; scheduling again with the same identifier replaces it, so there is nothing to track. Cancelling removes that identifier.
- **Always ask for permission when switching on.** `requestAuthorization` shows the prompt only the first time and afterwards returns the stored answer immediately, so there is no need to read the status separately. A denial is reported to the screen as an event, and the switch is set back to off in the view model state, so the screen cannot show a state the model does not have.
- **State out, events out, actions in.** The view model exposes a state publisher (reminder on, time) and a separate publisher of one-shot events (permission denied). Alternative: put the denial in the state, rejected because an alert is an event, not a state that re-shows on every redraw.
- **Time picker row appears only when on.** The table inserts or removes the row with an animation when the state changes. A disabled picker would look broken without explaining why.
- **Destructive confirmation lives in the view controller.** The view model has `deleteAll()` and does not know about alerts; the screen shows the alert and calls it only after confirmation.
- **UI test doubles live in the app target.** A scheduler that grants permission and does nothing, and an in-memory store, chosen by `-uiTesting`, mirroring how the in-memory repository is chosen. Alternative: tapping through the system permission alert in UI tests, rejected as fragile.
- **`AppDependencies` gets new defaulted parameters.** Existing call sites compile unchanged. The system-backed defaults are created lazily so that merely creating `AppDependencies` in a unit test does not touch `UNUserNotificationCenter`.
- **Threading and ownership.** The permission callback can arrive on any thread; the scheduler hops to the main queue before calling back, and the view model only touches state on main. Closures in the view controller and view model capture `self` weakly and subscriptions live in a `Set<AnyCancellable>`. Scheduling and cancelling are cheap and run on the caller's thread.

- **Palette values come from the Figma Today mockups, with two accessibility adjustments.** Light: background `#F6F1FA`, card white, primary text `#2F2A4A`, secondary text `#6B6789`. Dark: background `#25274A`, card `#2C2B42`, primary text `#F1EEFF`, secondary text `#B5B0D6`. The mockup's secondary text `#7A7699` measures only 3.9:1 on the light background, so the light secondary text is one step darker (4.8:1); the dark values are used as drawn. The destructive red is `#D70015` in light (4.8:1 on the background) and `#FF6B6B` in dark (4.9:1 on the card), because the system red reaches only 3.2:1 on the lilac background. The accent keeps the values already agreed (`#6A5AE0` is 4.55:1 on the new light background and `#9A8DFF` is 5.2:1 on the navy), so no accent change is needed. Alternative: copy the mockup values exactly, rejected because secondary text and the red would fall below AA.
- **Tokens are shared, so the new look reaches every screen.** `Theme.background` and `Theme.card` change from system colors to the palette, which also restyles the placeholders and gives Students B, C and D the Figma look without any work on their side. They should know about it before they merge their own screens. Alternative: scope the palette to Settings only, rejected because the other tabs would then disagree with Settings and with the mockups.
- **System chrome stays system.** The floating tab bar and the inset-grouped corner radii remain the system's (already large and close to the mockup's 20 to 22 points); only colors change. The navigation bar large title uses the primary text color so the title matches the mockup's deep violet.
- **No custom font.** The mockups look like a rounded humanist face; the app keeps the system rounded font, which is already in use.

## Risks / Trade-offs

- [If the user revokes permission in the system Settings, the switch still shows on and nothing fires] → out of scope for this change; recorded here. A follow-up can compare with the real authorization status when the screen appears.
- [Repeating calendar notifications follow the device time zone, so travelling moves the reminder] → acceptable for a mood journal and matches what users expect from a local daily reminder.
- [The system permission prompt cannot be exercised in automated tests] → covered by testing the view model with a fake scheduler, and the real scheduler is checked once by hand on the simulator.
