# Proposal

## Why

The tab bar currently uses stock SF Symbols, so the app's most visible chrome looks like every other app and does not match the Figma mockup that the team will build against. Custom thin line icons give the tab bar the same character as the mascot and the app icon.

## What Changes

- Four vector icons, one per tab, drawn in the style of the Figma Today mockup: a calendar for Today, a clock for History, bars for Insights and sliders for Settings. They are SVG files in the asset catalog, rendered as templates, so iOS tints them with the accent color when a tab is selected and gray when it is not, in light and dark mode.
- `TabBarController` takes each tab's icon from the asset catalog instead of from an SF Symbol. The `wrap(_:symbol:id:)` signature stays exactly as it is, so the other students' tab code does not need to change.
- A test checks that every tab shows a template-rendered custom icon and that all four assets exist.

Owner: Student A. Not a numbered PLAN.md task; it finishes the app shell from A1 and follows the Figma design.

Out of scope: filled icons for the selected state, the large symbol on the placeholder screens, the mascot, any other screen's icons, and changing the `wrap` contract.

## Capabilities

### New Capabilities

### Modified Capabilities
- `app-shell`: each tab's icon is a custom template-rendered asset instead of an SF Symbol.

## Impact

- New: `MoodJournal/Resources/Assets.xcassets/TabToday.imageset`, `TabHistory.imageset`, `TabInsights.imageset`, `TabSettings.imageset`.
- Changed: `MoodJournal/App/TabBarController.swift`, `MoodJournalTests/TabBarControllerTests.swift`.
- Teammates' feature code is untouched, because they only replace the body of their own `make…()` method and still call `wrap(_:symbol:id:)`.
