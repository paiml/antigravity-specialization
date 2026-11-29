#!/usr/bin/env bash
# contract-test.sh DIR CONTRACT_YAML: turn the cases in a small YAML contract into test lines and run them.
set -uo pipefail
dir="$1"
contract="$2"
cases="$dir/.contract-cases.txt"
max=''
inp=''
while IFS= read -r line; do
  case "$line" in
    '    max: '*) max="${line#'    max: '}" ;;
    '    in: "'*) inp="${line#'    in: "'}"; inp="${inp%\"}" ;;
    '    out: "'*) out="${line#'    out: "'}"; out="${out%\"}"; printf '%s|%s|%s\n' "${max:--}" "$inp" "$out"; max='' ;;
  esac
done <"$contract" >"$cases"
echo "contract-test: $(grep -c . "$cases") cases from $(basename "$contract")"
CASES="$cases" bash "$dir/tests/run.sh"
