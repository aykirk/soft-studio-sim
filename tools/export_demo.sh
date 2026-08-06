#!/usr/bin/env bash
# Export Studio Cashflow Demo builds (Windows + macOS).
# Usage: bash tools/export_demo.sh
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
GODOT="${GODOT:-/tmp/Godot.app/Contents/MacOS/Godot}"
OUT="$ROOT/build/demo"
mkdir -p "$OUT"

if [[ ! -x "$GODOT" ]]; then
  echo "Godot not found at $GODOT — set GODOT=/path/to/Godot"
  exit 1
fi

VER="$("$GODOT" --version | head -1 | tr -d '\r')"
# 4.3.stable.official.... → 4.3.stable
CASE_VER="$(echo "$VER" | awk -F. '{print $1"."$2".stable"}')"
TPL_DIR="$HOME/Library/Application Support/Godot/export_templates"
if [[ ! -d "$TPL_DIR/$CASE_VER" ]]; then
  echo "Missing export templates for $CASE_VER (engine: $VER)"
  echo "Download from Godot releases, or: Editor → Manage Export Templates"
  exit 1
fi

echo "Exporting with $GODOT ($VER) templates=$CASE_VER"
"$GODOT" --headless --path "$ROOT/game" --export-release "Demo Windows" "$OUT/StudioCashflow_Demo.exe"
"$GODOT" --headless --path "$ROOT/game" --export-release "Demo macOS" "$OUT/StudioCashflow_Demo.zip"
ls -lh "$OUT"
echo "Done → $OUT"
