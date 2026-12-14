# Tasks

## 1. Project wiring

- [x] 1.1 Add empty `MoodJournal/Services/InsightsCalculator.swift` and `MoodJournalTests/InsightsCalculatorTests.swift`, regenerate the project from `project.yml` keeping the existing `LastUpgradeCheck` values; verify `xcodebuild build-for-testing` succeeds

## 2. Daily averages

- [x] 2.1 Write the `dailyAverages` tests first (several entries on a day, missing days, empty input, midnight, month boundary, entries outside the window, non-positive window) and see them fail with `xcodebuild test`
- [x] 2.2 Add `DayAverage`, `InsightsCalculator` and `dailyAverages`; verify the tests pass

## 3. Streak and most frequent mood

- [x] 3.1 Write the `streak` and `mostFrequentMood` tests first (through today, from yesterday, broken, several entries a day, empty; clear winner, tie, empty) and see them fail
- [x] 3.2 Implement `streak` and `mostFrequentMood`; verify the tests pass

## 4. Tag impact

- [x] 4.1 Write the `tagImpacts` tests first (positive and negative tags, tag on 2 entries skipped, sorting by magnitude, stable order on equal magnitude, empty) and see them fail
- [x] 4.2 Add `TagImpact` and implement `tagImpacts`; verify the tests pass

## 5. Integration

- [x] 5.1 Run the full suite (unit and UI tests) with coverage; verify it passes and app coverage stays above 50%
- [x] 5.2 Run `openspec validate insights-calculator --strict`; verify it passes

## Workflow follow-up

- Open the pull request and wait for the `test` check to pass.
- Archive the change after the pull request is merged.
