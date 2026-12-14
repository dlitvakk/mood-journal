# Design

## Context

`MoodRepository.entriesPublisher` emits the current list on subscription and every change, on main. `InsightsCalculator` (D1) is a pure struct. `SettingsViewModel` sets the house style: a `State` value, a private `CurrentValueSubject`, a public `statePublisher`. See proposal.md.

## Goals / Non-Goals

**Goals:**
- Never compute statistics on the main thread; always deliver state on main.
- Recompute on every entries change and every period change.
- No retain cycle between the ViewModel and its subscription.

**Non-Goals:**
- Debouncing, caching, cancellation of stale work, string formatting.

## Decisions

- **State.** `enum State { case loading, empty, loaded(Summary) }`. `loading` is the initial value until the first computation arrives, so the screen never flashes the empty state. `empty` means the repository has no entries at all; a period without entries but older entries present is still `loaded`, with `nil` days and a streak of 0, because the chart should show an empty week rather than the onboarding message.
- **Summary.** `period`, `days: [DayAverage]`, `streak`, `mostFrequentMood: Mood?`, `topTags: [TagImpact]` (at most 3, the order `tagImpacts` already gives). Streak and most frequent mood use all entries; `mostFrequentMood` and `topTags` look at the entries inside the selected period, so switching to 30 days changes them as a user would expect. The streak is independent of the period.
- **Period.** `enum Period: Int { case week = 7, month = 30 }`, raw value = number of days; default `week`.
- **Pipeline and threading.** `repository.entriesPublisher.combineLatest(periodSubject)` → `.receive(on: queue)` → `.map` computing the state → `.receive(on: DispatchQueue.main)` → `sink { [weak self] in self?.stateSubject.send($0) }`. The `map` closure captures only the calculator and the `now` closure (both values), never `self`. Production `queue` is `DispatchQueue.global(qos: .userInitiated)`; tests pass a private serial queue and can suspend it to prove nothing is computed on main.
- **Ownership.** The ViewModel owns one `AnyCancellable`. Releasing the ViewModel cancels the pipeline; a computation already queued finishes and its result is dropped by `[weak self]`.
- **Clock.** `now: () -> Date` with default `Date.init`, like `AppDependencies`.

## Risks / Trade-offs

- [A burst of changes computes several times] → entries change at human speed; each computation is microseconds.
- [Out-of-order results on a concurrent global queue] → `receive(on:)` on a serial chain per subscriber keeps order; the tests use a serial queue.
