# Spec Delta

## ADDED Requirements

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
