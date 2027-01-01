#!/usr/bin/env bash
# Runs the DOS patcher inside DOSBox with an invented file (the game is not needed).
# Needs Open Watcom (scripts/get-watcom.sh) and dosbox (or DOSBOX=/path/to/dosbox).
set -euo pipefail
cd "$(dirname "$0")/.."
python3 tests/make_fake.py build/test
./build.sh build/test/fake.txt build/test/TEST3D.EXE
[[ -f build/PATCH3D.EXE ]] || ./build.sh
python3 tests/test_patchers.py dos build/test/TEST3D.EXE build/PATCH3D.EXE
