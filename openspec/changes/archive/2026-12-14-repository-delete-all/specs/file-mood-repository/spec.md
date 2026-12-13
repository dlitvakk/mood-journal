# Spec Delta

## ADDED Requirements

### Requirement: Delete all is saved as an empty list
When all entries are deleted, a `FileMoodRepository` SHALL publish the empty list at once and write an empty list to the same file in the background, so the file stays valid and a new repository on it publishes nothing.

#### Scenario: Persists across instances
- **WHEN** entries are deleted all at once and, after pending writes finish, a new repository is created on the same file
- **THEN** the new repository publishes an empty list

#### Scenario: One write for the whole operation
- **WHEN** delete all is called on a repository with several entries
- **THEN** the file is rewritten once as an empty list, not once per entry

#### Scenario: File remains valid
- **WHEN** delete all has been saved
- **THEN** the file at the storage URL exists and no corrupt copy is created when a new repository reads it

#### Scenario: Already empty
- **WHEN** delete all is called on an empty repository whose file was removed
- **THEN** no file is written
