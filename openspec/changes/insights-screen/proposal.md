# Proposal

## Why

The Insights tab still shows a placeholder, although its data (`InsightsCalculator`, D1) and its state (`InsightsViewModel`) are merged, and the cloud mascot (`MascotView`, B) now exists for the "Most often" card and the empty state. PLAN.md D2 (the screen half) and D3 (its UI test) are what is left of Student D's code work.

## What Changes

- New `InsightsViewController` bound to `InsightsViewModel`: a "7 days / 30 days" segmented control, a chart card, a row with the streak and most-frequent-mood cards, and a "What affects you" card with up to 3 tags. An empty state with the neutral mascot replaces the content when there are no entries.
- New `MoodChartView`: one rounded bar per day drawn with `CAShapeLayer`, height proportional to the day's average, color of the nearest `Mood.color`, a dashed outline for days without entries, a grow animation when data changes (skipped with Reduce Motion), and a VoiceOver summary.
- The Insights tab shows the new screen instead of the placeholder.
- A UI test launches with sample data, checks the chart and streak, and switches to 30 days.
- Visual style follows the Today screen and `Theme`: background and card colors, 20 pt card radius, rounded system font with Dynamic Type, 20 pt side margins.

Owner: Student D. Tasks covered: D2 (screen), D3.

Out of scope: changes to `InsightsViewModel`, `InsightsCalculator`, `MascotView` or the theme; History and other tabs; the presentation (D4).

## Capabilities

### New Capabilities
- `insights-screen`: the Insights tab's UI, chart and accessibility.

### Modified Capabilities

None. The tab wiring is covered by this capability's requirements.

## Impact

- New: `MoodJournal/Features/Insights/InsightsViewController.swift`, `MoodJournal/Features/Insights/MoodChartView.swift`, `MoodJournalTests/InsightsViewControllerTests.swift`, `MoodJournalTests/MoodChartViewTests.swift`, `MoodJournalUITests/InsightsUITests.swift`.
- Changed: `MoodJournal/App/TabBarController.swift` (`makeInsights`), `MoodJournalTests/TabBarControllerTests.swift`, `MoodJournal.xcodeproj`.
