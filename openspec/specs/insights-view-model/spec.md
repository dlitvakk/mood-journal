# insights-view-model Specification

## Purpose
Gives the Insights screen its state: loading, empty, or a summary of the selected period, recomputed off the main thread whenever entries or the period change.

## Requirements

### Requirement: Initial and empty states
The ViewModel SHALL publish `loading` until the first computation finishes, then `empty` when the repository holds no entries.

#### Scenario: Before the first result
- **WHEN** the background queue has not run yet
- **THEN** the only published state is `loading`

#### Scenario: No entries
- **WHEN** the repository is empty
- **THEN** the state becomes `empty`

### Requirement: Summary of the selected period
With entries present, the ViewModel SHALL publish `loaded` with the daily averages for the selected period, the streak over all entries, and the most frequent mood and at most 3 tag impacts for the entries inside the period.

#### Scenario: Default week
- **WHEN** entries exist and no period has been selected
- **THEN** the summary has period `week` and 7 days, ending today

#### Scenario: Top tags capped
- **WHEN** more than 3 tags qualify for an impact
- **THEN** only the first 3 from the calculator are published

#### Scenario: Old entries only
- **WHEN** every entry is older than the selected period
- **THEN** the state is `loaded` with all days `nil`, no most frequent mood and no tags

### Requirement: Recompute on change
The ViewModel SHALL publish a new state when the period is selected or the repository's entries change.

#### Scenario: Switching to 30 days
- **WHEN** `month` is selected
- **THEN** a summary with 30 days is published

#### Scenario: New entry
- **WHEN** an entry is added to the repository
- **THEN** a new summary including it is published

### Requirement: Threading
The ViewModel SHALL compute on its background queue and deliver every state on the main thread.

#### Scenario: Delivery on main
- **WHEN** a state is published
- **THEN** it arrives on the main thread

#### Scenario: Work off main
- **WHEN** the injected queue is suspended
- **THEN** no state beyond `loading` is published until it resumes

### Requirement: No leaks
Releasing the ViewModel SHALL deallocate it even with its subscription active.

#### Scenario: Deallocation
- **WHEN** the last reference to the ViewModel is dropped
- **THEN** it is deallocated
