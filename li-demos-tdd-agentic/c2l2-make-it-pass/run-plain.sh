#!/usr/bin/env bash
# c2l2 plain-terminal run: no agent, no agy. The approved tests are red on the stub; a hand-written
# solution is then checked against those same tests. The reference is labelled as NOT agent output.
# Refs #14
set -uo pipefail
. "$(cd "$(dirname "$0")/.." && pwd)/lib/common.sh"
banner "plain terminal, no agent, no agy"

banner "stage n-red: the approved tests are red"
d=$(new_work red)
stage_into "$d" n-red
if run_tests "$d" >/dev/null 2>&1; then echo "red tests: green (unexpected)"; LESSON_STATUS=FAILED; else echo "red tests: red"; fi

banner "reference solution (hand-written, NOT agent output): the same tests go green"
r=$(new_work ref)
stage_into "$r" n-green
"$ROOT/scripts/verify.sh" "$r" green n-red || LESSON_STATUS=FAILED

finish
