#!/usr/bin/env bash
# Local check with the real game file, never run in CI: both patchers must create exactly the same,
# known 3DFX.EXE. It works on a copy in a temporary folder; your file is only read.
# Usage: scripts/verify-local.sh /path/to/VOODO2C.EXE
# Needs build/PATCH3D.EXE (./build.sh) and dosbox (or DOSBOX=/path/to/dosbox).
set -euo pipefail
original="$(realpath "${1:?usage: $0 /path/to/VOODO2C.EXE}")"
cd "$(dirname "$0")/.."
wanted="$(awk '$1 == "output" { print $4 }' patch/carma3dfx.txt)"
source_sha="$(awk '$1 == "source" { print $4 }' patch/carma3dfx.txt)"
[[ -f build/PATCH3D.EXE ]] || { echo "error: build/PATCH3D.EXE is missing. Run ./build.sh" >&2; exit 1; }

work="$(mktemp -d)"
trap 'rm -rf "$work"' EXIT
mkdir "$work/py" "$work/dos" "$work/tool"
cp "$original" "$work/py/VOODO2C.EXE"
cp "$original" "$work/dos/VOODO2C.EXE"
cp build/PATCH3D.EXE "$work/tool/"

(cd "$work/py" && python3 "$OLDPWD/python/patch3d.py")

cat > "$work/dosbox.conf" <<CONF
[cpu]
core=dynamic
cycles=max
[autoexec]
mount d $work/tool
mount c $work/dos -freesize 100
c:
d:\\PATCH3D.EXE <NUL >D:\\OUT.TXT
exit
CONF
SDL_VIDEODRIVER=dummy SDL_AUDIODRIVER=dummy timeout 300 "${DOSBOX:-dosbox}" -conf "$work/dosbox.conf" >/dev/null 2>&1
cat "$work/tool/OUT.TXT"

bad=0
check() { # check NAME FILE SHA256
  local got
  got="$(sha256sum "$2" 2>/dev/null | cut -d' ' -f1)" || true
  if [[ "$got" == "$3" ]]; then echo "ok   $1  $got"; else echo "FAIL $1  ${got:-missing}"; bad=1; fi
}
check "PATCH3D.EXE (DOS)  " "$work/dos/3DFX.EXE" "$wanted"
check "patch3d.py         " "$work/py/3DFX.EXE" "$wanted"
check "original after DOS " "$work/dos/VOODO2C.EXE" "$source_sha"
check "original after .py " "$work/py/VOODO2C.EXE" "$source_sha"
exit "$bad"
