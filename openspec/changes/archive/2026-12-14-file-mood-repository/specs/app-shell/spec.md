# Spec Delta

## MODIFIED Requirements

### Requirement: Dependencies are composed from launch arguments
`AppDependencies.make` SHALL create the repository, calendar and clock in one place. A normal launch SHALL use a file-backed repository at `Documents/entries.json`, and `make` SHALL accept a different storage URL so tests never touch real user data. The launch argument `-uiTesting` SHALL give an empty in-memory repository, `-uiTesting -seedSampleData` SHALL fill it from `SampleData`, and `-seedSampleData` alone SHALL have no effect.

#### Scenario: Normal launch
- **WHEN** no launch arguments are given and no file exists at the storage URL
- **THEN** the repository is empty

#### Scenario: Normal launch keeps data
- **WHEN** an entry is added in a normal launch and dependencies are made again with the same storage URL after pending writes finish
- **THEN** the second repository holds that entry

#### Scenario: Default storage location
- **WHEN** no storage URL is passed
- **THEN** the file is `entries.json` in the app's Documents folder

#### Scenario: UI testing never writes to disk
- **WHEN** the arguments include `-uiTesting`
- **THEN** the repository is in-memory and no file is created at the storage URL

#### Scenario: Seeded UI testing
- **WHEN** the arguments are `-uiTesting -seedSampleData`
- **THEN** the repository holds the sample entries

#### Scenario: Seed flag alone
- **WHEN** only `-seedSampleData` is given and no file exists at the storage URL
- **THEN** the repository is empty

#### Scenario: Injected clock and calendar
- **WHEN** a clock and calendar are passed to `make`
- **THEN** the resulting dependencies return them unchanged
