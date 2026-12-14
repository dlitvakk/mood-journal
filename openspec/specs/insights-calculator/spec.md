# insights-calculator Specification

## Purpose
Turns a list of mood entries into the statistics the Insights screen shows: daily averages for the chart, the current streak, the most frequent mood and how each tag relates to mood.

## Requirements

### Requirement: Daily averages for a fixed window
`InsightsCalculator.dailyAverages(_:days:endingAt:)` SHALL return exactly `days` items, oldest first, the last one for the day containing `endingAt`, each holding the mean mood value (1 to 5) of that day's entries or `nil` when the day has none.

#### Scenario: Several entries on one day
- **WHEN** one day holds a bad (2) and a great (5) entry
- **THEN** that day's average is 3.5

#### Scenario: Missing days
- **WHEN** the window has days without entries
- **THEN** those days are present with a `nil` average

#### Scenario: Empty input
- **WHEN** there are no entries and `days` is 7
- **THEN** seven items are returned, all `nil`

#### Scenario: Crossing midnight
- **WHEN** one entry is at 23:30 and another at 00:30 the next day, in the calculator's time zone
- **THEN** they count towards two different days

#### Scenario: Crossing a month boundary
- **WHEN** the window runs from November into December
- **THEN** the days are consecutive calendar days with no gap or duplicate

#### Scenario: Day without midnight
- **WHEN** the calendar's time zone skips midnight for daylight saving (America/Santiago on 2026-09-06) and each of the last three days has an entry
- **THEN** all three days have an average

#### Scenario: Entries outside the window
- **WHEN** an entry is older than the window or later than the last day
- **THEN** it does not affect any average

#### Scenario: Non-positive window
- **WHEN** `days` is 0 or negative
- **THEN** an empty array is returned

### Requirement: Streak of consecutive days
`InsightsCalculator.streak(_:today:)` SHALL return the number of consecutive days with at least one entry, ending today, or ending yesterday when today has no entry.

#### Scenario: Streak through today
- **WHEN** today and the two previous days have entries and the day before them has none
- **THEN** the streak is 3

#### Scenario: Nothing logged yet today
- **WHEN** today has no entry and yesterday and the day before have entries
- **THEN** the streak is 2

#### Scenario: Broken streak
- **WHEN** neither today nor yesterday has an entry
- **THEN** the streak is 0

#### Scenario: Several entries on one day
- **WHEN** today has three entries and yesterday none
- **THEN** the streak is 1

#### Scenario: Empty input
- **WHEN** there are no entries
- **THEN** the streak is 0

#### Scenario: Entries after today
- **WHEN** the only entry is tomorrow
- **THEN** the streak is 0

#### Scenario: Day without midnight
- **WHEN** the calendar's time zone skips midnight for daylight saving and the last three days each have an entry
- **THEN** the streak is 3

### Requirement: Most frequent mood
`InsightsCalculator.mostFrequentMood(_:)` SHALL return the mood that occurs most often, the better mood on a tie, and `nil` for no entries.

#### Scenario: Clear winner
- **WHEN** good occurs three times and bad twice
- **THEN** the result is good

#### Scenario: Tie
- **WHEN** bad and great occur twice each
- **THEN** the result is great

#### Scenario: Empty input
- **WHEN** there are no entries
- **THEN** the result is `nil`

### Requirement: Tag impact on mood
`InsightsCalculator.tagImpacts(_:)` SHALL return, for every tag on at least 3 entries, the mean mood of entries with that tag minus the mean mood of all entries, sorted by the absolute delta from largest to smallest, with equal magnitudes in `MoodTag.allCases` order.

#### Scenario: Positive and negative tags
- **WHEN** sport is on three great entries, sleep on three bad entries, and the overall mean is 3.5
- **THEN** sport has delta 1.5, sleep has delta −1.5, and both are returned

#### Scenario: Tag on too few entries
- **WHEN** a tag is on only 2 entries
- **THEN** it is not returned

#### Scenario: Sorting by magnitude
- **WHEN** one tag has delta −1.0 and another +0.5
- **THEN** the −1.0 tag comes first

#### Scenario: Empty input
- **WHEN** there are no entries
- **THEN** the result is empty
