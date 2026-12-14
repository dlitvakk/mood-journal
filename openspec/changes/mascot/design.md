# Design

## Context

PLAN.md B1 and B2 define the component, language behavior and animation families. Student B approved the specific color source and immediate visual preview in the planning brief.

## Goals / Non-Goals

- Render the neutral and five mood poses with colors, fills and vector details from the exported sheet.
- Keep calendar and phrase logic independent of UIKit.
- Keep journal storage, draft ownership and confirmation haptics in the host.

## Decisions

- Use the injected calendar to compare the last entry with the current day. Restore today's mood and phrase with idle motion so opening a tab never replays a saved reaction. Use a neutral greeting for a different day or an empty journal.
- Keep the normalized SVG geometry as native path data in `MascotArtwork`. The supplied SVG has SHA-256 `fd93b82d9cf82cdeac4d2d374ef362e7ff0e37a50a334d92813d2d069ccab084`. The app uses Core Animation layers and carries neither the SVG nor a raster copy. Card backgrounds and captions belong to the design sheet rather than the cloud.
- Normalize the gradient coordinates to the shared artwork bounds. Use the two original color stops. Resolve the selected appearance when UIKit reports a style change. The separate open and closed eye vectors use the source blink geometry.
- Use a single cubic segment for the animated mouth so path interpolation always sees matching topology. The filled smile and tongue appear together for Great.
- Keep UIKit, layer writes and the blink timer on the main actor. Timer callbacks capture the view weakly. Scene notifications are filtered to the view's window. The host can pause the view during navigation using `setVisible`.

## Risks / Trade-offs

- The artwork includes subpixel SVG coordinates. Native rendering retains these coordinates subject to the original SVG's numeric precision and the device's antialiasing.
- The accessible phrase stays stable while the draft image changes. The host should avoid announcing the same phrase twice when it puts a separate visible phrase near the mascot.
