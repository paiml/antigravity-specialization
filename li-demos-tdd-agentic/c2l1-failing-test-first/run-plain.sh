#!/usr/bin/env bash
# c2l1 plain-terminal run: no agent, no agy. Runs the slugify crate's own tests and pv contracts in this repo.
# Any failing step exits non-zero; LESSON-STATUS is RUNS only when every step passes. Refs #14
set -euo pipefail
here="$(cd "$(dirname "$0")/.." && pwd)"
cd "$here/slugify"
log="$here/slugify/.cargo-test.log"
fail() { echo "LESSON-STATUS: FAILED ($1)"; exit 1; }

echo "== cargo test (slugify crate)"
if ! env -u CARGO_PROFILE_RELEASE_CODEGEN_UNITS -u CARGO_PROFILE_RELEASE_LTO \
  CARGO_TARGET_DIR="${CARGO_TARGET_DIR:-$here/slugify/target}" HOME="${HOME}" \
  nice -n 10 cargo test -j 8 >"$log" 2>&1; then
  echo "--- cargo output (tail) ---"; tail -n 30 "$log"
  fail "cargo test"
fi
echo "cargo test: all passed"
grep -E '^test |test result' "$log"

echo "== pv validate contracts/"
pv validate contracts/ || fail "pv validate"
echo "== pv verify-bindings contracts/binding.yaml"
pv verify-bindings contracts/binding.yaml || fail "pv verify-bindings"
echo "LESSON-STATUS: RUNS"
