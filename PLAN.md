# Plan

Work division for four students. Every student owns a vertical slice, from UI to tests, so each person's contribution is visible in their pull requests.

The app interface is in English, and so is every string quoted in the tasks below.

## 1. What we build and how it is graded

An iOS app where the user records their mood several times a day. A mascot reacts to every record, then history and insights show patterns over time.

| Criterion (40 points) | How we cover it |
|---|---|
| UI (8) | 4 screens in UIKit, no SwiftUI. Dark Mode, Dynamic Type, VoiceOver labels, system colors and SF Symbols as the Human Interface Guidelines require |
| Memory and concurrency (8) | Combine in ViewModels; file I/O and statistics on background queues (GCD); `[weak self]` in every `sink` and stored closure; tests that check view controllers and view models are deallocated |
| Architecture (8) | MVVM. ViewModels do not import UIKit; dependencies are passed through protocols |
| Tests (8) | Unit tests for models, services and ViewModels; UI tests for the key scenarios; coverage of at least 50% (goal 70%) from Xcode coverage |
| Presentation (8) | Demo, technical decisions, how we worked as a team; everyone presents their own part |

Each grade is proportional to contribution, which is why the split is vertical.

## 2. Rules for everyone

1. UIKit with programmatic Auto Layout only. No `Main.storyboard`, because storyboards cause merge conflicts in a team of four.
2. MVVM with Combine. A ViewModel is a `final class` with `@Published` properties and no `import UIKit`. A view controller subscribes to its ViewModel and passes user actions to it. No business logic in view controllers.
3. Dependencies arrive through `init`. No singletons. All dependencies are created in `AppDependencies` (Student A) and passed down.
4. Memory. Write `[weak self]` in every `sink`, `DispatchQueue.async` and stored closure. Keep subscriptions in `Set<AnyCancellable>`. Declare delegates as `weak var`. Every view controller and ViewModel has a deallocation test using `trackForMemoryLeaks` (task A4).
5. Threads. The UI is updated only on main (`.receive(on: DispatchQueue.main)`). File I/O and heavy computation run in the background.
6. Git. `main` is protected and every change goes through a pull request with 1 approval from another member. Branches are named `feat/<short-name>`. Commits use Conventional Commits, for example `feat(history): add swipe to delete`. Everyone commits from their own account, because grading depends on it.
7. Accessibility identifiers are taken exactly from this plan, because UI tests rely on them.
8. Deployment target is iOS 17, built with the current Xcode.

## 3. Shared contracts

Student A merges these in the first pull request, within the first 2 days. Until it is merged, everyone codes against these signatures. A contract changes only through a separate pull request approved by everyone it affects.

```swift
enum Mood: Int, Codable, CaseIterable, Comparable {
    case awful = 1, bad, okay, good, great
    var title: String        // "Awful", "Bad", "Okay", "Good", "Great"
    var symbolName: String   // SF Symbol for lists and the chart
    var color: UIColor       // the only source of mood color, in a UI-layer extension
}

enum MoodTag: String, Codable, CaseIterable {
    case sleep, study, work, friends, family, sport, health, weather
    var title: String
    var symbolName: String
}

struct MoodEntry: Codable, Equatable, Identifiable {
    let id: UUID
    var date: Date
    var mood: Mood
    var tags: Set<MoodTag>
    var note: String          // empty if there is no note; at most 280 characters
}

protocol MoodRepository: AnyObject {
    var entriesPublisher: AnyPublisher<[MoodEntry], Never> { get }  // current list on subscribe, then every change; newest first; delivered on main
    func add(_ entry: MoodEntry)
    func update(_ entry: MoodEntry)   // unknown id is ignored
    func delete(id: UUID)             // unknown id is ignored
    func deleteAll()                  // one empty list is published; nothing if already empty
}
```

Several entries per day are allowed. Statistics use the daily average.

## 4. Screens

A `UITabBarController` with four tabs:

```
[ Today ]  [ History ]  [ Insights ]  [ Settings ]
    B           C            D             A
                └── push → Entry details / edit (C)
```

## 5. Tasks

A task is done when its pull request is merged, its tests are green, and the screen works in Dark Mode and at the largest Dynamic Type size.

### Student A: foundation, data, settings (about 14 hours)

A blocks the others the most, so A1 and A2 go first.

