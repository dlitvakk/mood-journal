# Spec Delta

## ADDED Requirements

### Requirement: Settings dependencies are composed with the rest
`AppDependencies` SHALL also carry a settings store and a notification scheduler. A normal launch SHALL use the `UserDefaults`-backed store and the system notification scheduler. The launch argument `-uiTesting` SHALL use an in-memory store and a scheduler that always grants permission and never contacts the system. Existing code that creates `AppDependencies` without these arguments SHALL keep compiling.

#### Scenario: UI testing avoids the system
- **WHEN** the arguments include `-uiTesting`
- **THEN** turning the reminder on neither shows the system permission prompt nor schedules a real notification

#### Scenario: Existing creation keeps working
- **WHEN** `AppDependencies` is created with only a repository, as before
- **THEN** it compiles and provides a settings store and a scheduler

### Requirement: The Settings tab shows the Settings screen
The Settings tab SHALL show the Settings screen titled "Settings", wired to the repository, the settings store and the notification scheduler from the app's dependencies, keeping the tab identifier `tab.settings`.

#### Scenario: Settings tab content
- **WHEN** the Settings tab is selected
- **THEN** the root of its navigation controller is the Settings screen, not a placeholder
