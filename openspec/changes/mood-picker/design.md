# Design

## Context

Today needs to start with an empty selection and reset after saving. Entry editing needs to preload a mood. Both screens need to receive user changes without receiving callbacks when they apply their own state.

## Goals / Non-Goals

- Provide one reusable UIKit view with stable identifiers for tests.
- Use the existing mood titles, symbols, light and dark colors, and theme tokens.
- Keep mood persistence and screen-specific behavior in the host.

## Decisions

- Use a `UIStackView` of native configured buttons. Lay the choices out in one row at standard text sizes, and use a vertical stack at accessibility sizes or when the row cannot hold five 44-point targets.
- Apply a visible checkmark and outline along with the selected VoiceOver trait. Use the system-scaled caption font and size each button to at least 44 points high.
- Update `selectedMood` before calling `onChange` on a new user selection. The same tap is idempotent. Programmatic assignments update appearance and accessibility with no callback or haptic.
- Keep layout, button actions and haptic feedback on UIKit's main actor. The control owns its buttons and uses a weak capture in each button action.

## Risks / Trade-offs

- A vertical stack uses more space at large text sizes. Both host screens can embed it in their scrollable content.
- Simulator tests can exercise the action and layout. Tactile feedback can be felt only on supported hardware.
