#!/usr/bin/env bash
# cov.sh TRACE FILE SUFFIX: line coverage of one shell file from a bash xtrace log.
# Executable lines = non-blank, non-comment lines that are not bare keywords (fi, done, else, ;;, }, case labels).
# This is an approximation: it counts lines, not branches. Prints "FILE covered/total pct%" and the missed lines.
# The classifier is plain bash (no awk program), so every line of this file is a command that xtrace can see.
set -uo pipefail
trace="$1"
file="$2"
suffix="$3"
exec_lines=''
cont=0
nr=0
while read -r line || [ -n "$line" ]; do
  nr=$((nr + 1))
  if [ -z "$line" ]; then continue; fi
  case "$line" in '#'*) continue ;; esac
  ends=0
  case "$line" in *\\) ends=1 ;; esac
  if [ "$cont" -eq 1 ]; then cont=$ends; continue; fi
  cont=$ends
  skip=0
  case "$line" in
    fi | done | esac | else | then | do) skip=1 ;;
    fi[\ \;\<\>]* | done[\ \;\<\>]* | esac[\ \;\<\>]* | else[\ \;\<\>]* | then[\ \;\<\>]* | do[\ \;\<\>]*) skip=1 ;;
    ';;'* | '}'* | '{'* | ')'*) skip=1 ;;
    *')') [[ "${line%)}" != *[\ \(\)]* ]] && skip=1 ;;
    *'{') [[ "$line" =~ ^[A-Za-z_][A-Za-z_0-9]*\(\)\ *\{$ ]] && skip=1 ;;
  esac
  if [ "$skip" -eq 0 ]; then exec_lines="$exec_lines $nr"; fi
done <"$file"
hit=$(grep -o 'COV|[^|]*|[0-9]*|' "$trace" | awk -F'|' -v suf="/$suffix" '{ p = "/" $2; if (substr(p, length(p) - length(suf) + 1) == suf) print $3 }' | sort -n | uniq)
total=0
covered=0
missed=''
for n in $exec_lines; do
  total=$((total + 1))
  if printf '%s\n' "$hit" | grep -qx "$n"; then covered=$((covered + 1)); else missed="$missed $n"; fi
done
pct=100
[ "$total" -gt 0 ] && pct=$((covered * 100 / total))
echo "$covered $total $pct${missed:+ missed:$missed}"
