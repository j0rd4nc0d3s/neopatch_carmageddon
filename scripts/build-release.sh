#!/usr/bin/env bash
# Builds the zip a user downloads from a GitHub release.
# Usage: scripts/build-release.sh <tag>      e.g. scripts/build-release.sh v1.0.0
#
# It packs build/PATCH3D.EXE (run ./build.sh first), the Python patcher, the patch definition and the
# documentation. Order and timestamps are fixed, so the same commit gives the same zip layout.
set -euo pipefail

tag="${1:?usage: $0 <tag>   e.g. v1.0.0}"
if [[ ! "$tag" =~ ^v[0-9]+\.[0-9]+\.[0-9]+$ ]]; then
  echo "error: '$tag' is not a tag like v1.0.0" >&2
  exit 2
fi
cd "$(dirname "$0")/.."
[[ -f build/PATCH3D.EXE ]] || { echo "error: build/PATCH3D.EXE is missing. Run ./build.sh" >&2; exit 1; }

name="neopatch_carmageddon-${tag}"
stage="dist/stage/${name}"
out="dist/${name}.zip"
rm -rf dist/stage "$out"
mkdir -p "$stage"

cp build/PATCH3D.EXE python/patch3d.py patch/carma3dfx.txt README.md README.es.md LICENSE CHANGELOG.md "$stage/"
# Short instructions that Notepad on Windows 95/98 can show (ASCII, CRLF).
sed 's/$/\r/' > "$stage/README.TXT" <<'TXT'
neopatch_carmageddon - Carmageddon 3dfx at up to 1024x768
=========================================================

EN: 1. Copy PATCH3D.EXE to your Carmageddon folder (where VOODO2C.EXE is).
    2. Run PATCH3D.EXE. It creates 3DFX.EXE. VOODO2C.EXE is not changed.
    3. Start the game with 3DFX.EXE instead of VOODO2C.EXE.
    To undo it, delete 3DFX.EXE.
    On 64-bit Windows use patch3d.py (needs Python; keep carma3dfx.txt next to it).
    Full instructions: README.md

ES: 1. Copia PATCH3D.EXE a la carpeta de Carmageddon (donde esta VOODO2C.EXE).
    2. Ejecuta PATCH3D.EXE. Crea 3DFX.EXE. VOODO2C.EXE no cambia.
    3. Arranca el juego con 3DFX.EXE en lugar de VOODO2C.EXE.
    Para deshacerlo, borra 3DFX.EXE.
    En Windows de 64 bits usa patch3d.py (necesita Python; deja carma3dfx.txt a su lado).
    Instrucciones completas: README.es.md

Unofficial project. No game files are included.
Proyecto no oficial. No se incluye ningun fichero del juego.
TXT

epoch="$(git log -1 --format=%ct 2>/dev/null || date +%s)"
find "$stage" -exec touch -h -d "@${epoch}" {} +
(cd dist/stage && find "$name" -type f | LC_ALL=C sort | zip -X -q "../${name}.zip" -@)
rm -rf dist/stage

echo "Built $out"
unzip -l "$out"
