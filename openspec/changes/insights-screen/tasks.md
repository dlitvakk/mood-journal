# Tasks

## 1. Project wiring

- [x] 1.1 Add empty `InsightsViewController.swift`, `MoodChartView.swift` and the three test files, add them to the project by hand next to their sibling files (a teammate added files by hand, so regenerating would rewrite their entries); verify the build succeeds

## 2. Chart

- [x] 2.1 Write `MoodChartViewTests` first (bar count, dashed empty days, nearest-mood color, VoiceOver summary for data and for an empty period) and see them fail
- [x] 2.2 Implement `MoodChartView` with `CAShapeLayer` bars, weekday labels for 7 days and the grow animation; verify the tests pass

## 3. Screen

- [x] 3.1 Write `InsightsViewControllerTests` first (empty state, first entry hides it, streak and top-mood wording, tag rows and the no-tags hint, 30 days via the segmented control, deallocation of controller and ViewModel) and see them fail
- [x] 3.2 Implement `InsightsViewController`; verify the tests pass
- [x] 3.3 Update `TabBarControllerTests` first to expect `InsightsViewController` on the Insights tab, see it fail, then change `makeInsights`; verify it passes

## 4. UI test and checks

- [x] 4.1 Write `InsightsUITests` (launch with `-uiTesting -seedSampleData`, open Insights, chart and streak exist, select 30 days, chart label mentions 30 days) and verify it passes
- [x] 4.2 Capture light, dark and largest Dynamic Type screenshots in the simulator and check the layout by eye
- [x] 4.3 Run the full suite with coverage; verify it passes and coverage stays above 50%
- [x] 4.4 Run `openspec validate insights-screen --strict`; verify it passes

## Workflow follow-up

- Open the pull request with the screenshots and wait for the `test` check.
- Archive the change after the pull request is merged.
