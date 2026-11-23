## Purpose
Keep one source of truth for the app version so the API header and UI always match the released build.

## ADDED Requirements

### Requirement: App version comes from pubspec at runtime
The system SHALL read the app version and build number from the platform package info, derived from `version:` in `pubspec.yaml`, during startup before dependency injection is set up. The `X-Version` request header and the version text on the login page SHALL use that value. The system SHALL NOT keep a separate hardcoded version string.

#### Scenario: Version bumped in pubspec
- **WHEN** `version:` in `pubspec.yaml` changes to `1.1.0+5` and the app is rebuilt
- **THEN** the `X-Version` header and the login page show `1.1.0` without any other edit

#### Scenario: Before initialization
- **WHEN** `AppConfig.init()` has not run, such as in unit tests
- **THEN** the version is `0.0.0` and no platform call is made
