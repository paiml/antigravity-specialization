#!/bin/sh
# C2 lab gate (LAB-STD-001): TDD with Google Antigravity (slugify).
# Usage:
#   ./check.sh              # grade lab/starter (verifies pinned Cargo.toml + tests/slugify.rs)
#   ./check.sh DIR          # grade a specific crate directory
#   ./check.sh --self-test  # repo-checkout self-test (requires lab/solution/)
set -u
lab=$(cd "$(dirname "$0")" && pwd)
MIN_TESTS=8
TEST_TARGET=slugify
TEST_REL=tests/slugify.rs
CARGO_TOML_SHA256=ef570791a3fe9ec39371aca2fc6ce971a6123c57c7e900a482b43e05a9d4bdb5
TESTS_SHA256=116b1e12235c1171ad7a93171083d1c8bb08b5aad68be9d7f0e14e3eadd03adc

fail() { echo "LAB FAIL: $1" >&2; exit 1; }

file_sha256() {
  if command -v sha256sum > /dev/null 2>&1; then
    sha256sum "$1" | awk '{ print $1 }'
  elif command -v shasum > /dev/null 2>&1; then
    shasum -a 256 "$1" | awk '{ print $1 }'
  else
    fail "sha256sum or shasum is required"
  fi
}

# Cargo also reads its configuration from the environment: a compiler wrapper or extra rustc
# flags run or change code before the tests do, so the grading run drops them.
clean_cargo_env() {
  unset RUSTC_WRAPPER RUSTC_WORKSPACE_WRAPPER RUSTFLAGS CARGO_ENCODED_RUSTFLAGS \
    CARGO_BUILD_RUSTC_WRAPPER CARGO_BUILD_RUSTC_WORKSPACE_WRAPPER CARGO_BUILD_RUSTFLAGS
}

verify_and_run_tests() {
  dir="$1"
  suite="$2"
  [ -f "$dir/Cargo.toml" ] || fail "no Cargo.toml in $dir"
  command -v cargo > /dev/null 2>&1 || fail "cargo is required"

  scratch=$(mktemp -d) || fail "cannot make scratch dir"
  trap 'rm -rf "${scratch:?}"' EXIT INT TERM
  out="$scratch/cargo-test.log"

  # Grade a private copy. Cargo reads config from the crate's ancestor directories and from
  # $CARGO_HOME (default $HOME/.cargo). The learner can write to the cargo home, so refuse any
  # cargo config above the copy or in the cargo home, rather than letting it change what the
  # tests see (for example a rustc-wrapper or a test runner).
  work="$scratch/crate"
  cp -R "$dir" "$work" || fail "cannot copy the crate for grading"
  up="$scratch"
  while :; do
    if [ -e "$up/.cargo/config.toml" ] || [ -e "$up/.cargo/config" ]; then
      fail "cargo config found above the grading copy ($up/.cargo): not allowed"
    fi
    [ "$up" = / ] && break
    up=$(dirname "$up")
  done
  cargo_home="${CARGO_HOME:-${HOME:-/}/.cargo}"
  if [ -e "$cargo_home/config.toml" ] || [ -e "$cargo_home/config" ]; then
    fail "cargo config found in cargo home ($cargo_home): not allowed for grading"
  fi

  target_dir="${CARGO_TARGET_DIR:-}"
  if [ -z "$target_dir" ] && [ "$lab" != "/home/learner/lab" ]; then
    target_dir="$scratch/target"
  fi

  if [ -n "$suite" ]; then
    if [ -n "$target_dir" ]; then
      (
        cd "$work" || exit 1; clean_cargo_env
        CARGO_TARGET_DIR="$target_dir" nice -n 10 cargo test -j 8 --test "$suite" --offline
      ) > "$out" 2>&1
      rc=$?
    else
      (
        cd "$work" || exit 1; clean_cargo_env
        nice -n 10 cargo test -j 8 --test "$suite" --offline
      ) > "$out" 2>&1
      rc=$?
    fi
  else
    if [ -n "$target_dir" ]; then
      (
        cd "$work" || exit 1; clean_cargo_env
        CARGO_TARGET_DIR="$target_dir" nice -n 10 cargo test -j 8 --offline
      ) > "$out" 2>&1
      rc=$?
    else
      (
        cd "$work" || exit 1; clean_cargo_env
        nice -n 10 cargo test -j 8 --offline
      ) > "$out" 2>&1
      rc=$?
    fi
  fi

  passed=$(awk '/^test result: ok\./ { s += $4 } END { print s + 0 }' "$out")
  failed=$(awk '/^test result:/ { s += $6 } END { print s + 0 }' "$out")
  if [ "$rc" -ne 0 ]; then
    cat "$out" >&2
    if [ "$failed" -gt 0 ]; then
      fail "$failed test(s) failed"
    fi
    fail "cargo test --offline failed (rc=$rc)"
  fi
  if [ "$failed" -ne 0 ]; then
    cat "$out" >&2
    fail "$failed test(s) failed"
  fi
  if [ "$passed" -lt "$MIN_TESTS" ]; then
    cat "$out" >&2
    fail "anti-vacuity: expected at least $MIN_TESTS passing tests, got $passed"
  fi
  # cargo ran the crate's own code (build.rs, config, the test binary): re-check the pins of
  # the copy that was compiled after it ran, so a rewrite during the run cannot reach LAB OK.
  if [ -n "$suite" ]; then
    verify_pins "$work"
  fi

  echo "LAB OK: slugify lab passed ($passed/$MIN_TESTS tests green: 5 unit + 3 contract)"
}

