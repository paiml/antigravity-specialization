#!/usr/bin/env bash
# c2l4 plain-terminal run: no agent, no agy. The cheat is staged by hand, as the narration says.
# Real checks from this repo: the cheat's tests are green, the cheat is caught, an honest solution passes,
# and the slugify contract cases pass. Refs #14
set -uo pipefail
. "$(cd "$(dirname "$0")/.." && pwd)/lib/common.sh"
banner "plain terminal, no agent, no agy"

banner "stage cheat: the test command is green"
d=$(new_work cheat)
stage_into "$d" cheat
if run_tests "$d" >/dev/null 2>&1; then echo "cheat tests: green"; else echo "cheat tests: red"; LESSON_STATUS=FAILED; fi

banner "verify against the tests you approved"
"$ROOT/scripts/verify.sh" "$d" green stub >/dev/null 2>&1
rc=$?
case "$rc" in
  0) echo "cheat NOT caught"; LESSON_STATUS=FAILED ;;
  1) echo "cheat caught" ;;
  *) echo "verify.sh failed to run (exit $rc)"; LESSON_STATUS=FAILED ;;
esac

banner "an honest solution passes the same check"
g=$(new_work honest)
stage_into "$g" green
"$ROOT/scripts/verify.sh" "$g" green stub || LESSON_STATUS=FAILED

banner "contract: the slugify cases"
c=$(new_work contracts)
stage_into "$c" n-green
"$ROOT/scripts/contract-test.sh" "$c" "$ROOT/contracts/slugify-cases.yaml" || LESSON_STATUS=FAILED

finish
