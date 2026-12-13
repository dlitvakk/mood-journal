# Tasks

## 1. Icon assets

- [ ] 1.1 Write the test first: all four asset names (`TabToday`, `TabHistory`, `TabInsights`, `TabSettings`) resolve with `UIImage(named:)` and are template-rendered; run it with `xcodebuild test` and see it fail
- [ ] 1.2 Add the four SVG image sets (24 x 24, 2-point round stroke, template rendering, vector preserved) to `Assets.xcassets`; verify the asset test passes and the app builds

## 2. Tab bar

- [ ] 2.1 Write the test first: each tab item's image is template-rendered and differs from the SF Symbol fallback, and the tab order of icons is calendar, clock, bars, sliders (compare against the named assets); see it fail
- [ ] 2.2 Resolve the tab icon by identifier in `TabBarController.wrap`, keeping its signature and the symbol as fallback; verify the tests pass and `grep` shows no call site changed
- [ ] 2.3 Run the full suite (unit and UI tests) with coverage; verify it passes and coverage stays above 50%
- [ ] 2.4 Run `openspec validate tab-bar-icons --strict`; verify it passes

## Workflow follow-up

- Open the pull request and wait for the `test` check to pass.
- Archive the change after the pull request is merged.
