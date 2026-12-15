# insights-screen Specification

## Purpose
Shows the Insights tab: a 7 or 30 day mood chart, the streak, the most frequent mood and the tags that go with better or worse moods, with an empty state and full VoiceOver support.

## Requirements

### Requirement: Insights tab shows the screen
The Insights tab SHALL show `InsightsViewController` with the title "Insights", fed by the app's repository, calendar and clock.

#### Scenario: Tab content
- **WHEN** the app launches
- **THEN** the Insights tab's root is an `InsightsViewController` titled "Insights"

### Requirement: Empty state
When there are no entries, the screen SHALL show `insights.empty` with the neutral mascot and the text "Add a few entries to see your patterns", and hide the chart and cards.

#### Scenario: No entries
- **WHEN** the repository is empty
- **THEN** `insights.empty` is visible and `insights.chart` is hidden

#### Scenario: First entry arrives
- **WHEN** an entry is added while the screen is visible
- **THEN** the empty state is hidden and the chart is shown

### Requirement: Period selection
The `insights.period` control SHALL offer "7 days" and "30 days", start on 7 days, and select the period on the ViewModel.

#### Scenario: Switching to 30 days
- **WHEN** "30 days" is selected
- **THEN** the chart shows 30 bars and its VoiceOver label mentions 30 days

### Requirement: Chart
`insights.chart` SHALL draw one bar per day, oldest on the left, with height proportional to the day's average and the color of the nearest mood, a dashed outline for days without entries, and a VoiceOver label summarizing the period.

#### Scenario: Bars match days
- **WHEN** the summary has 7 days, two of them without entries
- **THEN** the chart has 7 bars, 2 of them dashed and unfilled

#### Scenario: Bar color
- **WHEN** a day's average is 4.6
- **THEN** that bar uses the great mood's color

#### Scenario: VoiceOver summary
- **WHEN** the non-empty days average 4.2 over 7 days
- **THEN** the chart's accessibility label is "Average mood over 7 days: Good"

#### Scenario: No entries in the period
- **WHEN** every day in the period is empty but older entries exist
- **THEN** the chart's accessibility label is "No entries in the last 7 days"

### Requirement: Summary cards
The screen SHALL show `insights.streak` ("Streak", "N days", or "1 day"), `insights.topMood` (the most frequent mood's title with a small mascot, or "—" when the period has no entries), and a "What affects you" card with up to 3 tags and signed deltas with one decimal ("Sport +1.2", "Sleep −0.8"), or a hint when no tag qualifies.

#### Scenario: Streak wording
- **WHEN** the streak is 1
- **THEN** `insights.streak` reads "Streak: 1 day" to VoiceOver

#### Scenario: Tags listed
- **WHEN** the summary has impacts for sport (+1.26) and sleep (−0.8)
- **THEN** the card lists "Sport +1.3" then "Sleep −0.8"

#### Scenario: No tags
- **WHEN** no tag has enough entries
- **THEN** the card shows "Tag a few entries to see what affects your mood"

### Requirement: Memory
The view controller SHALL be deallocated after it is released, together with its ViewModel.

#### Scenario: Deallocation
- **WHEN** the view controller is loaded, shows data and is released
- **THEN** both it and its ViewModel are deallocated
