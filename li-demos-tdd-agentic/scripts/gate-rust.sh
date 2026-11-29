#!/usr/bin/env bash
# Rust half of the gate: the slugify crate's tests must run, and at least one must run.
set -uo pipefail
cd "$(dirname "$0")/.." || exit 1
cd slugify || exit 1
out=$(nice -n 10 cargo test -j 8 2>&1)
rc=$?
passed=$(echo "$out" | grep -E '^test result: ok' | sed -E 's/.* ([0-9]+) passed.*/\1/' | paste -sd+ - | bc)
echo "rust: cargo test rc $rc, ${passed:-0} tests passed"
if [ "$rc" -ne 0 ] || [ "${passed:-0}" -eq 0 ]; then echo "$out" | tail -n 20; echo "FAIL"; exit 1; fi
echo "rust OK"