**A1. Project skeleton (2 h, days 1-2)**
- Xcode project `MoodJournal` (UIKit, Swift) with targets `MoodJournalTests` and `MoodJournalUITests`. No storyboard; the window is built in `SceneDelegate`.
- Folders: `App/`, `Models/`, `Data/`, `Services/`, `Features/Today/`, `Features/History/`, `Features/Insights/`, `Features/Settings/`, `Common/UI/`.
- Contracts from section 3 and a `TabBarController` with 4 tabs, each holding a placeholder screen.
- Code coverage enabled in the scheme.
- Done when the app launches with 4 tabs and Cmd+U passes.

**A2. `InMemoryMoodRepository` and `SampleData` (1 h, days 1-2)**
- `MoodRepository` on a `CurrentValueSubject`, without persistence. Used by tests, UI tests and by the other students while they build their screens.
- `SampleData.entries(today:calendar:)`: 14 days of entries with different moods and tags.

**A3. `FileMoodRepository` (4 h)**
- Stores `[MoodEntry]` as JSON in `Documents/entries.json`. The file URL is passed through `init` so tests use a temporary folder.
- Reads and writes run on a private serial queue `DispatchQueue(label: "mood.repository.io")`. Results are published on main.
- No file: an empty list. Broken JSON: rename the file to `entries.corrupt.json`, return an empty list, and log the event with `os.Logger`.
- `AppDependencies` builds `FileMoodRepository` for a normal launch. With the launch argument `-uiTesting` it builds `InMemoryMoodRepository`; with `-uiTesting -seedSampleData` it is filled from `SampleData`.
- Tests: add, update and delete; data survives creating a new instance on the same file; missing file; broken JSON; newest-first order.

**A4. Test utilities and CI (2 h)**
- `XCTestCase.trackForMemoryLeaks(_:)`: in `addTeardownBlock`, checks that a weak reference became `nil`. Everyone uses it.
- GitHub Actions: on every pull request run `xcodebuild test` on an iPhone simulator and print the coverage percentage in the log.

**A5. Settings screen and reminders (4 h)**
- `SettingsViewController` and `SettingsViewModel`; a `UITableView` in `.insetGrouped` style.
- A "Daily reminder" switch and a time picker (`UIDatePicker`, `.time`). Settings are stored in `UserDefaults` behind a `SettingsStore` protocol, so tests can replace it.
- Reminders are scheduled through a `NotificationScheduling` protocol backed by `UNUserNotificationCenter`. The first time the switch is turned on, ask for permission. If it is denied, the switch goes back to off and an alert offers to open Settings.
- A "Delete all entries" button with a destructive `UIAlertController` confirmation. It needs `deleteAll()` on the repository protocol, which is a contract change, so it goes in its own pull request.
- Accessibility ids: `settings.reminderSwitch`, `settings.timePicker`, `settings.deleteAll`.
- Tests: the ViewModel with fake `SettingsStore` and `NotificationScheduling` (turning on, permission denied, changing the time); deallocation check.

**A6. `CONTRIBUTIONS.md` and README (1 h, at the end)**
- The work-distribution report the course requires. Each student fills in their own section: what they did, with links to their pull requests. A assembles the document and makes sure everyone filled theirs in.

### Student B: Today screen and the mascot (about 16 hours)

The main feature and the face of the presentation.

**B1. `MascotView` (5 h)**
- An original blob or round creature drawn in code with `CAShapeLayer`: body, eyes, mouth. No image assets.
- `func apply(_ state: MascotState, animated: Bool)`:
  - body color is `state.mood?.color`, or neutral gray if there is no mood yet;
  - the mouth is a Bézier curve that bends from sad to a wide smile with the mood; the change is animated with `CABasicAnimation` on `path`;
  - animations: `idle` is a slow breathing loop (scale 1.0 to 1.03, forever); `bounce` is a jump for good and great; `shake` is a sway for awful and bad; `droop` is a slow sinking for okay.
- The mascot blinks every 3 to 6 seconds using a timer inside `MascotView`. The timer must be invalidated in `removeFromSuperview` or `deinit`, otherwise memory leaks.
- Respects `UIAccessibility.isReduceMotionEnabled`: with Reduce Motion on, the state changes without movement.
- Accessibility: `accessibilityLabel` is the mascot's phrase; id `today.mascot`.

