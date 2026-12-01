#!/usr/bin/env bash
# c2l1 plain-terminal run: no agent, no agy. Runs the slugify crate's own tests and pv contracts in this repo.
# Every step's exit code is checked. LESSON-STATUS is RUNS only when every step exits 0; any failure
# prints LESSON-STATUS: FAILED and exits non-zero. No step's output is piped or silenced. Refs #14
set -euo pipefail
here="$(cd "$(dirname "$0")/.." && pwd)"
cd "$here/slugify"
log="$here/slugify/.cargo-test.log"

# step NAME CMD...: run CMD, show its tail on failure, stop the whole script on any non-zero exit.
step() {
  local name="$1"; shift
  local rc=0
  echo "== $name"
  "$@" >"$log.step" 2>&1 || rc=$?
  if [ "$rc" -ne 0 ]; then
    echo "--- $name output (tail) ---"; tail -n 30 "$log.step"
    echo "LESSON-STATUS: FAILED ($name exit $rc)"
    exit "$rc"
  fi
  tail -n 3 "$log.step"
  cat "$log.step" >>"$log"
}

: >"$log"
step "cargo test (slugify crate)" \
  env -u CARGO_PROFILE_RELEASE_CODEGEN_UNITS -u CARGO_PROFILE_RELEASE_LTO \
    CARGO_TARGET_DIR="${CARGO_TARGET_DIR:-$here/slugify/target}" HOME="${HOME}" \
    nice -n 10 cargo test -j 8

step "pv validate contracts/" pv validate contracts/
step "pv verify-bindings contracts/binding.yaml" pv verify-bindings contracts/binding.yaml

echo "LESSON-STATUS: RUNS"
