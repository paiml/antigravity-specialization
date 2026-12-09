#!/bin/sh
# C2 lab gate (LAB-STD-001): TDD with Google Antigravity (slugify).
# Usage:
#   ./check.sh              # check lab/starter
#   ./check.sh DIR          # check a specific crate directory
#   ./check.sh --self-test  # prove starter fails, solution passes, 0-test crate fails
set -u
lab=$(cd "$(dirname "$0")" && pwd)
MIN_TESTS=8

fail() { echo "LAB FAIL: $1" >&2; exit 1; }

if [ "${1:-}" = "--self-test" ]; then
  echo "SELF-TEST: C2 lab/check.sh"
  [ -d "$lab/starter" ] || fail "self-test: missing $lab/starter"
  [ -d "$lab/solution" ] || fail "self-test: missing $lab/solution"

  base_target="${CARGO_TARGET_DIR:-}"
  if [ -n "$base_target" ]; then
    CARGO_TARGET_DIR="${base_target}-starter" sh "$0" "$lab/starter" > /dev/null 2>&1 && fail "self-test: starter unexpectedly passed"
    rm -rf "${base_target}-starter"
  else
    sh "$0" "$lab/starter" > /dev/null 2>&1 && fail "self-test: starter unexpectedly passed"
  fi
  echo "  PASS starter fails (expected)"

  if [ -n "$base_target" ]; then
    if ! CARGO_TARGET_DIR="${base_target}-solution" sh "$0" "$lab/solution" > /dev/null 2>&1; then
      rm -rf "${base_target}-solution"
      fail "self-test: solution failed"
    fi
    rm -rf "${base_target}-solution"
  else
    sh "$0" "$lab/solution" > /dev/null 2>&1 || fail "self-test: solution failed"
  fi
  echo "  PASS solution passes"

  vac=$(mktemp -d) || fail "self-test: cannot make temp dir"
  mkdir -p "$vac/src"
  cat > "$vac/Cargo.toml" << 'EOF'
[package]
name = "vacuous-lab"
version = "0.1.0"
edition = "2021"
EOF
  printf 'pub fn noop() {}\n' > "$vac/src/lib.rs"
  if [ -n "$base_target" ]; then
    if CARGO_TARGET_DIR="${base_target}-vacuous" sh "$0" "$vac" > /dev/null 2>&1; then
      rm -rf "${vac:?}" "${base_target}-vacuous"
      fail "self-test: vacuous 0-test crate unexpectedly passed"
    fi
    rm -rf "${base_target}-vacuous"
  else
    if sh "$0" "$vac" > /dev/null 2>&1; then
      rm -rf "${vac:?}"
      fail "self-test: vacuous 0-test crate unexpectedly passed"
    fi
  fi
  rm -rf "${vac:?}"
  echo "  PASS anti-vacuity fails on 0-test crate"

  contract="$lab/../li-demos-tdd-agentic/slugify/contracts/slugify-spec-lines-v1.yaml"
  if command -v pv > /dev/null 2>&1 && [ -f "$contract" ]; then
    pv validate "$contract" > /dev/null 2>&1 || fail "self-test: pv validate $contract failed"
    echo "  PASS pv validate slugify-spec-lines-v1.yaml"
  fi

  if command -v pmat > /dev/null 2>&1 && [ -e "$lab/../.git" ]; then
    if pmat comply check --path "$lab/.." > /dev/null 2>&1; then
      echo "  PASS pmat comply check"
    elif [ "${PMAT_COMPLY_STRICT:-0}" = "1" ]; then
      fail "self-test: pmat comply check failed (strict)"
    else
      echo "  INFO pmat comply check reported pre-existing repo findings (non-blocking)"
    fi
  fi

  echo "SELF-TEST OK"
  exit 0
fi

if [ $# -eq 0 ]; then
  target="${LAB_STARTER:-$lab/starter}"
elif [ $# -eq 1 ]; then
  target="$1"
else
  fail "usage: check.sh [DIR|--self-test]"
fi

[ -f "$target/Cargo.toml" ] || fail "no Cargo.toml in $target"
command -v cargo > /dev/null 2>&1 || fail "cargo is required"

scratch=$(mktemp -d) || fail "cannot make scratch dir"
trap 'rm -rf "${scratch:?}"' EXIT INT TERM
out="$scratch/cargo-test.log"

if [ -n "${CARGO_TARGET_DIR:-}" ]; then
  # bashrs disable=SEC010
  (cd "$target" && nice -n 10 cargo test -j 8 --offline) > "$out" 2>&1
  rc=$?
elif [ "$lab" = "/home/learner/lab" ]; then
  # bashrs disable=SEC010
  (cd "$target" && nice -n 10 cargo test -j 8 --offline) > "$out" 2>&1
  rc=$?
else
  # bashrs disable=SEC010
  (cd "$target" && CARGO_TARGET_DIR="$scratch/target" nice -n 10 cargo test -j 8 --offline) > "$out" 2>&1
  rc=$?
fi

if [ "$rc" -ne 0 ]; then
  cat "$out" >&2
  fail "cargo test --offline failed (rc=$rc)"
fi

passed=$(awk '/^test result: ok\./ { s += $4 } END { print s + 0 }' "$out")
failed=$(awk '/^test result:/ { s += $6 } END { print s + 0 }' "$out")
if [ "$failed" -ne 0 ]; then
  cat "$out" >&2
  fail "$failed test(s) failed"
fi
if [ "$passed" -lt "$MIN_TESTS" ]; then
  cat "$out" >&2
  fail "anti-vacuity: expected at least $MIN_TESTS passing tests, got $passed"
fi

echo "LAB OK: slugify lab passed ($passed/$MIN_TESTS+ contract tests green)"
