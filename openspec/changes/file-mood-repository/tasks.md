# Tasks

## 1. Loading and recovery

- [x] 1.1 Write the loading tests first (missing file, valid file in arbitrary order, broken JSON moved to `entries.corrupt.json`, older corrupt copy replaced, first list is never empty when the file has data, no file created for a missing file) using a temporary folder and an injected serial queue; run them with `xcodebuild test` and see them fail
- [x] 1.2 Add `FileMoodRepository` with `init(fileURL:queue:)`, the synchronous load on the queue, the corrupt-file rename and `os.Logger` logging; verify the loading tests pass

## 2. Saving

- [ ] 2.1 Write the saving tests first (add, update and delete persist across a new instance, unknown ids publish nothing and do not rewrite the file, add-then-update keeps the latest version, parent folder is created, first entry creates the file); run them and see them fail
- [ ] 2.2 Implement `add`, `update` and `delete` with immediate publishing and background atomic writes of a snapshot; verify the saving tests pass
- [ ] 2.3 Write and pass the failure tests: a write to an unwritable location leaves the published list correct, and the next change after the location becomes writable writes the complete list
- [ ] 2.4 Write and pass the lifetime test: a repository released with a write queued is deallocated (`trackForMemoryLeaks`) and the file still holds the entry after `queue.sync {}`

## 3. Wiring and documentation

- [ ] 3.1 Update `AppDependenciesTests` first for the new behavior (normal launch with a temporary storage URL is empty, keeps data across two `make` calls, `-uiTesting` never creates the file, default URL is `entries.json` in Documents), see them fail, then add `storageURL` to `AppDependencies.make` and build `FileMoodRepository` for a normal launch; verify the tests pass
- [ ] 3.2 Update the launch-argument table and the layout section in `README.md`; verify the text matches the behavior
- [ ] 3.3 Run the full suite (unit and UI tests) with coverage; verify it passes and app coverage stays above 50%
- [ ] 3.4 Run `openspec validate file-mood-repository --strict`; verify it passes

## Workflow follow-up

- Open the pull request and wait for the `test` check to pass.
- Archive the change after the pull request is merged.
