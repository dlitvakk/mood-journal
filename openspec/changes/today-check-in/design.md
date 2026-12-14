# Design

## Decisions

- A Combine view model holds the draft separately from the latest saved mascot state. The view previews the draft mood while keeping the saved phrase. An accepted save creates a single entry using the injected clock and returns the reaction for one animation and one haptic.
- The view model subscribes to the shared repository on the main actor. It refreshes the latest entry for today's local date without changing the draft. It keeps the displayed mood stable when two writes have the same timestamp.
- A scroll view uses `UIKeyboardLayoutGuide` as its bottom anchor. The note editor supports composed text input, caps the committed note at the model limit and counts Swift characters rather than UTF-16 code units.
- Tag chips use a compositional collection layout whose column count responds to width and Dynamic Type. Tags and buttons expose selection through accessibility traits and a visible checkmark.
- Today retains a compact navigation title and the shared theme. The first tab still uses the existing navigation controller and icons.

## Verification

Verify persistence through a repository spy or the in-memory implementation. The cross-tab History assertion belongs to B5.
