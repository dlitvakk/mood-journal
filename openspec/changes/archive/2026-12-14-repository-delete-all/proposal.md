# Proposal

## Why

The Settings screen needs a "Delete all entries" action (PLAN.md A5). Today the repository can only delete one entry by id, so removing everything would mean N deletes, N file writes and N intermediate lists published to every screen. A single `deleteAll()` is the honest operation, and because it adds to the shared `MoodRepository` contract, PLAN.md requires it to go in its own pull request that the teammates approve before the Settings screen depends on it.

## What Changes

- `MoodRepository` gains `func deleteAll()`: it removes every entry, publishes one empty list, and does nothing when the list is already empty.
- `InMemoryMoodRepository` and `FileMoodRepository` implement it. The file repository saves an empty list as `[]` in the same file, so the file stays valid.
- A protocol extension provides a default `deleteAll()` that deletes the entries one at a time, so any other type that already conforms to `MoodRepository` (for example a test double on a teammate's branch) keeps compiling without changes.

Owner: Student A. Task covered: A5, part 1 (the contract change). Needs approval from Students B, C and D, because it touches the shared contract.

Out of scope: the Settings screen and its confirmation alert (change `settings-reminders`), undo, deleting settings or the reminder, the corrupt-file backup.

## Capabilities

### New Capabilities

### Modified Capabilities
- `mood-repository`: the contract gains a delete-all operation.
- `file-mood-repository`: deleting everything is saved to disk.

## Impact

- Changed: `MoodJournal/Data/MoodRepository.swift`, `InMemoryMoodRepository.swift`, `FileMoodRepository.swift`, and their three test files.
- Teammates' code does not need to change: the default implementation covers existing conformers, and no existing call site is affected.
- `PLAN.md` section 3 (shared contracts) gets the new line.
