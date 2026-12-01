#!/usr/bin/env bash
# c2l3 plain-terminal run: no agent, no agy. The refactor is a hand-written reference (NOT agent output),
# checked against the same tests the approved stage carries: still green after the change.
# Refs #14
set -uo pipefail
. "$(cd "$(dirname "$0")/.." && pwd)/lib/common.sh"
banner "plain terminal, no agent, no agy"

banner "stage n-green: the approved tests are green before the refactor"
d=$(new_work green)
stage_into "$d" n-green
if run_tests "$d" >/dev/null 2>&1; then echo "green tests: green"; else echo "green tests: red (unexpected)"; LESSON_STATUS=FAILED; fi

banner "reference refactor (hand-written, NOT agent output): the same tests stay green"
r=$(new_work ref)
stage_into "$r" n-refactor
"$ROOT/scripts/verify.sh" "$r" green n-green || LESSON_STATUS=FAILED

finish
