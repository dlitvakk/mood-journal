# Proposal

## Why

The Insights screen needs numbers before it can draw anything: the average mood per day for the chart, the current streak, the most frequent mood and which tags go with better or worse days. Keeping that logic in a pure, UIKit-free type makes it fast to test and is the cheapest place in the app to raise coverage. PLAN.md D1 is the first task on Student D's list and depends only on the models that are already merged.

## What Changes

- New `InsightsCalculator` value type with an injected `Calendar` and four pure functions: `dailyAverages`, `streak`, `mostFrequentMood` and `tagImpacts`, with the signatures from PLAN.md D1.
- New value types `DayAverage` and `TagImpact`, both `Equatable`.
- Mood values are the `Mood` raw values, 1 (awful) to 5 (great). Several entries on one day are averaged, as PLAN.md section 3 says.

Owner: Student D. Task covered: D1.

Out of scope: the Insights screen, `InsightsViewModel`, the chart view and any threading (D2); the UI test (D3); any change to `Mood`, `MoodTag`, `MoodEntry` or `MoodRepository`.

## Capabilities

### New Capabilities
- `insights-calculator`: pure statistics over mood entries for the Insights screen.

### Modified Capabilities

None.

## Impact

- New: `MoodJournal/Services/InsightsCalculator.swift`, `MoodJournalTests/InsightsCalculatorTests.swift`.
- Changed: `MoodJournal.xcodeproj` (the two files are added by regenerating it from `project.yml`).
- No existing source file changes, so no teammate is affected.
