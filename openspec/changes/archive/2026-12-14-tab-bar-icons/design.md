# Design

## Context

`TabBarController.wrap(_:symbol:id:)` builds each tab item with `UIImage(systemName:)`. Each student replaces one `make…()` method that calls `wrap`, so the signature is effectively a shared contract. The Figma Today mockup defines the icons as 24-point line drawings with a 2-point stroke and round caps and joins. See proposal.md.

## Goals / Non-Goals

**Goals:**
- Icons that match the mockup and tint correctly in light and dark mode.
- No change to what teammates call.

**Non-Goals:**
- Filled selected variants, animated icons, changes to the placeholder screens.

## Decisions

- **SVG in the asset catalog, template rendering, vector preserved.** The four SVGs are 24 × 24 with a 2-point round stroke in black. The asset's rendering intent is "template", so the system replaces the color, and `preserves-vector-representation` keeps them sharp at every scale. Alternative: PDF assets, rejected because SVG is plain text, diffs readably in pull requests and can be written by hand from the mockup. Alternative: drawing with `UIBezierPath` in code, rejected because assets are the standard place for static icons and need no code or tests of their own.
- **One outline icon per tab, tinted when selected.** The selected tab uses the same image in the accent color, as in the mockup. No filled variant, which would double the drawing work.
- **Keep `wrap(_:symbol:id:)` unchanged and look the icon up by identifier.** A private table maps `tab.today`, `tab.history`, `tab.insights` and `tab.settings` to the asset names `TabToday`, `TabHistory`, `TabInsights` and `TabSettings`. The `symbol` argument is the fallback when an identifier has no asset. Alternative: replace `symbol:` with an asset name, rejected because it would break every teammate's `make…()` call and needs everyone's approval as a contract change.
- **Settings icon without filled knobs.** The mockup filled the slider knobs with the bar color, which a template image cannot do. In the SVG the lines stop at each knob and the knob is an outlined circle, so it reads the same on any background.
- **Threading and ownership.** Everything runs on the main thread at tab bar creation; `UIImage(named:)` caches the images. Nothing is retained beyond the tab items.

## Risks / Trade-offs

- [A missing or misnamed asset silently falls back to the SF Symbol] → a test asserts that every tab's image is template-rendered and that the four asset names resolve, which an SF Symbol would fail.
- [Custom icons do not scale with Dynamic Type the way SF Symbols can] → tab bar icons keep a fixed size in the standard tab bar either way; accepted.
- [SVG support in the asset compiler] → the project targets iOS 17, where SVG assets are supported; the full test run builds the catalog.
