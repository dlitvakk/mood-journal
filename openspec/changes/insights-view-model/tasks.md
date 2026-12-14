# Tasks

## 1. Project wiring

- [x] 1.1 Add empty `MoodJournal/Features/Insights/InsightsViewModel.swift` and `MoodJournalTests/InsightsViewModelTests.swift`, regenerate the project keeping `LastUpgradeCheck`; verify the build succeeds

## 2. States and summary

- [ ] 2.1 Write the tests first (loading before the queue runs, empty, default week summary, top tags capped at 3, old entries only, main-thread delivery, deallocation) and see them fail
- [ ] 2.2 Implement `InsightsViewModel` with the background pipeline; verify the tests pass

## 3. Recompute

- [ ] 3.1 Write the tests first (selecting `month` publishes 30 days; adding an entry publishes a new summary) and see them fail or confirm they need the new API
- [ ] 3.2 Implement `select(_:)`; verify the tests pass

## 4. Integration

- [ ] 4.1 Run the full suite with coverage; verify it passes and coverage stays above 50%
- [ ] 4.2 Run `openspec validate insights-view-model --strict`; verify it passes

## Workflow follow-up

- Open the pull request after `insights-calculator` is merged, and wait for the `test` check.
- Archive the change after the pull request is merged.
