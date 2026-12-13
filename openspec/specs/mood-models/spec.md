# mood-models Specification

## Purpose
Defines the shared domain types every feature depends on, so mood data, tags and entries mean the same thing in every screen and test.

## Requirements

### Requirement: Moods are ordered from awful to great
`Mood` SHALL have exactly five cases with raw values 1 to 5 in the order awful, bad, okay, good, great, and SHALL compare by raw value.

#### Scenario: Ordering
- **WHEN** all moods are sorted
- **THEN** the result is awful, bad, okay, good, great

### Requirement: Moods have presentation data
Every `Mood` SHALL have a unique non-empty English title, an SF Symbol name that exists, and a color that differs between light and dark appearance.

#### Scenario: Titles
- **WHEN** the titles of all moods are collected
- **THEN** they are five distinct non-empty strings

#### Scenario: Dynamic color
- **WHEN** a mood color is resolved for light and for dark appearance
- **THEN** the two colors are different

### Requirement: Tags have fixed identifiers
`MoodTag` SHALL have exactly the cases sleep, study, work, friends, family, sport, health and weather, whose raw values are used as accessibility identifiers, and each SHALL have a non-empty title and an existing SF Symbol.

#### Scenario: Raw values
- **WHEN** the raw values of all tags are collected
- **THEN** they are exactly sleep, study, work, friends, family, sport, health, weather

### Requirement: Entries are codable
A `MoodEntry` SHALL carry an id, a date, a mood, a set of tags and a note, SHALL be equatable, and SHALL survive a JSON encode and decode unchanged. The note length limit is exposed as `maxNoteLength` equal to 280.

#### Scenario: JSON round trip
- **WHEN** an entry is encoded to JSON and decoded
- **THEN** the decoded entry equals the original

### Requirement: Models do not depend on UIKit
`Mood`, `MoodTag` and `MoodEntry` SHALL be declared without importing UIKit; the mood color is provided by an extension in the UI layer.

#### Scenario: Layering
- **WHEN** the Models folder is inspected
- **THEN** no file imports UIKit
