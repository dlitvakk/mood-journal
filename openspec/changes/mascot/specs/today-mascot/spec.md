## ADDED Requirements

### Requirement: Resolve mascot presentation from mood and date

The engine SHALL return a neutral greeting when the most recent entry is missing or from a different local calendar day. Restoring today's entry SHALL show its mood using idle motion. Saving a mood SHALL select one of three phrases for it, with a shake for Awful or Bad, a droop for Okay, and a bounce for Good or Great.

#### Scenario: Reopen the screen after midnight

- **WHEN** the latest entry was recorded just before the current local day
- **THEN** the mascot starts with the neutral greeting

#### Scenario: Save a mood

- **WHEN** the host requests a reaction for a mood
- **THEN** the state carries that mood, a phrase from its set and the designated animation

### Requirement: Render the Figma cloud with native layers

The view SHALL draw the six states and the light and dark palettes from `Mascot sheet v2`. It SHALL use the approved local gradients for the cloud rather than the shared selection colors.

#### Scenario: Preview a draft selection

- **WHEN** the host previews a mood
- **THEN** the color, expression and weather details update immediately
- **AND** the previously applied phrase stays available as the accessibility label on `today.mascot`

#### Scenario: Apply a saved reaction

- **WHEN** the host applies an animated state in an active, visible view
- **THEN** the view publishes the new phrase and plays the associated reaction

### Requirement: Respect motion preferences and visibility

The mascot SHALL breathe and blink every three to six seconds while visible in an active scene with motion allowed. It SHALL stop timers, reactions and decorative motion when detached, hidden, inactive or when Reduce Motion is enabled.

#### Scenario: Reduce Motion or navigation hides movement

- **WHEN** motion becomes unavailable
- **THEN** the view retains its static expression and phrase and removes decorative animations
- **AND** resuming restores idle motion without replaying a saved reaction
