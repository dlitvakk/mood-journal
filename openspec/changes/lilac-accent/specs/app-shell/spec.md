# Spec Delta

## MODIFIED Requirements

### Requirement: Shared design tokens
The app SHALL provide shared spacing on a 4-point grid, corner radii, a lilac accent color, an on-accent color for content drawn on accent-filled surfaces, background colors and a rounded Dynamic Type font helper for all screens to use. In both light and dark appearance the accent SHALL have a contrast ratio of at least 4.5:1 against the standard and the card backgrounds, and the on-accent color SHALL have at least 4.5:1 against the accent.

#### Scenario: Font scaling
- **WHEN** a screen needs text
- **THEN** it can obtain a rounded font that scales with the user's text size

#### Scenario: Accent is lilac
- **WHEN** the accent color is resolved in light and in dark appearance
- **THEN** it is `#6A5AE0` in light and `#9A8DFF` in dark

#### Scenario: Accent is readable on backgrounds
- **WHEN** the accent is compared with the background and the card color in light and in dark appearance
- **THEN** every contrast ratio is at least 4.5:1

#### Scenario: Label on an accent-filled surface
- **WHEN** the on-accent color is compared with the accent in light and in dark appearance
- **THEN** every contrast ratio is at least 4.5:1, and the color is white in light and a near-black ink in dark appearance
