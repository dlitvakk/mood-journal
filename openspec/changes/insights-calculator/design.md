# Design

## Context

`MoodEntry` holds a date, a `Mood` (raw values 1 to 5) and a set of `MoodTag`s. PLAN.md D1 fixes the public signatures. The calculator is used by `InsightsViewModel` (D2) off the main thread, so it must be a value type with no shared mutable state. See proposal.md.

## Goals / Non-Goals

**Goals:**
- Match the PLAN.md D1 signatures exactly, so D2 can code against them.
- Deterministic results for the same input, including ties.
- Day boundaries follow the injected calendar and its time zone, never the device's.

**Non-Goals:**
- Caching, incremental updates, threading, formatting numbers for display.

## Decisions

- **A day is `calendar.startOfDay(for:)`.** Every function groups entries by it, so a 23:30 entry and a 00:30 entry land on different days in the calendar's time zone, and month boundaries come for free. `DayAverage.day` is that start of day. Stepping back a day re-takes `startOfDay`, because where daylight saving skips midnight (America/Santiago, America/Havana) a day starts at 01:00 and plain day arithmetic would land on a key that no entry has.
- **`dailyAverages` builds the day list from `today`, not from the entries.** It returns exactly `days` items, oldest first, ending with the day that contains `today`; days without entries get `nil`. Entries outside the window are ignored. `days <= 0` returns an empty array.
- **`streak` counts from today, or from yesterday when today has no entry.** It walks back one day at a time while the day has an entry. Entries after today are ignored. No entries today or yesterday means 0. Counting from yesterday keeps the streak visible in the morning before the first check-in.
- **`mostFrequentMood` breaks ties towards the better mood** (higher raw value), as PLAN.md says. Empty input returns `nil`.
- **`tagImpacts` uses per-entry means.** Overall mean is the mean mood of all entries; a tag's mean is the mean mood of the entries that carry it; `delta` is the difference. Tags on fewer than 3 entries are skipped. Results are sorted by `abs(delta)` descending, and equal magnitudes keep the `MoodTag.allCases` order so the output is stable. Empty input returns an empty array. Per-entry rather than per-day means keep the meaning of "mood when this tag was logged" direct; the daily average is only for the chart, as PLAN.md section 3 describes.
- **Threading.** None inside. The type is a `struct` holding only a `Calendar`, so D2 can call it from a background queue safely.

## Risks / Trade-offs

- [Per-entry means let a day with many entries weigh more in `tagImpacts`] → accepted; tags are attached to entries, not days.
- [A tag that is on every entry has delta 0] → correct by definition; the screen shows only the top 3 anyway.
