# Proposal

## Why

The Insights screen needs one object that turns the repository's entries into what the screen shows, recomputes when entries or the chosen period change, and keeps the work off the main thread. Building it before the screen lets it be tested without UIKit and gives the presentation its background-computation example. PLAN.md D2 names `InsightsViewModel(repository:calculator:)` and its tests.

## What Changes

- New `InsightsViewModel` with a `statePublisher` (loading, empty, or a loaded summary) and `select(_ period:)` for 7 or 30 days, following the `SettingsViewModel` style (`CurrentValueSubject` state, no `import UIKit`).
- The summary holds the daily averages for the period, the streak, the most frequent mood and the top 3 tag impacts, all from `InsightsCalculator` (D1).
- Computation runs on a background queue and results arrive on main. The queue and the clock (`now`) are injectable with production defaults, so tests are deterministic.

Owner: Student D. Task covered: the ViewModel half of D2.

Out of scope: `InsightsViewController`, `MoodChartView`, the cards, tab wiring and accessibility identifiers (the screen half of D2); the UI test (D3); text formatting for display.

## Capabilities

### New Capabilities
- `insights-view-model`: presentation state for the Insights screen, recomputed in the background.

### Modified Capabilities

None.

## Impact

- New: `MoodJournal/Features/Insights/InsightsViewModel.swift`, `MoodJournalTests/InsightsViewModelTests.swift`.
- Changed: `MoodJournal.xcodeproj` (regenerated from `project.yml`).
- Builds on `insights-calculator` (D1), which must be merged first; no contract or teammate file changes.
