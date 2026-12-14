# Tasks

- [x] Write tests for the reaction map, phrase pools and local-day behavior. Observe the tests failing against the empty implementation.
- [x] Implement the UIKit-independent engine and pass the engine tests.
- [x] Port the source artwork and build the native view with draft preview, reactions, blink and motion lifecycle.
- [x] Run the simulator tests for colors, preview, accessibility and motion behavior. Validate the OpenSpec change.

## Verification

- iPhone 17 on iOS 26.3 passed 134 unit tests, including 10 tests for the mascot.
- The view test checks each of the original six body gradients in both appearances.
- `openspec validate mascot --strict` passed.
