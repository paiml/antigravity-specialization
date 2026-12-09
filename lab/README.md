# Lab: Spec-First TDD with `slugify`

**Estimated time:** 5 minutes

## Goal

Complete the stdlib-only Rust `slugify` function in `starter/src/lib.rs` so it satisfies every rule in `starter/SPEC.md` and passes all 8 tests (5 unit tests + 3 contract tests) in `starter/tests/slugify.rs`.

## Starter Failure

Run the verification script before editing:

```sh
./check.sh
```

It fails because `starter/src/lib.rs` only ASCII-lowercases text and replaces spaces with dashes. It leaves punctuation and non-ASCII characters intact, emits repeated dashes (`--`), and fails to trim leading/trailing dashes.

## Steps

1. Read `starter/SPEC.md` and inspect the failing assertions in `starter/tests/slugify.rs` (do not edit `starter/Cargo.toml` or `starter/tests/slugify.rs`; `./check.sh` verifies their SHA-256 digests before grading).
2. Update `starter/src/lib.rs` so `slugify(text: &str) -> String`:
   - Lowercases ASCII letters (`A`–`Z` to `a`–`z`).
   - Replaces spaces with dashes.
   - Keeps only ASCII `a-z`, `0-9`, and `-`.
   - Collapses consecutive dashes (`--`) into a single dash (`-`).
   - Trims any leading or trailing dashes so the result never starts or ends with `-`.
3. Run `cd starter && cargo test --offline` to watch the red tests turn green.

## Verification

Run the lab check from the lab directory (or `sh lab/check.sh` from the repo root):

```sh
./check.sh
```

Success prints `LAB OK` with 8 passing tests (5 unit + 3 contract) and exits `0`. (Maintainers running from a full repository checkout where `lab/solution/` exists can also run `sh lab/check.sh --self-test`; the learner container intentionally omits `solution/`.)
