# Proposal

## Why

The other three students are blocked until the project skeleton, the shared contracts and an in-memory data source exist (PLAN.md: A1 and A2 are priority 1, A4 provides the leak-test helper and CI). The code for these tasks was written first; this change records it as the spec so later changes build on a documented baseline.

## What Changes

- A1: XcodeGen-generated UIKit project `MoodJournal` (iOS 17, no storyboard) with unit and UI test targets, coverage enabled, the agreed folder layout, the shared models (`Mood`, `MoodTag`, `MoodEntry`), shared design tokens and a `TabBarController` with four placeholder tabs.
- A2: `MoodRepository` contract, `InMemoryMoodRepository`, and deterministic `SampleData`.
- `AppDependencies` composition root that reads the `-uiTesting` and `-seedSampleData` launch arguments.
- A4: `trackForMemoryLeaks` test helper and a GitHub Actions workflow that runs the unit and UI tests, reports coverage and fails below 50%.

Owner: Student A. Tasks covered: A1, A2, A4.

Out of scope: `FileMoodRepository` (A3), Settings screen and `deleteAll()` (A5), `CONTRIBUTIONS.md` (A6), any feature screen, the mascot.

## Capabilities

### New Capabilities
- `mood-models`: the shared domain types and their presentation helpers.
- `mood-repository`: the repository contract and its in-memory implementation with sample data.
- `app-shell`: app launch, dependency composition from launch arguments, and the four-tab structure.
- `test-infrastructure`: the leak-tracking helper, deterministic test support and the CI workflow with a coverage gate.

### Modified Capabilities

## Impact

- New: `project.yml`, `MoodJournal.xcodeproj`, `MoodJournal/`, `MoodJournalTests/`, `MoodJournalUITests/`, `.github/`, `README.md`, `PLAN.md`, `.gitignore`.
- No existing code is changed.
