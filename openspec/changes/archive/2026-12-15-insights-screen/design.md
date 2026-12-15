# Design

## Context

`InsightsViewModel` publishes `loading`, `empty` or `loaded(Summary)` on main and takes `select(_ period:)`. `TodayViewController` sets the visual language: `Theme.background`, cards in `Theme.card` with `Theme.Radius.card`, 20 pt side margins inside a scroll view, `preferredFont` with Dynamic Type. `MascotView` renders the cloud for any `Mood?` via `preview(mood:)`. See proposal.md.

## Goals / Non-Goals

**Goals:**
- Look like a sibling of Today, in light and dark mode and at accessibility text sizes.
- Every number on screen is also available to VoiceOver as a sentence.
- No retain cycles; no work on main beyond rendering.

**Non-Goals:**
- Tapping a bar, scrolling the chart, comparing periods, custom fonts or new colors.

## Decisions

- **Layout.** A `UIScrollView` with a vertical `UIStackView`, like Today: segmented control, chart card, a horizontal stack with the streak and top-mood cards (vertical at accessibility text sizes), the tags card. The empty-state view sits in the same stack and is shown instead of the content. During `loading` nothing but the segmented control is shown, so there is no flash of the empty state.
- **Chart drawing.** `MoodChartView.update(days:animated:)` keeps one `CAShapeLayer` per day. A bar's height is `average / 5` of the plot height, with a rounded top; its fill is `Mood(rawValue: Int(average.rounded()))?.color`. A day with `nil` gets a full-height outline with `lineDashPattern` and no fill. Bars are laid out in `layoutSubviews`, so the chart adapts to width and rotation. Weekday labels (`EEEEE`, from the injected calendar's locale and time zone) appear under bars only for the 7-day period; for 30 days they would overlap.
- **Animation.** On update, each bar animates `transform.scale.y` from 0 to 1 anchored at the bottom over 0.35 s. Skipped when `UIAccessibility.isReduceMotionEnabled` or `animated` is false.
- **Colors.** Positive tag deltas use `Mood.good.color`, negative ones `Mood.awful.color`; text otherwise `Theme.textPrimary` / `Theme.textSecondary`. No new colors.
- **Accessibility.** The chart is one element with label "Average mood over N days: <Mood title>" (mean of the non-empty days, rounded), or "No entries in the last N days". Each card is one element whose label reads its content ("Streak: 3 days"). Identifiers from PLAN.md: `insights.chart`, `insights.period`, `insights.streak`, `insights.topMood`, `insights.empty`.
- **Text sizes.** Labels use `UIFont.rounded` with Dynamic Type. The chart caps its own content size at `extraExtraExtraLarge`, because the weekday letters are decoration and larger sizes squeeze out the bars; the segmented control keeps the system's fixed text size, because scaled titles do not fit the segments. `UIFont.rounded` in `Theme.swift` scaled twice at accessibility sizes (it started from the user's size and then applied `UIFontMetrics` again); it now starts from the default size. This also fixes Settings at those sizes.
- **Mascots.** The top-mood card and the empty state use `MascotView` with `preview(mood:)`, `setVisible(false)` so they do not blink or breathe, and their own accessibility hidden (the card speaks for them). `MascotView` sets the identifier `today.mascot` in `init`; the Insights copies clear it, so UI tests never find two `today.mascot` elements.
- **Threading and ownership.** The view controller owns `Set<AnyCancellable>`; its sink uses `[weak self]`. The segmented control's action calls `viewModel.select`. All computation stays in the ViewModel's background queue.
- **Composition.** `TabBarController.makeInsights` builds `InsightsViewModel(repository:calculator:now:)` from `AppDependencies` (calendar and clock), so UI tests with `-uiTesting -seedSampleData` see the sample data.

## Risks / Trade-offs

- [30 thin bars on a narrow phone] → bars get at least 2 pt gaps and no labels; the VoiceOver summary carries the meaning.
- [Mood colors vary a lot in lightness] → bars are decoration; the numbers are in the cards and the VoiceOver label.
