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

## MODIFIED Requirements

### Requirement: Shared design tokens
The app SHALL provide shared spacing on a 4-point grid, corner radii, a lilac accent color, an on-accent color for content drawn on accent-filled surfaces, a lilac-tinted background and white card colors (navy-tinted in dark appearance), primary and secondary text colors, a destructive color and a rounded Dynamic Type font helper for all screens to use. In both light and dark appearance the accent, the primary and secondary text colors and the destructive color SHALL have a contrast ratio of at least 4.5:1 against the background and the card colors, and the on-accent color SHALL have at least 4.5:1 against the accent. Navigation bar titles SHALL use the primary text color.

#### Scenario: Font scaling
- **WHEN** a screen needs text
- **THEN** it can obtain a rounded font that scales with the user's text size

#### Scenario: Accent is lilac
- **WHEN** the accent color is resolved in light and in dark appearance
- **THEN** it is `#6A5AE0` in light and `#9A8DFF` in dark

#### Scenario: Palette follows the design
- **WHEN** the background, card, primary text and secondary text colors are resolved
- **THEN** in light appearance they are `#F6F1FA`, `#FFFFFF`, `#2F2A4A` and `#6B6789`, and in dark appearance `#25274A`, `#2C2B42`, `#F1EEFF` and `#B5B0D6`

#### Scenario: Accent is readable on backgrounds
- **WHEN** the accent is compared with the background and the card color in light and in dark appearance
- **THEN** every contrast ratio is at least 4.5:1

#### Scenario: Text and destructive colors are readable
- **WHEN** the primary text, secondary text and destructive colors are compared with the background and the card color in light and in dark appearance
- **THEN** every contrast ratio is at least 4.5:1

#### Scenario: Label on an accent-filled surface
- **WHEN** the on-accent color is compared with the accent in light and in dark appearance
- **THEN** every contrast ratio is at least 4.5:1, and the color is white in light and a near-black ink in dark appearance

#### Scenario: Navigation titles
- **WHEN** a tab's navigation bar shows its large title
- **THEN** the title color is the primary text color
