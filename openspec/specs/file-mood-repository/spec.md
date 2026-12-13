# file-mood-repository Specification

## Purpose
Keeps mood entries on disk so they survive an app restart, and recovers safely when the file is missing or damaged, while giving the rest of the app the same repository contract as the in-memory version.

## Requirements

### Requirement: Entries survive creating a new repository on the same file
A `FileMoodRepository` SHALL store its entries as a JSON array in the file at the URL it is given, so a new repository created on that URL publishes the entries the previous one held.

#### Scenario: Entries persist
- **WHEN** an entry is added and, after pending writes finish, a new repository is created on the same file
- **THEN** the new repository publishes that entry with the same id, date, mood, tags and note

#### Scenario: Update and delete persist
- **WHEN** one entry is updated and another is deleted, and a new repository is created on the same file
- **THEN** it publishes the updated entry and no longer publishes the deleted one

### Requirement: Same contract as the in-memory repository
A `FileMoodRepository` SHALL publish the current list on subscription and after every change, newest first, deliver values on the main thread, and ignore updates and deletes for unknown ids.

#### Scenario: Newest first after loading
- **WHEN** the file holds entries saved in arbitrary order
- **THEN** the first published list is sorted newest first

#### Scenario: Unknown ids
- **WHEN** an unknown id is updated or deleted
- **THEN** nothing is published and the file is not rewritten

#### Scenario: Immediate first list
- **WHEN** a subscriber attaches right after the repository is created on a file with entries
- **THEN** it receives those entries at once, with no empty list first

### Requirement: Missing file means an empty list
When the file does not exist, a `FileMoodRepository` SHALL start with an empty list and SHALL create the file only when the first change is written.

#### Scenario: No file yet
- **WHEN** a repository is created on a URL where no file exists
- **THEN** it publishes an empty list and no file or corrupt copy is created

#### Scenario: First entry creates the file
- **WHEN** the first entry is added and pending writes finish
- **THEN** the file exists and holds that entry

### Requirement: A corrupt file is set aside, not deleted
When the file exists but cannot be decoded, a `FileMoodRepository` SHALL rename it to `entries.corrupt.json` in the same folder, replacing an older copy, SHALL log the event, and SHALL start with an empty list.

#### Scenario: Broken JSON
- **WHEN** a repository is created on a file that holds invalid JSON
- **THEN** it publishes an empty list, the original bytes are available in `entries.corrupt.json`, and no file remains at the original URL

#### Scenario: Usable after recovery
- **WHEN** an entry is added after recovering from a corrupt file
- **THEN** a new valid file is written and a later repository on that URL publishes the entry

#### Scenario: Older corrupt copy
- **WHEN** a corrupt file is found while `entries.corrupt.json` already exists
- **THEN** the older copy is replaced by the newer corrupt file

### Requirement: Changes are published at once and written in the background
Each change SHALL be published immediately and then written to disk in full, atomically, on a private serial queue, in the order the changes were made. A failed write SHALL be logged and SHALL NOT change what is published, and the next change SHALL write the complete current list.

#### Scenario: Writes keep their order
- **WHEN** an entry is added and then immediately updated
- **THEN** after pending writes finish the file holds the updated entry, never the earlier version

#### Scenario: Write failure
- **WHEN** a write fails because the file cannot be written
- **THEN** the published list still contains the change and the failure is logged

#### Scenario: Recovery after a failed write
- **WHEN** a later change is made once the file can be written again
- **THEN** the file holds the complete list, including the change whose write failed

### Requirement: Pending writes finish after release and nothing leaks
A `FileMoodRepository` SHALL NOT be retained by its own queue work, so it is released when no longer referenced, and a write already queued SHALL still complete.

#### Scenario: Released with a write queued
- **WHEN** an entry is added and the repository is released before the write runs
- **THEN** the repository is deallocated and the file still holds the entry once the queue drains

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
