# Testing

## Host checks

```bash
./gradlew :app:assembleDebug
./scripts/unitTests.sh verifyPaparazziDebug
```

The script runs the Android debug JVM tests and the CI tooling JVM tests. Passing `verifyPaparazziDebug` also compares screenshots against their committed baselines. The Phase 1 baseline is 412 host-side tests. See [development](development.md#codex-cloud) for the Cloud launcher and [screenshot testing](guidelines/Screenshot-Testing.md) for intentional baseline updates.

Gradle's test result XML lives under each module's `build/test-results/`. Paparazzi HTML reports are under `build/reports/paparazzi/debug/` in each relevant module. Use these reports to investigate failures before updating baselines.

GitHub runs the host checks in [Android CI](../.github/workflows/ci.yml). After a successful run, open the run's **Artifacts** section and download `my-wallet-debug-apk`. GitHub retains it for 14 days.

## Device checks

With an emulator or device connected to ADB, run `./scripts/integrationTests.sh`. This runs the instrumented suites in `:shared:data:core` and `:shared:domain`, including Room migration tests.

The separate [Android instrumentation workflow](../.github/workflows/integration_test.yml) uses a KVM-backed API 34 Google APIs emulator with writable ADB state. It runs on pull requests and can be dispatched manually. Use it for device coverage when a Cloud instance has no emulator or writable ADB state.

For test structure and fixtures, see the [unit testing guidelines](guidelines/Unit-Testing.md).
