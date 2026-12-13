# Design

## Context

Greenfield project. PLAN.md fixes the architecture (MVVM, Combine, programmatic UIKit), the contracts and the folder layout. The other three students code against these contracts, so they must exist first and stay stable. See proposal.md.

## Goals / Non-Goals

**Goals:**
- Contracts exactly as in PLAN.md so teammates can start immediately.
- A project file that does not cause merge conflicts and that CI can build without extra tools.
- Each tab replaceable independently.

**Non-Goals:**
- Persistence, real screens, mascot, notifications.

## Decisions

- **XcodeGen with the generated project committed.** `project.yml` is the readable source; `MoodJournal.xcodeproj` is committed so teammates and CI do not need XcodeGen. Alternative: hand-maintained pbxproj, rejected because four people editing it conflicts constantly.
- **Swift 5 language mode.** Avoids Swift 6 strict-concurrency errors in Combine and UIKit code the team writes in parallel.
- **One `make…()` method per tab in `TabBarController`.** B, C, D and A each replace one method, so their pull requests touch different lines.
- **Composition root as a struct with a static `make`.** The launch-argument logic is testable with an injected argument list, clock and calendar.
- **In-memory repository on `CurrentValueSubject`.** Gives the "current value on subscribe" behavior for free and publishes synchronously. Main-thread delivery is the caller's responsibility here and the file-backed repository's (A3) responsibility there.
- **Mood color in the UI layer.** Keeps `Models/` free of UIKit as the contract requires.
- **Design tokens in `Theme`.** A 4-pt grid and one font helper so four people's screens line up.
- **CI mirrors the earlier course repository** (macOS 15 runner, iPhone 17, `-parallel-testing-enabled NO`), selects the newest installed Xcode 26 instead of a pinned path, and adds a coverage gate.
- **Threading:** nothing in this change runs on background queues; the repository publishes on the calling thread.

## Risks / Trade-offs

- [A normal launch loses data on exit because only the in-memory repository exists] → expected until A3; recorded in the specs.
- [CI relies on an iPhone 17 simulator being present on the runner] → same destination the previous repository used successfully; the workflow picks the newest Xcode 26.
- [The coverage gate could block early pull requests] → current coverage is far above 50%; the threshold is one environment variable.
- [Adding `deleteAll()` later changes the contract] → planned as its own change (A5).
