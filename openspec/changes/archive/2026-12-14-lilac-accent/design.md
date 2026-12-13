# Design

## Context

`Theme.accent` is a single dynamic color, read by the window tint (tab bar selection, controls) and the placeholder icon. No filled buttons exist yet; the Today screen's Save button is Student B's task. The Figma mockups use `#7A6CF0` (light) and `#9A8DFF` (dark). See proposal.md.

## Goals / Non-Goals

**Goals:**
- Match the Figma lilac as closely as accessibility allows.
- Make readable text on accent-filled surfaces the default for whoever builds a button.

**Non-Goals:**
- Recoloring moods, the mascot or any screen; a full theme system.

## Decisions

- **Light accent `#6A5AE0`, not the mockup's `#7A6CF0`.** Measured WCAG ratios: `#7A6CF0` gives 4.01:1 on white and 3.60:1 on `#F2F2F7`; `#6A5AE0` gives 5.06:1 and 4.53:1. The deeper shade is visibly the same family and passes AA for text and for white button labels. Alternative: keep the exact mockup color, rejected because accent text on the grouped background and white button labels would fall below AA.
- **Dark accent `#9A8DFF` as in the mockup.** 7.63:1 on black and 6.18:1 on `#1C1C1E`, so no change needed.
- **`Theme.onAccent` as a dynamic color.** White in light mode (5.06:1 on the accent) and a near-black ink in dark mode (6.18:1 on `#9A8DFF`). White on the dark accent would be only 2.75:1. Alternative: leave label colors to each screen, rejected because the Save button in the dark mockup would hit the problem immediately.
- **Contrast is tested, not assumed.** A small WCAG contrast helper in the test target resolves each color for light and dark trait collections and asserts the ratios, so a palette tweak that drops below 4.5:1 fails a test. The helper stays in tests because no production code needs it.
- **Threading and ownership.** Static colors, no state, no asynchronous work.

## Risks / Trade-offs

- [The app lilac differs slightly from the Figma file] → documented here; update the Figma accent to `#6A5AE0` when convenient.
- [Mood colors still use the earlier saturated palette and will not match the lilac and the pastel mascot] → deliberately a separate change that needs the team's agreement.
- [`window.tintColor` also tints system controls such as alert buttons and text cursors] → lilac passes AA on the standard backgrounds, so they stay readable.
