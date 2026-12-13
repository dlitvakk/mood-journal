# mood-repository Specification

## Purpose
Defines how mood entries are stored and observed, with an in-memory implementation and deterministic sample data so features and tests can run before persistence exists.

## Requirements

### Requirement: Repository publishes the current list then every change
A `MoodRepository` SHALL expose a publisher that emits the current list immediately on subscription and again after every change that alters the list.

#### Scenario: Immediate value
- **WHEN** a subscriber attaches to a repository holding one entry
- **THEN** it receives that one-entry list at once

#### Scenario: Change notifications
- **WHEN** two entries are added one after another
- **THEN** the subscriber receives the empty list, then a list of one, then a list of two

### Requirement: Entries are ordered newest first
Every published list SHALL be sorted by date from newest to oldest, including the initial list and after updates that change a date.

#### Scenario: Initial order
- **WHEN** a repository is created with entries in arbitrary order
- **THEN** the published list is newest first

#### Scenario: Several entries on one day
- **WHEN** a morning and an evening entry of the same day are added
- **THEN** both are kept and the evening entry comes first

### Requirement: Update and delete act on known ids only
`update` SHALL replace the entry with the same id and `delete` SHALL remove the entry with that id. An unknown id SHALL be ignored and SHALL NOT publish a new value.

#### Scenario: Update
- **WHEN** an existing entry is updated with a new mood and note
- **THEN** the published list contains the changed entry

#### Scenario: Unknown update
- **WHEN** an entry with an unknown id is updated
- **THEN** nothing changes and no extra value is published

#### Scenario: Unknown delete
- **WHEN** an unknown id is deleted
- **THEN** nothing changes and no extra value is published

### Requirement: In-memory repository does not persist
`InMemoryMoodRepository` SHALL keep entries only in memory, publish synchronously on the thread that changes it, and release its resources when no longer referenced.

#### Scenario: Late subscriber
- **WHEN** a subscriber attaches after several changes
- **THEN** it receives only the latest list, once

### Requirement: Sample data covers fourteen days deterministically
`SampleData.entries(today:calendar:)` SHALL return entries on 14 consecutive days ending on the day of `today`, using every mood and at least six tags, with more than one entry on some days, notes within the length limit, unique and stable ids, and identical output for identical input.

#### Scenario: Coverage
- **WHEN** sample data is generated for a fixed date and calendar
- **THEN** it spans 14 distinct days, none in the future, and uses all five moods

#### Scenario: Determinism
- **WHEN** sample data is generated twice with the same input
- **THEN** the two results are equal, ids included

### Requirement: Delete all removes every entry in one change
A `MoodRepository` SHALL provide a delete-all operation that removes every entry and publishes a single empty list. When the list is already empty it SHALL do nothing and publish nothing.

#### Scenario: Delete everything
- **WHEN** a repository holding three entries is told to delete all
- **THEN** subscribers receive exactly one new list, and it is empty

#### Scenario: Already empty
- **WHEN** delete all is called on an empty repository
- **THEN** nothing is published

#### Scenario: Usable afterwards
- **WHEN** an entry is added after delete all
- **THEN** it is published as the only entry

#### Scenario: Existing conformers keep working
- **WHEN** a type conforms to the repository contract without providing its own delete-all
- **THEN** delete all still removes every entry by deleting them one at a time
