# Proposal

## Why

The app version was written twice: `version:` in `pubspec.yaml` and a hardcoded `AppConfig.appVersion`. They can drift, so the `X-Version` header and the login screen may show a version that differs from the released build.

## What Changes

- Read version and build number from the platform at startup (`package_info_plus`), with `pubspec.yaml` as the only place to edit.
- `AppConfig.appVersion` becomes a runtime value filled by `AppConfig.init()`, called in `main()` before DI setup. Existing readers are unchanged.

## Capabilities

### New Capabilities
- `app-version`: single source of truth for the app version used by the API header and the login screen.

### Modified Capabilities

## Impact

- `lib/shared/config/app_config.dart`, `lib/main.dart`, `pubspec.yaml` (new dependency `package_info_plus`)
- Before `init()` the value is `0.0.0`, so tests that skip init see that fallback.
- The same change was applied to the `centrow-app` project.
