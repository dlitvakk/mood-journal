# Proposal

## Why

Entries are lost whenever the app closes, because a normal launch only has the in-memory repository. A mood journal that forgets everything is not usable, and the Today, History and Insights screens all depend on the data surviving a restart. PLAN.md A3 is next on Student A's list.

## What Changes

- New `FileMoodRepository`: implements the existing `MoodRepository` contract and stores the entries as JSON in a file whose URL is passed in.
- The file is read once when the repository is created. A missing file means an empty list. A file that cannot be decoded is renamed to `entries.corrupt.json`, the event is logged, and the repository starts empty.
- Every change is published immediately on the main thread, then the whole list is written to disk in the background on a private serial queue. A failed write is logged and the next change writes the full list again.
- The dispatch queue is injected through `init`, so tests wait for writes with `queue.sync {}` instead of sleeping.
- `AppDependencies.make` builds `FileMoodRepository` at `Documents/entries.json` on a normal launch and accepts a storage URL so tests never touch real user data. `-uiTesting` still gives an in-memory repository, seeded with `-seedSampleData`.

Owner: Student A. Task covered: A3.

Out of scope: `deleteAll()` and the Settings screen (A5), changes to the `MoodRepository` protocol, file format versioning or migration, encryption, iCloud sync, any feature screen.

## Capabilities

### New Capabilities
- `file-mood-repository`: durable storage of mood entries in a JSON file, including recovery from a missing or corrupt file and background writing.

### Modified Capabilities
- `app-shell`: a normal launch now uses the file-backed repository instead of an empty in-memory one.

## Impact

- New: `MoodJournal/Data/FileMoodRepository.swift`, `MoodJournalTests/FileMoodRepositoryTests.swift`.
- Changed: `MoodJournal/App/AppDependencies.swift`, `MoodJournalTests/AppDependenciesTests.swift`, `README.md`.
- The `MoodRepository` protocol, the models and every UI file stay as they are. Teammates' screens keep working unchanged, because they only see the protocol.
