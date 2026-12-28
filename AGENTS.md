# My Wallet development instructions

- Work against `MarcoRuta/my-wallet`. Open topic branches from `main` and target the fork's `main` in pull requests. Leave merging to the maintainer.
- Start with the [documentation index](docs/README.md). In Codex Cloud, run builds through [the Cloud bootstrap](docs/development.md#codex-cloud) so the pinned SDK and memory settings are used.
- Use JDK 17, the checked-in Gradle 8.11.1 wrapper, Android SDK platforms 35 and 36, and Build Tools 35.0.0. Keep the libraries on API 35 while the current Paparazzi setup requires it.
- Put change-specific verification in the pull request. The [testing guide](docs/testing.md) covers the debug APK, Android and JVM host tests, screenshot verification, and device instrumentation.
- Preserve application IDs, signing compatibility, Room schemas, and backup formats when working on build or infrastructure changes. Treat changes to monetary calculations and persisted data as separate work with migration and regression coverage.
- Keep upstream attribution and the GPL-3.0 license. Keep SDKs, caches, signing material, local configuration, and build outputs out of commits. Preserve the existing tracked debug inputs unless a task explicitly calls for changing them.
- Keep automation scoped to this fork. Changes that publish artifacts outside GitHub Actions or connect release services require an explicit release decision.
