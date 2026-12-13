# Spec Delta

## MODIFIED Requirements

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