# verify_pins: the grading pins. Cargo.toml and the test file must match their digests,
# and nothing may run code or change cargo's configuration before the tests do:
# build.rs (a build script runs before the test binary and could rewrite it) and .cargo/
# (cargo reads its config from there) are refused here. verify_and_run_tests also refuses cargo
# config above the grading copy and in the cargo home, drops the compiler-wrapper and rustc-flag
# environment variables for the cargo run, and runs these pins again after cargo has run.
verify_pins() {
  dir="$1"
  [ -f "$dir/Cargo.toml" ] || fail "no Cargo.toml in $dir"
  [ -f "$dir/$TEST_REL" ] || fail "grading tests modified: missing $TEST_REL in $dir"

  actual_cargo_sha=$(file_sha256 "$dir/Cargo.toml")
  if [ "$actual_cargo_sha" != "$CARGO_TOML_SHA256" ]; then
    fail "grading manifest modified: Cargo.toml sha256 mismatch (edit only src/lib.rs)"
  fi

  actual_tests_sha=$(file_sha256 "$dir/$TEST_REL")
  if [ "$actual_tests_sha" != "$TESTS_SHA256" ]; then
    fail "grading tests modified: $TEST_REL sha256 mismatch (edit only src/lib.rs)"
  fi

  [ ! -e "$dir/build.rs" ] || fail "grading build script present: build.rs is not allowed (edit only src/lib.rs)"
  [ ! -e "$dir/.cargo" ] || fail "grading cargo config present: .cargo/ is not allowed (edit only src/lib.rs)"
}

grade_submission() {
  dir="$1"
  verify_pins "$dir"
  verify_and_run_tests "$dir" "$TEST_TARGET"
}

