#!/usr/bin/env bash
# Copyright 2026 Sam Reiswig
# SPDX-License-Identifier: Apache-2.0

# Run the local proof check and exit with the failing tool's status.
# GNU Make itself exits 2 when a recipe fails, so this script is the
# entry point that preserves the Bazel exit code.

set -euo pipefail
cd "$(dirname "$0")/.."

RATTLE_DIR="${RATTLE_DIR:-$(cd .. && pwd)/rattle/rattle}"
BAZEL="${BAZEL:-bazel}"
TARGET="${TARGET:-//examples/path_confinement:path_confinement}"

make check-ready RATTLE_DIR="$RATTLE_DIR" BAZEL="$BAZEL" \
  SKIP_RATTLE_PIN="${SKIP_RATTLE_PIN:-0}" \
  SKIP_BAZEL_PIN="${SKIP_BAZEL_PIN:-0}"

ln -sfn "$RATTLE_DIR" .rattle
set +e
"$BAZEL" build "$TARGET"
status=$?
set -e
if [[ "$status" -eq 0 ]]; then
  echo "Proof check succeeded for $TARGET."
else
  echo "Proof check failed for $TARGET with exit $status."
fi
exit "$status"
