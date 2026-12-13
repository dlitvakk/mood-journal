# Tasks

## 1. Accent and on-accent tokens

- [x] 1.1 Write the tests first: `Theme.accent` resolves to `#6A5AE0` in light and `#9A8DFF` in dark, accent-versus-background and accent-versus-card contrast is at least 4.5:1 in both appearances, `Theme.onAccent` is white in light and near-black in dark with at least 4.5:1 against the accent; run them with `xcodebuild test` and see them fail
- [x] 1.2 Change `Theme.accent` and add `Theme.onAccent`; verify the new tests pass
- [x] 1.3 Run the full suite (unit and UI tests) with coverage and look at the app in light and dark mode on the simulator; verify it passes, coverage stays above 50%, and the tab selection and placeholder icon are lilac
- [x] 1.4 Run `openspec validate lilac-accent --strict`; verify it passes

## Workflow follow-up

- Open the pull request and wait for the `test` check to pass.
- Archive the change after the pull request is merged.
