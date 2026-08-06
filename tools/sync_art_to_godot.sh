#!/usr/bin/env bash
# Regenerate placeholders and copy into Godot assets.
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
cd "$ROOT"
if [[ -x .venv/bin/python ]]; then
  PY=.venv/bin/python
else
  PY=python3
fi
"$PY" tools/gen_pixel_art.py
mkdir -p game/assets/{ui,chars,clients,scene}
cp -f art/export/ui/* game/assets/ui/
cp -f art/export/chars/* game/assets/chars/
cp -f art/export/clients/* game/assets/clients/
cp -f art/export/scene/sc_office.png game/assets/scene/
mkdir -p game/assets/events game/assets/props game/assets/achievements
cp -f art/export/events/* game/assets/events/ 2>/dev/null || true
cp -f art/export/props/* game/assets/props/ 2>/dev/null || true
cp -f art/export/achievements/* game/assets/achievements/ 2>/dev/null || true
cp -f art/export/scene/*.png game/assets/scene/ 2>/dev/null || true
# skip x4 previews in godot
rm -f game/assets/scene/*_x4.png 2>/dev/null || true
echo "Synced art/export → game/assets"
