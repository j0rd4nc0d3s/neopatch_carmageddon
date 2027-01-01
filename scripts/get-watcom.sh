#!/usr/bin/env bash
# Downloads Open Watcom 1.9 (fixed version, checked SHA-256) and unpacks what build.sh needs.
# Usage: scripts/get-watcom.sh [FOLDER]      default: build/watcom
set -euo pipefail
cd "$(dirname "$0")/.."

url="https://github.com/open-watcom/open-watcom-1.9/releases/download/ow1.9/open-watcom-c-linux-1.9"
sha="f7484be27eb70028010303fc16bb2acc5a785679567a568b940c28190ddbf3f3"
dir="${1:-build/watcom}"

if [[ -e "$dir/binl/wcc" ]]; then
  echo "Open Watcom is already in $dir"
  exit 0
fi
file="$(mktemp)"
trap 'rm -f "$file"' EXIT
curl -fsSL --proto '=https' --retry 3 -o "$file" "$url"
echo "$sha  $file" | sha256sum -c --quiet -
mkdir -p "$dir"
# The installer is a self-extracting zip: it is unpacked, never run.
unzip -q -o "$file" 'binl/*' 'h/*' 'lib286/*' license.txt -d "$dir" 2>/dev/null || [[ $? -eq 1 ]]
chmod +x "$dir"/binl/*
[[ -x "$dir/binl/wcc" && -x "$dir/binl/wlink" ]] || { echo "error: unexpected installer contents" >&2; exit 1; }
echo "Open Watcom 1.9 is in $dir"
