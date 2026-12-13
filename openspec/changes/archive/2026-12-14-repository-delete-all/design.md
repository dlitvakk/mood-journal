# Design

## Context

`MoodRepository` is the shared contract of all four students. A change to it needs the teammates' approval, so it is isolated in this small change and merged before the Settings screen is built on it. Both implementations already centralize their writes in one `publish` method. See proposal.md.

## Goals / Non-Goals

**Goals:**
- One operation, one published list, one write.
- No compile errors for anyone who already conforms to the protocol.

**Non-Goals:**
- Undo, partial deletion by date or tag, any UI.

## Decisions

- **Protocol requirement plus a default implementation in an extension.** `deleteAll()` is declared in the protocol, so implementations that override it are called dynamically. The extension default reads the current list through the publisher (the contract guarantees the current list on subscription) and calls `delete(id:)` for each entry. Teammates' test doubles keep compiling. Alternative: a plain requirement, rejected because every existing conformer on someone's branch would stop compiling. Alternative: no protocol change and N calls to `delete(id:)` from the Settings view model, rejected because it publishes N intermediate lists to every screen and writes the file N times.
- **Do nothing when already empty.** This matches "unknown ids are ignored" and avoids a pointless write and an identical list being published again.
- **The file keeps existing as `[]`.** Removing the file would force the missing-file path on the next start and make "deleted" and "never used" look the same on disk. A valid empty array keeps one code path.
- **Threading and ownership.** Same as the other mutations: the caller (main thread) updates the subject and publishes; the file repository then queues one write of the empty snapshot on its private serial queue, capturing only the snapshot and the URL.

## Risks / Trade-offs

- [The default implementation relies on the publisher emitting synchronously on subscription] → that is already a contract guarantee, and a test double that breaks it would break every screen too; the default is covered by a test.
- [Deleting is irreversible] → the confirmation lives in the Settings change; the repository itself stays a plain data operation.