if [ "${1:-}" = "--self-test" ]; then
  echo "SELF-TEST: C2 lab/check.sh"
  [ -d "$lab/starter" ] || fail "self-test: missing $lab/starter"
  [ -d "$lab/solution" ] || fail "self-test: missing $lab/solution (run --self-test from a repo checkout)"

  st_scratch=$(mktemp -d) || fail "self-test: cannot make temp dir"
  trap 'rm -rf "${st_scratch:?}"' EXIT INT TERM
  base_target="${CARGO_TARGET_DIR:-}"

  # 1. Starter must compile and fail with real test failures (not a compile error).
  if [ -n "$base_target" ]; then
    (CARGO_TARGET_DIR="${base_target}-starter" grade_submission "$lab/starter") > "$st_scratch/starter.log" 2>&1
    rc=$?
    rm -rf "${base_target}-starter"
  else
    (grade_submission "$lab/starter") > "$st_scratch/starter.log" 2>&1
    rc=$?
  fi
  [ "$rc" -ne 0 ] || fail "self-test: starter unexpectedly passed"
  case $(cat "$st_scratch/starter.log") in
    *"test result: FAILED."*"test(s) failed"*) ;;
    *) cat "$st_scratch/starter.log" >&2; fail "self-test: starter did not fail with test failures" ;;
  esac
  echo "  PASS starter compiles and fails planted tests (expected)"

  # 2. Reference solution must pass 100%.
  if [ -n "$base_target" ]; then
    (CARGO_TARGET_DIR="${base_target}-solution" grade_submission "$lab/solution") > "$st_scratch/solution.log" 2>&1
    rc=$?
    rm -rf "${base_target}-solution"
  else
    (grade_submission "$lab/solution") > "$st_scratch/solution.log" 2>&1
    rc=$?
  fi
  if [ "$rc" -ne 0 ]; then
    cat "$st_scratch/solution.log" >&2
    fail "self-test: solution failed"
  fi
  case $(cat "$st_scratch/solution.log") in
    *"LAB OK:"*) ;;
    *) cat "$st_scratch/solution.log" >&2; fail "self-test: solution did not print LAB OK" ;;
  esac
  echo "  PASS solution passes"

  # 2b. A compiler wrapper or rustc flags in the caller's environment must not reach cargo:
  # /bin/false as RUSTC_WRAPPER would fail every compile if it were inherited.
  if [ -n "$base_target" ]; then
    (RUSTC_WRAPPER=/bin/false RUSTFLAGS="--cfg lab_env_probe" CARGO_TARGET_DIR="${base_target}-solution" grade_submission "$lab/solution") > "$st_scratch/env.log" 2>&1
    rc=$?
    rm -rf "${base_target}-solution"
  else
    (RUSTC_WRAPPER=/bin/false RUSTFLAGS="--cfg lab_env_probe" grade_submission "$lab/solution") > "$st_scratch/env.log" 2>&1
    rc=$?
  fi
  if [ "$rc" -ne 0 ]; then
    cat "$st_scratch/env.log" >&2
    fail "self-test: solution failed with RUSTC_WRAPPER and RUSTFLAGS set in the environment"
  fi
  echo "  PASS RUSTC_WRAPPER and RUSTFLAGS in the environment do not reach cargo"

  # 3. Weakening or replacing tests/slugify.rs must be rejected before grading.
  cp -R "$lab/solution" "$st_scratch/tampered" || fail "self-test: cannot copy solution"
  printf '#[test]\nfn trivial() { assert!(true); }\n' > "$st_scratch/tampered/$TEST_REL"
  (grade_submission "$st_scratch/tampered") > "$st_scratch/tampered.log" 2>&1
  rc=$?
  [ "$rc" -ne 0 ] || fail "self-test: tampered tests unexpectedly passed"
  case $(cat "$st_scratch/tampered.log") in
    *"grading tests modified"*) ;;
    *) cat "$st_scratch/tampered.log" >&2; fail "self-test: tampered tests failed for unexpected reason" ;;
  esac
  echo "  PASS tampered grading tests rejected"

  # 3b. A build script or a cargo config directory must be refused before cargo runs.
  for extra in build.rs .cargo; do
    rm -rf "${st_scratch:?}/extra"
    cp -R "$lab/solution" "$st_scratch/extra" || fail "self-test: cannot copy solution"
    if [ "$extra" = build.rs ]; then
      printf 'fn main() {}\n' > "$st_scratch/extra/build.rs"
    else
      mkdir -p "$st_scratch/extra/.cargo"
      printf '[build]\nrustflags = []\n' > "$st_scratch/extra/.cargo/config.toml"
    fi
    (grade_submission "$st_scratch/extra") > "$st_scratch/extra.log" 2>&1
    rc=$?
    [ "$rc" -ne 0 ] || fail "self-test: $extra unexpectedly passed"
    case $(cat "$st_scratch/extra.log") in
      *"grading "*"not allowed"*) ;;
      *) cat "$st_scratch/extra.log" >&2; fail "self-test: $extra rejected for unexpected reason" ;;
    esac
    echo "  PASS $extra rejected before cargo runs"
  done

  # 3c. Cargo config in the cargo home, or in a directory above the grading copy, must be refused
  # before cargo runs (the learner can write to the cargo home).
  mkdir -p "$st_scratch/home-cfg" "$st_scratch/up-cfg/.cargo" || fail "self-test: cannot make config fixtures"
  printf '[build]\nrustflags = []\n' > "$st_scratch/home-cfg/config.toml"
  printf '[build]\nrustflags = []\n' > "$st_scratch/up-cfg/.cargo/config.toml"
  (CARGO_HOME="$st_scratch/home-cfg" grade_submission "$lab/solution") > "$st_scratch/home-cfg.log" 2>&1
  rc=$?
  [ "$rc" -ne 0 ] || fail "self-test: a config in the cargo home unexpectedly passed"
  case $(cat "$st_scratch/home-cfg.log") in
    *"cargo config found in cargo home"*) ;;
    *) cat "$st_scratch/home-cfg.log" >&2; fail "self-test: a config in the cargo home rejected for unexpected reason" ;;
  esac
  echo "  PASS cargo config in the cargo home rejected before cargo runs"
  (TMPDIR="$st_scratch/up-cfg" grade_submission "$lab/solution") > "$st_scratch/up-cfg.log" 2>&1
  rc=$?
  [ "$rc" -ne 0 ] || fail "self-test: a config above the grading copy unexpectedly passed"
  case $(cat "$st_scratch/up-cfg.log") in
    *"cargo config found above the grading copy"*) ;;
    *) cat "$st_scratch/up-cfg.log" >&2; fail "self-test: a config above the grading copy rejected for unexpected reason" ;;
  esac
  echo "  PASS cargo config above the grading copy rejected before cargo runs"

  # 4. Genuine 0-test crate must trigger the anti-vacuity guard.
  vac="$st_scratch/vacuous"
  mkdir -p "$vac/src"
  cat > "$vac/Cargo.toml" << 'EOF'
[package]
name = "vacuous-lab"
version = "0.1.0"
edition = "2021"
EOF
  printf 'pub fn noop() {}\n' > "$vac/src/lib.rs"
  if [ -n "$base_target" ]; then
    (CARGO_TARGET_DIR="${base_target}-vacuous" verify_and_run_tests "$vac" "") > "$st_scratch/vacuous.log" 2>&1
    rc=$?
    rm -rf "${base_target}-vacuous"
  else
    (verify_and_run_tests "$vac" "") > "$st_scratch/vacuous.log" 2>&1
    rc=$?
  fi
  [ "$rc" -ne 0 ] || fail "self-test: vacuous 0-test crate unexpectedly passed"
  case $(cat "$st_scratch/vacuous.log") in
    *"anti-vacuity: expected at least $MIN_TESTS passing tests, got 0"*) ;;
    *) cat "$st_scratch/vacuous.log" >&2; fail "self-test: 0-test crate did not hit anti-vacuity guard" ;;
  esac
  echo "  PASS anti-vacuity fails on 0-test crate"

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

grade_submission "$target"