**B2. `MascotEngine` (2 h)**
```swift
enum MascotAnimation: Equatable { case idle, bounce, shake, droop }
struct MascotState: Equatable { let mood: Mood?; let animation: MascotAnimation; let phrase: String }
struct MascotEngine {
    init(pickIndex: @escaping (Int) -> Int = { Int.random(in: 0..<$0) })
    func initialState(lastEntry: MoodEntry?) -> MascotState   // state when the screen opens
    func reaction(to mood: Mood) -> MascotState               // state after saving an entry
}
```
- Three phrases per mood. For awful and bad the phrases support rather than judge: "It happens. I'm here 🫂". The phrase is chosen through `pickIndex`, so tests are deterministic.
- `initialState`: if there is no entry today, the mascot greets the user ("hi, how are you?") with `idle`. If there is, it shows the mood of the latest entry.
- Tests: each mood gives the right animation; the phrase comes from that mood's set; `initialState` for an empty day, a today entry and a yesterday entry.

**B3. `MoodPickerView`, shared component (3 h)**
- 5 buttons in a `UIStackView`, each with an SF Symbol and the `Mood.title` label. The selected button is highlighted in the mood color. Selecting triggers `UISelectionFeedbackGenerator`.
- API: `var selectedMood: Mood?`, `var onChange: ((Mood) -> Void)?` (use `[weak self]` in the closure).
- Accessibility ids: `mood.awful`, `mood.bad`, `mood.okay`, `mood.good`, `mood.great`.
- C uses this component on the edit screen, so **merge it by the end of week 1**.

**B4. Today screen (4 h)**
- `TodayViewController` and `TodayViewModel(repository:engine:now:)`, where `now: () -> Date` can be replaced in tests.
- Layout from top to bottom: the mascot (about 40% of the height), the title "How are you feeling?", `MoodPickerView`, tags (a multi-select collection of chips using `UICollectionView` with compositional layout), the note field (`UITextView` with a placeholder and an `n/280` counter), and a "Save" button.
- "Save" is disabled until a mood is chosen. After saving, the entry goes to the repository, the mascot reacts through `reaction(to:)`, the form resets, and a `.success` haptic plays.
- The keyboard does not cover the note field: the screen is in a scroll view and insets by the keyboard height.
- Accessibility ids: `today.tag.<rawValue>`, `today.note`, `today.save`, `today.phrase`.
- ViewModel tests: the button is disabled without a mood; saving creates the right `MoodEntry` (date from `now`, tags, trimmed note); after saving the form is reset and the mascot state matches the mood; deallocation check for the ViewModel and the view controller.

**B5. UI test: the main scenario (2 h)**
- Launch with `-uiTesting`: choose `mood.great` and the tag `today.tag.sport`, type a note, tap save. Check that the phrase changed, go to History and see the new entry there.

### Student C: History and editing (about 14 hours)

**C1. History screen (5 h)**
- `HistoryViewController` and `HistoryViewModel(repository:calendar:)`.
- A `UITableView` with `UITableViewDiffableDataSource` and sections per day: "Today", "Yesterday", then "December 12". The ViewModel groups the entries and hands over ready sections.
- A cell shows a colored mood stripe, the SF Symbol, the time, tag icons and the first line of the note.
- Swipe to delete with undo: a banner "Entry deleted · Undo" that disappears after 4 seconds.
- Empty state with `UIContentUnavailableConfiguration`: the text "No entries yet" and an "Add your first" button that opens the Today tab.
- Accessibility ids: `history.table`, `history.cell.<id>`, `history.empty`.

**C2. Search and filter (3 h)**
- `UISearchController` searches note text. Under it, a filter by mood (`UISegmentedControl` or a `UIBarButtonItem` menu).
- The search text goes to the ViewModel through a `PassthroughSubject` with `.debounce(for: .milliseconds(300), scheduler:)` and `removeDuplicates()`. This is an important concurrency example to show in the presentation.
- ViewModel tests: grouping by day around midnight (fixed `calendar` and `timeZone`); case-insensitive search; filter and search together; debounce checked with an `expectation`.

**C3. Entry details and editing (4 h)**
- Tapping a cell pushes `EntryDetailViewController` with `EntryDetailViewModel(entry:repository:)`.
- The screen shows date and time, `MoodPickerView` from B (until it exists, a temporary `UISegmentedControl`), tags and the note. A navigation bar button saves the changes; a button with confirmation deletes the entry.
- With unsaved changes, swipe-back is blocked (`isModalInPresentation` or the navigation delegate) and an alert "Discard changes?" appears.
- Accessibility ids: `detail.save`, `detail.delete`, `detail.note`.
- ViewModel tests: `hasChanges`; saving calls `update` with the right data; deleting; deallocation check for the view controller and the ViewModel, because this screen opens and closes often.

