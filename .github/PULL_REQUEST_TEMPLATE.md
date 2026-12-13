## What and why

<!-- One or two sentences. Name the task from PLAN.md (for example B3). -->

## Checklist

- [ ] Branch is `feat/<short-name>`; commits follow Conventional Commits (`feat(history): add swipe to delete`)
- [ ] ViewModel has no `import UIKit`; dependencies come through `init` (no singletons)
- [ ] `[weak self]` in every `sink`, `DispatchQueue.async` and stored closure; subscriptions live in `Set<AnyCancellable>`
- [ ] UI updates arrive on main (`.receive(on: DispatchQueue.main)`); file I/O and heavy work run in the background
- [ ] Unit tests added, including a `trackForMemoryLeaks` test for each new VC and VM
- [ ] Accessibility identifiers match the spec
- [ ] Checked in Dark Mode and at the largest Dynamic Type size
- [ ] `Cmd+U` is green locally

## Screenshots

<!-- Light and dark, if the UI changed. -->
