#!/usr/bin/env bash
# c2l2 (2.1.2) Make it pass: stage the slugify crate with the approved tests committed and dash trimming missing (red).
set -euo pipefail
here=$(cd "$(dirname "$0")" && pwd)
d=${1:?usage: setup.sh WORKDIR}
mkdir -p "$d"; cp -R "$here/stage/." "$d/"
cd "$d"; git init -q -b main; git add -A
git -c user.name=demo -c user.email=demo@example.invalid commit -q -m "red: approved tests for dash trimming" >/dev/null
