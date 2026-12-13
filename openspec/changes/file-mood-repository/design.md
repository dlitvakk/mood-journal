# Design

## Context

`MoodRepository` already promises: the current list on subscription, newest first, values on the main thread, unknown ids ignored. `InMemoryMoodRepository` meets it with a `CurrentValueSubject`. The three feature screens and `AppDependencies` only see the protocol, so the file-backed version must be a drop-in replacement. See proposal.md.

## Goals / Non-Goals

**Goals:**
- Same observable behavior as the in-memory repository, plus durability.
- Never block the main thread on a write; never lose data because of a half-written file.
- Deterministic tests with no sleeps.

**Non-Goals:**
- Changing the protocol, versioning the file format, coalescing or debouncing writes, encryption.

## Decisions

- **Load in `init`, on the private queue, and wait (`queue.sync`).** The first emitted list is the real data, so no screen ever flashes an empty state, and the protocol promise "current list right after subscription" holds. The file is a few kilobytes, so the wait is negligible. Alternative: load asynchronously and emit `[]` first, rejected because it breaks the promise and causes UI flicker.
- **Publish immediately, write in the background.** `add`, `update` and `delete` change a `CurrentValueSubject` on the calling thread, then capture a snapshot of the sorted list and enqueue one write. The UI never waits on disk. Alternative: write first, publish after, rejected because it ties the UI to disk speed and needs an error path the protocol does not have.
- **Whole-file atomic write of a snapshot.** Each write encodes the full list and uses an atomic write (temporary file, then rename), so a crash mid-write leaves the old file intact. The queued closure captures only the URL, the encoder output and the logger, never `self`. That is what lets the repository be released while writes are pending, and the last write always carries the latest list, so a failed write is repaired by the next change.
- **Injected `DispatchQueue`.** Production uses `DispatchQueue(label: "mood.repository.io")`. Tests pass their own serial queue and call `queue.sync {}` as a barrier. Alternative: a public `flush()`, rejected because production code would carry a method only tests use.
- **Threading and ownership.** The caller (main thread, like the in-memory repository) mutates the subject, so subscribers receive values on the main thread without hopping. The private serial queue does only file reads, writes and the corrupt-file rename. Subscribers own their `AnyCancellable`s as before; the repository owns only the subject and the queue. `init` is the one place that blocks on the queue.
- **Failure handling.** Missing file: empty list, no log. Undecodable file: remove an older `entries.corrupt.json`, move the file there, log, empty list. Unreadable for another reason (permissions, I/O): log and start empty without moving the file, because its content may still be good. Write failure: log only.
- **Encoding.** `JSONEncoder` with ISO 8601 dates and sorted keys; `JSONDecoder` with ISO 8601 dates. The parent folder is created on the first write if it is missing, so tests can use a fresh temporary folder.
- **Logging.** `os.Logger` with the bundle identifier as subsystem and `storage` as category. Messages carry no entry content, because notes are private.
- **Composition.** `AppDependencies.make` gets a `storageURL` parameter whose default is `Documents/entries.json` and a `queue` parameter whose default is the production queue. Tests pass a temporary URL and their own queue, so two launches in one test share an ordering barrier. The `-uiTesting` branch stays in-memory and reads neither parameter.

## Risks / Trade-offs

- [Blocking the main thread in `init`] → one small file read at launch; revisit with a loading state only if the file ever grows large.
- [Two writes in flight rewrite the full list each time] → acceptable for a few hundred entries; a snapshot per change keeps ordering trivially correct.
- [A force-quit between publish and write loses the last change] → accepted; the write is queued the moment the change is made and finishes in milliseconds.
- [Corrupt-file recovery silently starts empty] → the original bytes stay in `entries.corrupt.json`, and the event is logged.
- [Adding `deleteAll()` for Settings later changes this class] → planned as its own change (A5), with a contract change in a separate pull request.
