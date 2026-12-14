# Proposal

## Why

Today needs a mascot that reflects the current mood choice and responds after a journal entry is saved. The reaction rules belong in testable logic and the cloud artwork belongs in native UIKit layers.

## What Changes

- Add `MascotEngine` and `MascotState` with deterministic seams for time, calendar and phrase selection.
- Add a reusable `MascotView` with the six appearances, blink poses and light and dark palettes from [Mascot sheet v2](https://www.figma.com/design/VQYE8HZr8aWVwfVBOCUoin/Mood-Journal---Cloud-mascot?node-id=4-2).
- Make a draft selection update the face and color immediately. Apply a new phrase and animated reaction when the host confirms a save.
- Pause decorative motion while the view is hidden, the scene is inactive or Reduce Motion is on.

Owner is Student B. This change covers B1 and B2. Today, repository integration and selection haptics are handled by the host in B4.

## Capabilities

### New Capabilities

- `today-mascot` provides mood reactions and a native, accessible cloud mascot.

### Modified Capabilities

None.

## Impact

Adds the mascot logic, native artwork, view and tests. The approved Figma palette applies to this view. The picker and other consumers keep using the shared `Mood.color`.
