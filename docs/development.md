# Development

## Toolchain

| Component | Baseline |
| --- | --- |
| JDK | Temurin 17 in CI. The Linux Cloud bootstrap pins 17.0.21.1+2. |
| Gradle | 8.11.1 via the checked-in wrapper and its distribution checksum |
| Android | SDK platforms 35 and 36, Build Tools 35.0.0, minimum device API 28 |

The app compiles against and targets API 36. Libraries compile against API 35 for Paparazzi compatibility.

## Codex Cloud

On Linux x86_64, run the bootstrap from the checkout. The default invocation installs any missing tools and checks the wrapper. Running it with a command exports the toolchain for that command.

```bash
./scripts/setup-cloud.sh
./scripts/setup-cloud.sh ./gradlew :app:assembleDebug
./scripts/setup-cloud.sh ./scripts/unitTests.sh verifyPaparazziDebug
```

The bootstrap needs Bash, Python 3, curl, unzip, tar, sha256sum, and flock. It verifies the JDK and Android command-line tool archives, accepts licenses for the requested SDK packages, and reuses the installed tools and the Gradle cache under the ignored `.cloud-toolchain/` directory. Set `MY_WALLET_TOOLCHAIN_DIR` to an absolute, writable workspace path to share a cache across checkouts. The script uses the Cloud HTTP proxy and system Java CA store when configured.

On an 8 GiB instance, the launcher defaults to one Gradle worker and in-process Kotlin compilation. Allow several GiB of free disk space for a cold dependency resolution and build.

For Codex sessions on the same workspace, invoke builds through `scripts/setup-cloud.sh` to reuse the existing installation. For fresh instances, configure the saved Codex Cloud environment's setup step to run `./scripts/setup-cloud.sh` from the checkout and publish the prepared environment. The repository script also provisions an empty workspace when invoked directly. Select a revision containing the script when preparing that environment.

## Local development

Install the SDK versions above and set `JAVA_HOME` and `ANDROID_HOME`, or select the matching Gradle JDK and SDK in Android Studio. An SDK can also be supplied by the existing Nix dev shell.

```bash
./gradlew :app:assembleDebug
```

The APK is written to `app/build/outputs/apk/debug/app-debug.apk`. See [testing](testing.md) for the other checks.
