#!/usr/bin/env bash
# c2l1 plain-terminal run: no agent, no agy. Runs the slugify crate's own tests and pv contracts in this repo.
# Refs #14
set -uo pipefail
here="$(cd "$(dirname "$0")/.." && pwd)"
cd "$here/slugify" || exit 2
echo "== cargo test (slugify crate)"
CARGO_TARGET_DIR="${CARGO_TARGET_DIR:-$here/slugify/target}" nice -n 10 cargo test -j 8 2>&1 | grep -E '^test |test result' | tail -n 20
t=${PIPESTATUS[0]}
echo "== pv validate contracts/"
pv validate contracts/ 2>&1 | tail -n 2
echo "== pv verify-bindings binding.yaml"
pv verify-bindings contracts/binding.yaml 2>&1 | tail -n 2
if [ "$t" -eq 0 ]; then echo "LESSON-STATUS: RUNS"; else echo "LESSON-STATUS: FAILED"; fi
