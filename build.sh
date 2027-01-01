#!/usr/bin/env bash
# Builds the DOS patcher with Open Watcom 1.9: build/PATCH3D.EXE
# Usage: ./build.sh [DEFINITION OUTPUT.EXE]
#   WATCOM=/path/to/watcom   folder of Open Watcom (scripts/get-watcom.sh downloads it to build/watcom)
# It is a 32-bit Linux program: the kernel must be able to run those (a normal Ubuntu can).
set -euo pipefail
here="$(cd "$(dirname "$0")" && pwd)"
definition="$(realpath "${1:-$here/patch/carma3dfx.txt}")"
out="$(realpath -m "${2:-$here/build/PATCH3D.EXE}")"
export WATCOM="${WATCOM:-$here/build/watcom}"
export PATH="$WATCOM/binl:$PATH" INCLUDE="$WATCOM/h"
version="$(sed -n 's/^## \[\([0-9][0-9.]*\)\].*/\1/p' "$here/CHANGELOG.md" | head -n 1)"

command -v wcc >/dev/null || { echo "error: Open Watcom not found. Run scripts/get-watcom.sh" >&2; exit 1; }
work="$(mktemp -d)"
trap 'rm -rf "$work"' EXIT
cp "$here"/src/*.c "$here"/src/*.h "$work/"
python3 "$here/tools/gen_header.py" "$definition" "$work/patchdef.h"
printf '#define VERSION "%s"\n' "${version:?no version in CHANGELOG.md}" >> "$work/patchdef.h"

cd "$work"
# 8086 code, small memory model, all warnings, warnings are errors
for file in patch3d sha256; do
  wcc -zq -bt=dos -ms -0 -os -wx -we -fo="$file.obj" "$file.c"
done
wlink option quiet, map, stack=4096 system dos name PATCH3D.EXE file patch3d.obj, sha256.obj
mkdir -p "$(dirname "$out")"
cp PATCH3D.EXE "$out"
echo "Built $out ($(stat -c %s "$out") bytes)"
