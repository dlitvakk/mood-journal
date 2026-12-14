# Proposal

## Why

PLAN.md B3 gives Today and entry editing a shared control for choosing a mood. Both screens need the same labels, selection behavior and accessibility identifiers.

## What Changes

- Add `MoodPickerView` with five ordered choices, shared mood symbols and colors, and selection feedback.
- Support user selection through `onChange` and programmatic selection or clearing through `selectedMood`.
- Provide a visible checkmark, VoiceOver selection state, and layouts that accommodate large text.

Owner is Student B. This change covers B3. Today, the mascot and History integration are separate changes.

## Capabilities

### New Capabilities

- `mood-picker` provides the shared UIKit control for single mood selection.

### Modified Capabilities

None.

## Impact

Adds a shared UIKit view and component tests. Today and entry editing can embed the view using the existing `Mood` model.
