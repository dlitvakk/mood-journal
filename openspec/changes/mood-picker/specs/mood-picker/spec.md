## ADDED Requirements

### Requirement: Present the five moods in order

The picker SHALL present the five moods in model order using `Mood.title` and `Mood.symbolName`, with identifiers `mood.awful`, `mood.bad`, `mood.okay`, `mood.good` and `mood.great`.

#### Scenario: Empty selection

- **WHEN** a host creates a picker with no selected mood
- **THEN** all five choices are available and none is marked as selected

### Requirement: Distinguish user selection from a host update

The picker SHALL set its selected mood before calling `onChange` and generating selection feedback for a new user selection. Assigning `selectedMood` from the host SHALL only refresh presentation.

#### Scenario: User selects and changes a mood

- **WHEN** a user taps a new mood
- **THEN** the previous selection clears and the picker notifies its host once
- **AND** tapping the selected mood again leaves the selection unchanged

#### Scenario: Host preloads or clears a mood

- **WHEN** a host assigns a mood or nil to `selectedMood`
- **THEN** the buttons reflect that selection without notifying the host or firing haptic feedback

### Requirement: Make each choice accessible

The picker SHALL communicate selection with a visible checkmark, an outline tinted with the existing mood color and an accessibility selected trait. It SHALL support scaled text in both appearances.

#### Scenario: Accessibility text or a narrow container

- **WHEN** the user selects an accessibility text size or the available width cannot fit five 44-point controls
- **THEN** the picker lays out its choices vertically with 44-point minimum tap targets
