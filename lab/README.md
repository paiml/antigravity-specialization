# Lab: Spec-First TDD with `slugify`

**Estimated time:** 5 minutes

## Goal

Complete the stdlib-only Rust `slugify` function in `starter/src/lib.rs` so it satisfies every rule in `starter/SPEC.md` and passes all contract and idempotence tests in `starter/tests/slugify.rs`.

## Starter Failure

Run the verification script before editing:

```sh
./check.sh
```

It fails because `starter/src/lib.rs` only lowercases text and replaces spaces with dashes. It leaves punctuation intact, emits repeated dashes (`--`), and fails to trim leading/trailing dashes.

## Steps

1. Read `starter/SPEC.md` and inspect the failing assertions in `starter/tests/slugify.rs`.
2. Update `starter/src/lib.rs` so `slugify(text: &str) -> String`:
   - Lowercases ASCII text.
   - Replaces spaces with dashes.
   - Keeps only `a-z`, `0-9`, and `-`.
   - Collapses consecutive dashes (`--`) into a single dash (`-`).
   - Trims any leading or trailing dashes so the result never starts or ends with `-`.
3. Run `cd starter && cargo test --offline` to watch the red tests turn green.

## Verification

Run the lab check from the lab directory (or `sh lab/check.sh` from the repo root):

```sh
./check.sh
```

Success prints `LAB OK` with 8 passing contract tests and exits `0`.