**C4. UI test (2 h)**
- Launch with `-uiTesting -seedSampleData`: find an entry through search, open it, change the mood, save and check the cell. Then delete it with a swipe and check it disappeared.

### Student D: Insights and the presentation (about 14 hours)

**D1. `InsightsCalculator`, pure logic (4 h)**
```swift
struct DayAverage: Equatable { let day: Date; let average: Double? }   // nil: no entries that day
struct TagImpact: Equatable { let tag: MoodTag; let delta: Double }   // mean mood with the tag minus overall mean
struct InsightsCalculator {
    let calendar: Calendar
    func dailyAverages(_ entries: [MoodEntry], days: Int, endingAt today: Date) -> [DayAverage]  // exactly `days` items, oldest first
    func streak(_ entries: [MoodEntry], today: Date) -> Int     // consecutive days with at least 1 entry ending today; if none today, ending yesterday
    func mostFrequentMood(_ entries: [MoodEntry]) -> Mood?     // on a tie the better mood wins
    func tagImpacts(_ entries: [MoodEntry]) -> [TagImpact]     // only tags with 3 or more entries; sorted by |delta| descending
}
```
- The easiest place to raise coverage. Test every edge case: an empty list, one entry, missing days, crossing midnight and a month boundary, equal counts of different moods, a tag with 2 entries (must be skipped).

**D2. Insights screen (6 h)**
- `InsightsViewController` and `InsightsViewModel(repository:calculator:)`.
- Computation runs in the background: `repository.entriesPublisher.receive(on: DispatchQueue.global(qos: .userInitiated)).map { calculator… }.receive(on: DispatchQueue.main)`. This is the second concurrency example for the presentation.
- A "7 days / 30 days" switch (`UISegmentedControl`).
- `MoodChartView`: a custom `UIView` with bars drawn by `CAShapeLayer`, no third-party libraries. A bar's height is the day's average and its color is the nearest `Mood.color`; a day without entries is an empty dashed bar. When the data changes the bars grow with an animation. For VoiceOver the `accessibilityLabel` is a summary: "Average mood over 7 days: good".
- Cards under the chart: "🔥 Streak: N days", "Most often: Good", and "What affects you" with the top 3 tags and their delta, for example "Sport +1.2", "Sleep −0.8".
- Empty state: "Add a few entries to see patterns".
- Accessibility ids: `insights.chart`, `insights.period`, `insights.streak`, `insights.topMood`, `insights.empty`.
- ViewModel tests: switching the period recomputes the data; the empty state; the result arrives on main (`XCTAssertTrue(Thread.isMainThread)` inside `sink`); deallocation check.

**D3. UI test (1 h)**
- Launch with `-uiTesting -seedSampleData`: open Insights, check that the chart and the streak are there, switch to 30 days.

**D4. Presentation (3 h plus a rehearsal with everyone)**
- D prepares the slides and keeps the timing. Three days before the presentation each student gives 1 or 2 slides about their part.
- Structure: 1) problem and idea; 2) live demo (main scenario and mascot); 3) architecture (MVVM and repository diagram); 4) memory and concurrency (debounce, background I/O, leak tests); 5) tests and coverage (Xcode screenshot); 6) how we worked (pull requests, reviews, CI); 7) conclusions.
- B records a backup demo video in case the simulator fails.
- One shared rehearsal is required.

## 6. Order and dependencies

| When | What | Who waits for whom |
|---|---|---|
| Days 1-2 | A1, A2 merged | Everyone waits for A, so this is priority 1 |
| Week 1 | B1-B3, C1, D1, A3 | C waits for `MoodPickerView` (B3) until the end of the week and uses a stub until then |
| Week 2 | B4, C2-C3, D2, A4-A5 | none |
| Week 3 | UI tests (B5, C4, D3), HIG polish, coverage check of at least 50%, A6, D4, rehearsal | none |

Put the presentation date (the last practice) in the team calendar and stretch or compress the plan to fit it.

## 7. Before submitting (everyone, about 2 hours)

- Walk through every screen in Dark Mode, at the largest Dynamic Type size, and with VoiceOver.
- Run Instruments, Leaks: open and close an entry's details 10 times and confirm there are no leaks. Add the Instruments screenshot to the presentation.
- Check coverage in Xcode against the goal of at least 50%. If we fall short, write ViewModel tests first.
- `CONTRIBUTIONS.md` is filled in by everyone.

## 8. Out of scope

Accounts, syncing between devices, a backend, widgets, Apple Watch, third-party libraries. If time is left, the first extra is a widget with the mascot (WidgetKit).
