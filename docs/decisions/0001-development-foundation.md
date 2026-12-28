# 0001. Build and CI foundation

**Status:** Accepted for Phase 1.

## Context

The upstream workflows mixed build verification with scheduled release, repository bots, and external publishing. Cloud testing also hit the 8 GiB memory limit and could not start ADB.

## Decisions

- Keep the existing application dependencies and the API 35/36 split. Use the Gradle wrapper as the Gradle version authority. The Cloud bootstrap uses verified downloads and workspace-local state.
- Run the debug build and host tests in a read-only GitHub Actions workflow. Store successful builds as expiring workflow artifacts. Run instrumentation in a separate emulator workflow so its device requirements are explicit.
- Retire inherited release, Telegram, version-bump, wrapper-update, issue-management, Dependabot, and other upstream workflow entries. Use Git history for their definitions. Detekt, Android lint, and Compose stability remain manually available through the existing scripts.
- Keep Fastlane and the existing app-side Google Services configuration for compatibility. The active workflows invoke neither Fastlane nor a Firebase deployment. Decide on service ownership before any release or deployment work.

## Consequences

The default Cloud build uses one worker and may take longer on a cold cache. The existing app identity, signing inputs, and financial data formats remain the compatibility baseline for future phases.
