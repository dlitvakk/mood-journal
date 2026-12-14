# Mood Journal

An iOS app for logging how you feel several times a day. A mascot on the main screen reacts to every mood you record: its face, color and animation change, and it says something to match. History and insights then show how your mood moves over a week and what influences it.

Final project for Apple Platform Development.

## Features

- **Today.** Pick one of five moods, add tags (sleep, study, work, friends, family, sport, health, weather) and an optional note of up to 280 characters. The mascot responds right away.
- **History.** Entries grouped by day, with search by note text, a filter by mood, swipe to delete with undo, and an edit screen for each entry.
- **Insights.** A chart of the average mood per day for the last 7 or 30 days, your current streak, your most frequent mood, and which tags lift or lower your mood.
- **Settings.** A daily reminder with a time picker, and a way to delete all entries.

Several entries per day are allowed; statistics use the daily average.

## Tech

- UIKit with programmatic Auto Layout, no storyboards, no SwiftUI
- MVVM with Combine
- iOS 17 and later, Swift, no third-party libraries
- Dark Mode, Dynamic Type, VoiceOver labels, SF Symbols
- Unit tests and UI tests, measured with Xcode code coverage

## Architecture

```
ViewController  ──subscribes──▶  ViewModel  ──uses──▶  MoodRepository (protocol)
      │                              │                         ▲
      └── forwards user actions ─────┘                         │
                                                  InMemory / File implementations
```

- A ViewModel is a `final class` with `@Published` properties and no `import UIKit`. The view controller subscribes to it and forwards user actions; it contains no business logic.
- Every dependency is created in `AppDependencies` and passed through `init`. There are no singletons.
- Subscriptions are stored in `Set<AnyCancellable>` and closures capture `self` weakly.
- UI updates are delivered on the main thread; file I/O and statistics run in the background.

## Project layout

```
MoodJournal/
  App/            AppDelegate, SceneDelegate, AppDependencies, TabBarController
  Models/         Mood, MoodTag, MoodEntry
  Data/           MoodRepository, FileMoodRepository, InMemoryMoodRepository, SampleData
  Services/       settings storage, notifications
  Common/UI/      shared theme and views
  Features/       Today, History, Insights, Settings
MoodJournalTests/       unit tests
MoodJournalUITests/     UI tests
project.yml             XcodeGen spec for MoodJournal.xcodeproj
```

## Run

Requires Xcode 26 and an iPhone 17 simulator.

```sh
open MoodJournal.xcodeproj
```

Then run with Cmd+R and test with Cmd+U. From the terminal:

```sh
xcodebuild -project MoodJournal.xcodeproj -scheme MoodJournal \
  -destination 'platform=iOS Simulator,name=iPhone 17' -enableCodeCoverage YES test
```

Entries are stored as JSON in `entries.json` in the app's Documents folder. If that file cannot be decoded it is renamed to `entries.corrupt.json` next to it and the app starts with an empty list.

Launch arguments, used by UI tests and for demos:

| Argument | Effect |
|---|---|
| none (normal launch) | entries are saved in `Documents/entries.json` |
| `-uiTesting` | in-memory data, nothing is written to disk |
| `-uiTesting -seedSampleData` | in-memory data pre-filled with 14 days of sample entries |

`project.yml` is the [XcodeGen](https://github.com/yonaskolb/XcodeGen) spec. The generated `MoodJournal.xcodeproj` is committed, so XcodeGen is only needed after changing `project.yml`: `brew install xcodegen && xcodegen generate`.

## Continuous integration

GitHub Actions runs the unit and UI tests on a macOS runner for every pull request and every push to `main`, shows per-target coverage in the job summary, and fails when coverage drops below 50%.

## Team and plan

The work is split vertically between four students, each owning a feature from UI to tests. See [PLAN.md](PLAN.md) for the plan and [CONTRIBUTIONS.md](CONTRIBUTIONS.md) for who did what.
