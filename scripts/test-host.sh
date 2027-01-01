#!/usr/bin/env bash
# Tests that need neither the game nor Open Watcom: the Python patcher, the C source built with gcc
# (with sanitizers), the SHA-256 code, and that src/newcode.s is what the patch definition contains.
set -euo pipefail
cd "$(dirname "$0")/.."
work="$(mktemp -d)"
trap 'rm -rf "$work"' EXIT

python3 tests/test_newcode.py

python3 tests/make_fake.py "$work/fake"
python3 tools/gen_header.py "$work/fake/fake.txt" "$work/patchdef.h"
echo '#define VERSION "test"' >> "$work/patchdef.h"
sanitizers="-fsanitize=address,undefined"
flags=(-std=gnu99 -O1 -g -Wall -Wextra -Werror "$sanitizers" -fno-sanitize-recover=all -Isrc "-I$work")
gcc "${flags[@]}" -o "$work/sha256_test" tests/sha256_test.c src/sha256.c
"$work/sha256_test"
gcc "${flags[@]}" -o "$work/patch3d" src/patch3d.c src/sha256.c

python3 tests/test_patchers.py host "$work/patch3d"
python3 tests/test_patchers.py python
