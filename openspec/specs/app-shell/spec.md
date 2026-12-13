# app-shell Specification

## Purpose
Defines how the app starts, where its dependencies are created, and the four-tab structure that each feature owner plugs into.

## Requirements

### Requirement: Dependencies are composed from launch arguments
`AppDependencies.make` SHALL create the repository, calendar and clock in one place. A normal launch SHALL use a file-backed repository at `Documents/entries.json`, and `make` SHALL accept a different storage URL so tests never touch real user data. The launch argument `-uiTesting` SHALL give an empty in-memory repository, `-uiTesting -seedSampleData` SHALL fill it from `SampleData`, and `-seedSampleData` alone SHALL have no effect.

#### Scenario: Normal launch
- **WHEN** no launch arguments are given and no file exists at the storage URL
- **THEN** the repository is empty

#### Scenario: Normal launch keeps data
- **WHEN** an entry is added in a normal launch and dependencies are made again with the same storage URL after pending writes finish
- **THEN** the second repository holds that entry

#### Scenario: Default storage location
- **WHEN** no storage URL is passed
- **THEN** the file is `entries.json` in the app's Documents folder

#### Scenario: UI testing never writes to disk
- **WHEN** the arguments include `-uiTesting`
- **THEN** the repository is in-memory and no file is created at the storage URL

#### Scenario: Seeded UI testing
- **WHEN** the arguments are `-uiTesting -seedSampleData`
- **THEN** the repository holds the sample entries

#### Scenario: Seed flag alone
- **WHEN** only `-seedSampleData` is given and no file exists at the storage URL
- **THEN** the repository is empty

#### Scenario: Injected clock and calendar
- **WHEN** a clock and calendar are passed to `make`
- **THEN** the resulting dependencies return them unchanged

### Requirement: App has four tabs in a fixed order
The root screen SHALL be a tab bar with the tabs Today, History, Insights and Settings, in that order, titled "Today", "History", "Insights" and "Settings", each in a navigation controller with large titles and a custom vector icon from the asset catalog.

#### Scenario: Tab titles
- **WHEN** the tab bar is created
- **THEN** its tab titles are Today, History, Insights, Settings in order

#### Scenario: Navigation
- **WHEN** each tab is inspected
- **THEN** it is a navigation controller whose bar prefers large titles and whose tab has an icon

#### Scenario: Custom icons
- **WHEN** the tab items are inspected
- **THEN** each tab shows its own custom icon (calendar, clock, bars, sliders in the order of the tabs), rendered as a template so the system tints it

#### Scenario: Selected and unselected color
- **WHEN** a tab is selected
- **THEN** its icon is drawn in the app accent color, and the other tabs' icons in the standard gray, in both light and dark appearance

#### Scenario: Existing tab wiring keeps working
- **WHEN** a feature owner builds a tab with the existing `wrap` call that passes a symbol name and an identifier
- **THEN** the tab still shows the custom icon for that identifier and no call site needs to change

### Requirement: Tabs expose accessibility identifiers
The tab items SHALL have the identifiers `tab.today`, `tab.history`, `tab.insights` and `tab.settings`.

#### Scenario: Identifiers
- **WHEN** the tab items are inspected
- **THEN** their identifiers are tab.today, tab.history, tab.insights, tab.settings in order

### Requirement: Unfinished tabs show a placeholder
A tab whose feature is not implemented SHALL show a placeholder screen with the tab title, an icon and a short message, supporting Dynamic Type.

#### Scenario: Placeholder
- **WHEN** a placeholder screen loads its view
- **THEN** it shows content and is released without leaking

### Requirement: Shared design tokens
The app SHALL provide shared spacing on a 4-point grid, corner radii, a lilac accent color, an on-accent color for content drawn on accent-filled surfaces, background colors and a rounded Dynamic Type font helper for all screens to use. In both light and dark appearance the accent SHALL have a contrast ratio of at least 4.5:1 against the standard and the card backgrounds, and the on-accent color SHALL have at least 4.5:1 against the accent.

#### Scenario: Font scaling
- **WHEN** a screen needs text
- **THEN** it can obtain a rounded font that scales with the user's text size

#### Scenario: Accent is lilac
- **WHEN** the accent color is resolved in light and in dark appearance
- **THEN** it is `#6A5AE0` in light and `#9A8DFF` in dark

#### Scenario: Accent is readable on backgrounds
- **WHEN** the accent is compared with the background and the card color in light and in dark appearance
- **THEN** every contrast ratio is at least 4.5:1

#### Scenario: Label on an accent-filled surface
- **WHEN** the on-accent color is compared with the accent in light and in dark appearance
- **THEN** every contrast ratio is at least 4.5:1, and the color is white in light and a near-black ink in dark appearance

### Requirement: Project builds without storyboards
The app SHALL be built programmatically with a scene delegate that installs the tab bar, target iOS 17, and have no storyboard.

#### Scenario: Launch
- **WHEN** the app is launched on an iPhone simulator
- **THEN** four tabs are visible and each can be selected, showing its screen title
