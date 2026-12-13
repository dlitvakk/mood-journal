# test-infrastructure Specification

## Purpose
Defines the shared test tooling and continuous integration so every feature is tested the same way and regressions are caught on every pull request.

## Requirements

### Requirement: Leak-tracking helper
The test target SHALL provide `trackForMemoryLeaks(_:)` on `XCTestCase`, which fails the test if the tracked object is still alive after the test has finished.

#### Scenario: Leak detected
- **WHEN** a tracked object is still referenced after the test finishes
- **THEN** the test fails with a potential memory leak message

#### Scenario: Clean object
- **WHEN** a tracked object is released by the end of the test
- **THEN** the test passes

### Requirement: Deterministic test support
Tests SHALL use a fixed Gregorian calendar in UTC and a fixed reference date, with a builder for entries, so results do not depend on the machine's time zone or clock.

#### Scenario: Fixed reference
- **WHEN** a test builds an entry from days and hours ago
- **THEN** its date is computed from the fixed reference date

### Requirement: Coverage is measured
The shared scheme SHALL gather code coverage for the app target when tests run.

#### Scenario: Coverage report
- **WHEN** the tests run with coverage enabled
- **THEN** a line coverage percentage for the app target is available

### Requirement: CI runs the test suites on every change
A GitHub Actions workflow SHALL run on every pull request and every push to `main`, build the project with the newest installed Xcode 26 and run the unit and UI tests on an iPhone 17 simulator.

#### Scenario: Pull request
- **WHEN** a pull request is opened or updated
- **THEN** the unit and UI tests run and the check reports pass or fail

### Requirement: CI reports and enforces coverage
The workflow SHALL print per-target coverage and write it to the job summary, SHALL fail the job when app line coverage is below the configured minimum of 50%, and SHALL upload the test result bundle.

#### Scenario: Below minimum
- **WHEN** app line coverage is 49%
- **THEN** the coverage step fails

#### Scenario: Reports
- **WHEN** the tests finish, whether they passed or not
- **THEN** the coverage summary and result bundle are still published when available
