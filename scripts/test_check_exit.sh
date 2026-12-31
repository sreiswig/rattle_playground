#!/usr/bin/env bash
# Copyright 2026 Sam Reiswig
# SPDX-License-Identifier: Apache-2.0

# Check that `make check` returns the failing tool's exit code.
# A stub `bazel` exits 7. The proof is not run.

set -euo pipefail
root="$(cd "$(dirname "$0")/.." && pwd)"
stub_dir="$(mktemp -d)"
trap 'rm -rf "$stub_dir"' EXIT

cat > "$stub_dir/bazel" << 'EOF'
#!/usr/bin/env bash
exit 7
EOF
chmod +x "$stub_dir/bazel"

# A fake compiler tree so check-ready passes, pinned to the recorded commit
# only if the real tree is absent. The stub replaces bazel, so the commit
# check is skipped by pointing RATTLE_DIR at a tree whose parent is a git
# checkout of the pinned commit when one exists; otherwise this test uses
# SKIP_RATTLE_PIN=1.
fake="$stub_dir/rattle"
mkdir -p "$fake/build"
printf '#!/usr/bin/env bash\nexit 0\n' > "$fake/build/rattle"
chmod +x "$fake/build/rattle"

saved_link=""
if [[ -L "$root/.rattle" ]]; then
  saved_link="$(readlink "$root/.rattle")"
fi
restore_link() {
  if [[ -n "$saved_link" ]]; then
    ln -sfn "$saved_link" "$root/.rattle"
  fi
  rm -rf "$stub_dir"
}
trap restore_link EXIT

set +e
RATTLE_DIR="$fake" BAZEL="$stub_dir/bazel" SKIP_RATTLE_PIN=1 SKIP_BAZEL_PIN=1 \
  bash "$root/scripts/check.sh" >/tmp/rattle-check-exit.out 2>&1
status=$?
set -e

if [[ "$status" -ne 7 ]]; then
  echo "scripts/check.sh returned $status, expected 7" >&2
  cat /tmp/rattle-check-exit.out >&2
  exit 1
fi

set +e
make -C "$root" check \
  RATTLE_DIR="$fake" \
  BAZEL="$stub_dir/bazel" \
  SKIP_RATTLE_PIN=1 \
  SKIP_BAZEL_PIN=1 \
  >/tmp/rattle-check-exit-make.out 2>&1
make_status=$?
set -e

if [[ "$make_status" -eq 0 ]]; then
  echo "make check succeeded with a failing stub tool" >&2
  cat /tmp/rattle-check-exit-make.out >&2
  exit 1
fi
if ! grep -q "exit 7" /tmp/rattle-check-exit-make.out; then
  echo "make check did not report the stub tool's exit code 7" >&2
  cat /tmp/rattle-check-exit-make.out >&2
  exit 1
fi
echo "scripts/check.sh propagated exit code 7; make check failed and reported it"
