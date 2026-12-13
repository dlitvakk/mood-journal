# Tasks

## 1. Contract and in-memory implementation

- [ ] 1.1 Write the tests first: in-memory delete all publishes exactly one empty list, publishes nothing when empty, allows adding afterwards, and the default implementation works for a minimal conformer that does not override it; see them fail
- [ ] 1.2 Add `deleteAll()` to `MoodRepository`, the default in a protocol extension and the in-memory override; verify the tests pass

## 2. File implementation

- [ ] 2.1 Write the tests first: delete all persists across a new instance, rewrites the file once as an empty list, leaves a valid file with no corrupt copy, and writes nothing when already empty; see them fail
- [ ] 2.2 Implement `deleteAll()` in `FileMoodRepository`; verify the tests pass
- [ ] 2.3 Add the new line to the shared contract in `PLAN.md`; verify it matches the protocol
- [ ] 2.4 Run the full suite with coverage, then `openspec validate repository-delete-all --strict`; verify both pass

## Workflow follow-up

- Open the pull request and ask Students B, C and D to approve the contract change.
- Archive the change after the pull request is merged.
