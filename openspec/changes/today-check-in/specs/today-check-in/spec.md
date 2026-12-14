## ADDED Requirements

### Requirement: Enter a mood draft on Today

The Today tab SHALL provide a single mood selection, optional multi-select tags and an optional note limited to 280 characters.

#### Scenario: Preview a mood

- **WHEN** a user chooses or changes the mood
- **THEN** the mascot previews the current draft and the saved phrase remains available

#### Scenario: Edit a note while the keyboard is open

- **WHEN** a user edits the note
- **THEN** the form keeps the control reachable and updates the character counter for committed text

### Requirement: Save a journal entry

The form SHALL accept Save only with a mood selected and write one entry with the selected mood, tags, current date and trimmed note.

#### Scenario: Save an entry

- **WHEN** the user taps Save with a selected mood
- **THEN** the repository receives one entry
- **AND** the form clears and the mascot shows the saved reaction

#### Scenario: Reopen Today on a new local day

- **WHEN** the app returns to Today after midnight
- **THEN** the mascot reflects the latest entry for the current day or the neutral greeting
- **AND** any existing draft remains available
