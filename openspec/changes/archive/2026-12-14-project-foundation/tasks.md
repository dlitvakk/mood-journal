# Tasks

## 1. Project skeleton (A1)

- [x] 1.1 Create `project.yml` and generate `MoodJournal.xcodeproj` with app, unit-test and UI-test targets, iOS 17, no storyboard; verify `xcodegen generate` succeeds and the project builds
- [x] 1.2 Add the folder layout, the models, the UI-layer mood colors, the design tokens and the placeholder screen; verify the app target compiles
- [x] 1.3 Add `AppDelegate`, `SceneDelegate`, `AppDependencies` and the four-tab `TabBarController`; verify the app launches with four tabs (UI tests `testShowsFourTabs` and `testCanSwitchBetweenTabs`)
- [x] 1.4 Enable coverage gathering in the scheme; verify `xccov` reports a coverage percentage after a test run

## 2. Data (A2)

- [x] 2.1 Add the `MoodRepository` protocol and `InMemoryMoodRepository`, with tests for immediate publish, ordering, update, delete, unknown ids and late subscribers; verify the tests pass
- [x] 2.2 Add `SampleData` with tests for 14 days, all moods, determinism and note limits; verify the tests pass
- [x] 2.3 Test `AppDependencies.make` for each launch-argument combination; verify the tests pass

## 3. Test tooling and CI (A4)

- [x] 3.1 Add `trackForMemoryLeaks` and deterministic `TestSupport`, and use them in the tab bar and repository tests; verify the suite passes
- [x] 3.2 Add the GitHub Actions workflow with the coverage report and 50% gate; verify the same `xcodebuild` command passes locally (35 unit and 2 UI tests, 98% app coverage)
- [x] 3.3 Verify the workflow runs green on GitHub after the repository exists and the branch is pushed (pull request #1: the `test` check passed in 6 minutes)
- [ ] 3.4 Protect `main` on GitHub (pull request with 1 approval, required status check). Deferred by the student's decision; revisit when teammates have joined the repository

## 4. Integration

- [x] 4.1 Run the full suite once more after removing code comments and confirm it still passes

## Workflow follow-up

- Run `openspec validate project-foundation --strict`.
- Archive the change once 3.3 is done; 3.4 stays open as a deferred item.
