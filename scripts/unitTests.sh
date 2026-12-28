#!/usr/bin/env bash
set -euo pipefail

cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.."
exec ./gradlew testDebugUnitTest \
    :ci-actions:base:test \
    :ci-actions:issue-assign:test \
    :ci-actions:issue-create-comment:test \
    :ci-actions:compose-stability:test \
    :ci-actions:pr-description-check:test \
    "$@"
