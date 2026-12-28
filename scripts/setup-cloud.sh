#!/usr/bin/env bash
set -euo pipefail

cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.."
if [[ $(uname -s) != Linux || $(uname -m) != x86_64 ]]; then
    echo "The Cloud bootstrap requires Linux x86_64. See docs/development.md for other environments." >&2
    exit 1
fi

toolchain_dir=${MY_WALLET_TOOLCHAIN_DIR:-"$PWD/.cloud-toolchain"}
mkdir -p -- "$toolchain_dir"
toolchain_dir=$(cd -- "$toolchain_dir" && pwd -P)
export JAVA_HOME="$toolchain_dir/jdk17-17.0.21.1_2"
export ANDROID_HOME="$toolchain_dir/sdk"
export ANDROID_SDK_ROOT="$ANDROID_HOME"
export ANDROID_USER_HOME="$toolchain_dir/android-user"
export GRADLE_USER_HOME="$toolchain_dir/gradle"
export PATH="$JAVA_HOME/bin:$ANDROID_HOME/platform-tools:$PATH"

# JVM clients need system properties for the managed HTTP proxy and CA store.
java_network_options=$(python3 - <<'PY'
import os
from urllib.parse import urlsplit


def proxy_options(protocol):
    value = os.environ.get(f"{protocol}_proxy") or os.environ.get(f"{protocol.upper()}_PROXY")
    if not value:
        return []
    url = urlsplit(value)
    if url.scheme != "http" or not url.hostname or url.username is not None:
        raise SystemExit("The Cloud bootstrap expects an HTTP proxy without embedded credentials.")
    return [f"-D{protocol}.proxyHost={url.hostname}", f"-D{protocol}.proxyPort={url.port or 80}"]


options = proxy_options("http") + proxy_options("https")
if options:
    no_proxy = os.environ.get("no_proxy") or os.environ.get("NO_PROXY", "")
    hosts = []
    for entry in no_proxy.split(","):
        host = entry.strip()
        if not host or "/" in host or ":" in host:
            continue
        hosts.extend([host[1:], "*" + host] if host.startswith(".") else [host])
    if hosts:
        options.append("-Dhttp.nonProxyHosts=" + "|".join(hosts))
    if os.path.isfile("/etc/ssl/certs/java/cacerts"):
        options.append("-Djavax.net.ssl.trustStore=/etc/ssl/certs/java/cacerts")
print(" ".join(options))
PY
)
if [[ -n $java_network_options ]]; then
    export JAVA_TOOL_OPTIONS="$java_network_options${JAVA_TOOL_OPTIONS:+ $JAVA_TOOL_OPTIONS}"
fi
export GRADLE_OPTS="-Dorg.gradle.workers.max=1 -Dorg.gradle.project.kotlin.compiler.execution.strategy=in-process${GRADLE_OPTS:+ $GRADLE_OPTS}"

(
    flock 9
    staging=$(mktemp -d "$toolchain_dir/.setup.XXXXXX")
    trap 'rm -rf -- "$staging"' EXIT

    download() {
        local url=$1 checksum=$2 destination=$3
        curl --fail --silent --show-error --location --retry 3 --connect-timeout 20 \
            --output "$destination" "$url"
        printf '%s  %s\n' "$checksum" "$destination" | sha256sum --check
    }

    if [[ ! -x "$JAVA_HOME/bin/javac" ]]; then
        download \
            'https://github.com/adoptium/temurin17-binaries/releases/download/jdk-17.0.21.1%2B2/OpenJDK17U-jdk_x64_linux_hotspot_17.0.21.1_2.tar.gz' \
            '0b0ac5eab6db6abaec68c9913bcddb31321e5da411c45073d520d9c125e6f7b4' \
            "$staging/jdk.tar.gz"
        mkdir "$staging/jdk"
        tar -xzf "$staging/jdk.tar.gz" -C "$staging/jdk" --strip-components=1
        mv -T -- "$staging/jdk" "$JAVA_HOME"
        rm -- "$staging/jdk.tar.gz"
    fi

    sdkmanager="$ANDROID_HOME/cmdline-tools/19.0/bin/sdkmanager"
    if [[ ! -x $sdkmanager ]]; then
        download \
            'https://dl.google.com/android/repository/commandlinetools-linux-13114758_latest.zip' \
            '7ec965280a073311c339e571cd5de778b9975026cfcbe79f2b1cdcb1e15317ee' \
            "$staging/android-cli.zip"
        unzip -q "$staging/android-cli.zip" -d "$staging"
        mkdir -p "$ANDROID_HOME/cmdline-tools"
        mv -T -- "$staging/cmdline-tools" "$ANDROID_HOME/cmdline-tools/19.0"
        rm -- "$staging/android-cli.zip"
    fi

    mkdir -p "$ANDROID_USER_HOME" "$GRADLE_USER_HOME"
    packages=()
    [[ -f "$ANDROID_HOME/platforms/android-35/android.jar" ]] || packages+=('platforms;android-35')
    [[ -f "$ANDROID_HOME/platforms/android-36/android.jar" ]] || packages+=('platforms;android-36')
    [[ -x "$ANDROID_HOME/build-tools/35.0.0/aapt2" ]] || packages+=('build-tools;35.0.0')
    if (( ${#packages[@]} )); then
        # Report sdkmanager's exit status. It closes the pipe when it finishes.
        set +o pipefail
        yes 2>/dev/null | "$sdkmanager" --sdk_root="$ANDROID_HOME" --install "${packages[@]}"
    fi
) 9>"$toolchain_dir/.setup.lock"

if (( $# == 0 )); then
    set -- ./gradlew --version
fi
exec "$@"
