# Proposal

## Why

The app tints everything teal (`Theme.accent`), but the Figma mockups, the app icon and the Today screen design are lilac. Teammates building screens from the Figma file would get a different look from what the design shows. The mockup's exact lilac (`#7A6CF0`) also reaches only 4.0:1 against white, below the 4.5:1 that WCAG AA asks for text, and white text on the dark-mode lilac (`#9A8DFF`) reaches only 2.8:1.

## What Changes

- `Theme.accent` becomes lilac: `#6A5AE0` in light mode, a slightly deeper shade than the mockup so it passes AA for text (5.1:1 on white, 4.5:1 on the grouped background), and `#9A8DFF` in dark mode (7.6:1 on black, 6.2:1 on the card color).
- A new token `Theme.onAccent` for text and icons drawn on an accent-filled surface: white in light mode, a near-black ink in dark mode, so labels on filled buttons stay readable (4.5:1 or more) in both appearances.
- Tests check the exact colors and the contrast ratios, so a later palette tweak cannot silently drop below AA.

Owner: Student A. Not a numbered PLAN.md task; it aligns the app shell's design tokens with the Figma design.

Out of scope: the five mood colors in `Mood.color` (they affect Student B's picker and Student D's chart and need the team's agreement first), the mascot, any screen layout.

## Capabilities

### New Capabilities

### Modified Capabilities
- `app-shell`: the shared accent color is lilac and comes with a readable on-accent color.

## Impact

- Changed: `MoodJournal/Common/UI/Theme.swift`, `MoodJournalTests/` (a new theme test).
- Automatically follows: the window tint (tab bar selection, controls) and the placeholder screen icon, because both read `Theme.accent`.
- No API change: existing code that uses `Theme.accent` compiles and works unchanged. The Figma file keeps `#7A6CF0`, which is intentionally one step lighter than the shipped light-mode accent.
