#!/usr/bin/env bash
# c2l2 (2.1.2) Make it pass: stage the slugify crate into a fresh git repo with the approved tests committed and dash trimming missing (red).
set -euo pipefail
here=$(cd "$(dirname "$0")" && pwd)
d=${1:?usage: setup.sh WORKDIR}
# WORKDIR is removed only if an earlier run of this script made it (marker inside .git, so git never shows it).
# An absent or empty WORKDIR is used as is; anything else is refused.
marker=.git/c2l2-setup-marker
refuse() { printf 'setup.sh: refusing WORKDIR %s: %s\n' "$d" "$1" >&2; exit 2; }
while [[ "$d" == ?*/ ]]; do d=${d%/}; done
if [[ -L "$d" ]]; then refuse "it is a symlink"; fi
if [[ -e "$d" ]]; then
  if [[ ! -d "$d" ]]; then refuse "not a directory"; fi
  if [[ -f "$d/$marker" ]]; then
    rm -rf -- "$d"
  else
    entries=$(ls -A -- "$d") || refuse "cannot list it"
    if [[ -n "$entries" ]]; then refuse "not empty and not created by setup.sh"; fi
  fi
fi
mkdir -p -- "$d"
git -C "$d" init -q -b main
: > "$d/$marker"
cp -R -- "$here/stage/." "$d/"
git -C "$d" add -A
git -C "$d" -c user.name=demo -c user.email=demo@example.invalid commit -q -m "red: approved tests for dash trimming" >/dev/null
