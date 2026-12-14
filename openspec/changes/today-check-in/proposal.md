# Today Check-in

## Why

The first tab needs a working form so users can log how they feel and see the cloud respond.

## What Changes

- Replace Today's placeholder with a scrollable UIKit form for mood, tags and a note.
- Use the shared picker, mascot and mood repository. Preview the selected mood before saving and play the reaction after saving.
- Support keyboard-safe scrolling, large Dynamic Type and the B4 accessibility identifiers.
- Test draft state, repository writes, local midnight and controller bindings.

This change covers B4. The B5 scenario that verifies the entry in History depends on C1.

## Capabilities

### New Capabilities

- `today-check-in` records a mood from the Today tab.
