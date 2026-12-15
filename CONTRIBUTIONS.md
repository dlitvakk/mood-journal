# Contributions

This report describes who did what in the Mood Journal team project. Each student fills in their own section with what they did and links to their pull requests. The task names and hour estimates come from [PLAN.md](PLAN.md).

Repository: https://github.com/dlitvakk/mood-journal

| Student | Area | Section |
|---|---|---|
| A - Dana Litvak | Foundation, data, Settings and reminders | [Student A](#student-a-foundation-data-settings) |
| B - Arsenii Klimenko | Today screen and the mascot | [Student B](#student-b-today-screen-and-the-mascot) |
| C - Kateryna Fedortsova | History and editing | [Student C](#student-c-history-and-editing) |
| D - Daria Korotych | Insights and the presentation | [Student D](#student-d-insights-and-the-presentation) |

## Student A: foundation, data, Settings

Name: Dana Litvak (GitHub: dlitvakk)

Student A owns the project foundation that the other three students build on: the models, the repository contract, the app shell, the test utilities and CI, and the Settings screen. Every change was planned with OpenSpec first (proposal, specs, design, tasks) and built test first, one reviewed commit at a time, on a feature branch with its own pull request.

### Planned tasks

| Task | What | Status | Pull request |
|---|---|---|---|
| A1 | Project skeleton: XcodeGen project, no storyboard, four-tab shell with placeholders, shared contracts, theme | Done | [#1](https://github.com/dlitvakk/mood-journal/pull/1) |
| A2 | `InMemoryMoodRepository` and `SampleData` (14 days of entries) | Done | [#1](https://github.com/dlitvakk/mood-journal/pull/1) |
| A3 | `FileMoodRepository`: JSON file, background writes, corrupt-file recovery, `AppDependencies` launch arguments | Done | [#3](https://github.com/dlitvakk/mood-journal/pull/3) |
| A4 | `trackForMemoryLeaks` and the GitHub Actions workflow with a coverage gate | Done | [#1](https://github.com/dlitvakk/mood-journal/pull/1) |
| A5 | Settings screen and daily reminders. The `deleteAll()` contract change went in its own pull request, as the plan requires | Contract change merged, screen in review | [#8](https://github.com/dlitvakk/mood-journal/pull/8) (contract), Settings pull request: link to add when it is opened |
| A6 | This report | In progress | this pull request |

### Work beyond the plan

| What | Pull request |
|---|---|
| Custom tab bar icons (four vector assets, tinted by selection) | [#5](https://github.com/dlitvakk/mood-journal/pull/5) |
| Lilac accent and an on-accent color, with contrast checks (WCAG AA) | [#6](https://github.com/dlitvakk/mood-journal/pull/6) |
| Figma palette applied to the shared theme (lilac background, navy in dark mode, text and destructive colors), included in the Settings pull request | Settings pull request |
| App icon | [#1](https://github.com/dlitvakk/mood-journal/pull/1) |
| Archiving the finished OpenSpec changes into the main specs | [#2](https://github.com/dlitvakk/mood-journal/pull/2), [#4](https://github.com/dlitvakk/mood-journal/pull/4), [#7](https://github.com/dlitvakk/mood-journal/pull/7), [#9](https://github.com/dlitvakk/mood-journal/pull/9) |
| Design in Figma: cloud mascot sheet (light, dark and blink variants per mood), three Today screen mockups and the app icon, made as the visual reference for the team | Figma file (the team link is added when it is shared) |

### What exists because of Student A

- **Models and contracts:** `Mood`, `MoodTag`, `MoodEntry` and the `MoodRepository` protocol, including `deleteAll()`.
- **Data layer:** an in-memory repository for tests and for the other students' screens, and a file-backed repository that publishes changes at once and writes the whole file atomically on a private serial queue. A broken file is moved to `entries.corrupt.json` and logged instead of being lost.
- **App shell:** `AppDependencies` (launch arguments `-uiTesting` and `-seedSampleData`), `TabBarController` with the four tabs and their accessibility identifiers, shared `Theme` tokens and a placeholder screen for unfinished tabs.
- **Quality tooling:** `trackForMemoryLeaks`, a UI test target, and a CI workflow that runs the tests on a simulator and fails the build below 50% coverage.
- **Settings:** a daily reminder switch and time picker, local notifications behind a `NotificationScheduling` protocol with permission handling, and a confirmed "Delete all entries" action.

### Quality record

- Every behavior change started with a failing test; mutation checks (deliberately breaking the code) confirmed that the lifetime, threading and contrast tests really fail when they should.
- App coverage stayed above 96% on `main`; the CI gate is 50%.
- Specs and design decisions for each change are in `openspec/` (active changes in `openspec/changes/`, finished ones in `openspec/changes/archive/` and `openspec/specs/`).

## Student B: Today screen and the mascot

Name: Arsenii Klimenko (GitHub: ArseniiKlimenko)

| Task | What | Status | Pull request |
|---|---|---|---|
| B1 | `MascotView` | Implemented and tested locally | [#15](https://github.com/dlitvakk/mood-journal/pull/15) |
| B2 | `MascotEngine` | Implemented and tested locally | [#15](https://github.com/dlitvakk/mood-journal/pull/15) |
| B3 | `MoodPickerView`, shared component | Implemented and tested locally | [#15](https://github.com/dlitvakk/mood-journal/pull/15) |
| B4 | Today screen | Implemented and tested locally | [#15](https://github.com/dlitvakk/mood-journal/pull/15) |
| B5 | UI test: the main scenario | Today flow passed. History check awaits C1. | [#15](https://github.com/dlitvakk/mood-journal/pull/15) |

What I did, in my own words: I built the Today screen so users can pick a mood, add tags and a note, and save a check-in. I made the mood picker reusable so the team can use it when editing an entry in History. I recreated the cloud mascot from Figma so it changes as soon as a mood is selected and shows a new message after saving. Also I added unit tests for the mood picker, mascot reactions, and saving an entry and tested the full Today flow in the simulator.

## Student C: History and editing

Name:Kateryna Fedortsova (GitHub: k-fedortsova)

| Task | What | Status | Pull request |
|---|---|---|---|
| C1 | History screen | done | [#20](https://github.com/dlitvakk/mood-journal/pull/20) |
| C2 | Search and filter | done | [#20](https://github.com/dlitvakk/mood-journal/pull/20) |
| C3 | Entry details and editing | done | [#20](https://github.com/dlitvakk/mood-journal/pull/20) |
| C4 | UI test | done | [#20](https://github.com/dlitvakk/mood-journal/pull/20) |

What I did, in my own words: I implemented the History feature using a diffable table view and a HistoryViewModel. Entries are grouped by calendar day, and users can search notes, filter by mood, open an entry to edit it, and delete entries with an Undo option. The detail screen tracks unsaved changes and asks before discarding them. I added unit tests for grouping, combined search and filtering, debounce behavior, editing, deletion, and memory management, plus a UI test for the main History workflow.

## Student D: Insights and the presentation

Name: Daria Korotych (GitHub: Daria-Korotych)

| Task | What | Status | Pull request |
|---|---|---|---|
| D1 | `InsightsCalculator`, pure logic: daily averages, streak, most frequent mood, tag impact | Done | [#12](https://github.com/dlitvakk/mood-journal/pull/12) |
| D2 | `InsightsViewModel` with background computation | Done | [#14](https://github.com/dlitvakk/mood-journal/pull/14) |
| D2 | Insights screen: `InsightsViewController`, `MoodChartView`, summary cards, empty state, tab wiring | Done | [#17](https://github.com/dlitvakk/mood-journal/pull/17) |
| D3 | UI test: chart and streak with sample data, switch to 30 days | Done | [#17](https://github.com/dlitvakk/mood-journal/pull/17) |
| D4 | Presentation | In progress | |

### Work beyond the plan

| What | Pull request |
|---|---|
| Fix in the shared `Theme.swift`: `UIFont.rounded` scaled text twice at accessibility sizes (about three times too large, Settings too); now tested across text sizes | [#17](https://github.com/dlitvakk/mood-journal/pull/17) |
| Daylight-saving fix: in time zones where clocks skip midnight (America/Santiago) the streak reset and earlier chart days went empty | [#12](https://github.com/dlitvakk/mood-journal/pull/12) |
| Archiving the finished OpenSpec changes into the main specs | [#13](https://github.com/dlitvakk/mood-journal/pull/13), [#16](https://github.com/dlitvakk/mood-journal/pull/16), [#18](https://github.com/dlitvakk/mood-journal/pull/18) |

### Quality record

- Every change was planned in OpenSpec (proposal, specs, design, tasks) and built test first; each new test was seen to fail before the code was written.
- 60 tests: `InsightsCalculatorTests` (27), `InsightsViewModelTests` (9), `InsightsViewControllerTests` (11), `MoodChartViewTests` (10), `InsightsUITests` (1), plus one case each in `ThemeTests` and `TabBarControllerTests`. `InsightsCalculator.swift` is at 100% line coverage; app coverage was 97.6% when #17 merged.
- Statistics are computed on a private serial queue and delivered on main; a test suspends that queue to prove nothing is computed on the main thread. The controller, its ViewModel and the chart have `trackForMemoryLeaks` tests.
- Checked by eye in light and dark mode and at the largest Dynamic Type size.

What I did, in my own words: I built the Insights tab, which turns the mood entries into a 7 or 30 day chart, the current streak, the most frequent mood and the tags that go with better or worse days. I kept the statistics in a small pure calculator so they are easy to test, and moved the computation off the main thread so the screen stays smooth. Reviews and screenshots helped me find and fix bugs with daylight saving, out-of-order results and very large text.
