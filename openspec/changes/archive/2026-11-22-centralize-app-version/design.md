# Design

## Context

`AppConfig.appVersion` was a `const`, used by the Dio client header and the login page.

## Goals / Non-Goals

**Goals:** one place to edit the version; no change to readers.
**Non-Goals:** build flavors, remote version checks.

## Decisions

- Use `package_info_plus` and a static, mutable `appVersion` filled by `AppConfig.init()`, awaited in `main()` before `setupDi()` so the lazily created Dio sees the real value. Alternative: `--dart-define` from CI; rejected as it adds a second place to set the version.
- Default `'0.0.0'` keeps tests working without platform channels.

## Risks / Trade-offs

- Anything that needs the version as a compile-time constant cannot use it (none do today; in `centrow-app` a const default parameter had to become nullable).
