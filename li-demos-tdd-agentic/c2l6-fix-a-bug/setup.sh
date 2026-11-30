#!/usr/bin/env bash
# c2l6 (2.1.6) Fix a bug test-first: stage the slugify crate as it was when bug report #216 came in.
set -euo pipefail
here=$(cd "$(dirname "$0")" && pwd)
d=${1:?usage: setup.sh WORKDIR}
mkdir -p "$d"; cp -R "$here/stage/." "$d/"; cp "$here/BUG-REPORT.md" "$d/"
cd "$d"; git init -q -b main; git add -A
git -c user.name=demo -c user.email=demo@example.invalid commit -q -m "slugify before bug #216" >/dev/null
