#!/usr/bin/env bash
# c2l1 plain-terminal run: no agent, no agy. Runs the slugify crate's own tests and pv contracts in this repo.
# Refs #14
set -uo pipefail
here="$(cd "$(dirname "$0")/.." && pwd)"
cd "$here/slugify" || exit 2
rc=0
echo "== cargo test (slugify crate)"
CARGO_TARGET_DIR="${CARGO_TARGET_DIR:-$here/slugify/target}" nice -n 10 cargo test -j 8 >"$here/slugify/.cargo-test.log" 2>&1 || rc=1
grep -E '^test |test result|error' "$here/slugify/.cargo-test.log" | tail -n 20
echo "== pv validate contracts/"
pv validate contracts/ || rc=1
echo "== pv verify-bindings contracts/binding.yaml"
pv verify-bindings contracts/binding.yaml || rc=1
if [ "$rc" -eq 0 ]; then echo "LESSON-STATUS: RUNS"; else echo "LESSON-STATUS: FAILED"; fi
exit "$rc"
