#!/usr/bin/env bash
# Turns the raw captures in build/screenshots/ (from app-store-screenshots.sh, or
# downloaded from the live listing) into the five App Store frames, 1284x2778, in
# upload order, in build/store-frames/. Headless Chrome renders
# scripts/store-frames/sunrise.html once as a 6420x2778 strip, then it is cut into
# five frames so the sky, the dial arc and the tilted phones run across the seams.
# Captions only claim what docs/marketing-assets.md lists as facts; no names in
# headlines (publicity rights), no prices (Guideline 2.3.7).
# Also renders the icon mock (scripts/store-frames/icon.html) to build/store-frames/icon.png.
set -euo pipefail
cd "$(dirname "$0")/.."
src="$PWD/build/screenshots"
out="$PWD/build/store-frames"
chrome="/Applications/Google Chrome.app/Contents/MacOS/Google Chrome"
mkdir -p "$out"

for img in 2-list.png 3-detail-bob-iger.png 4-detail-jeff-bezos.png; do
  [ -f "$src/$img" ] || { echo "missing $src/$img" >&2; exit 1; }
done

render() { # render <url> <w> <h> <png>
  "$chrome" --headless=new --disable-gpu --hide-scrollbars --force-device-scale-factor=1 \
    --allow-file-access-from-files --virtual-time-budget=4000 \
    --window-size="$2,$3" --screenshot="$4" "$1" >/dev/null 2>&1
}

strip="$out/strip.png"
render "file://$PWD/scripts/store-frames/sunrise.html?a=file://$src/2-list.png&b=file://$src/3-detail-bob-iger.png&c=file://$src/4-detail-jeff-bezos.png" 6420 2778 "$strip"
render "file://$PWD/scripts/store-frames/icon.html?v=arc" 1024 1024 "$out/icon.png"

# Cut the strip and drop alpha (App Store Connect rejects it).
python3 -I - "$strip" "$out" <<'PY'
import sys
from PIL import Image
strip, out = sys.argv[1], sys.argv[2]
im = Image.open(strip).convert("RGB")
assert im.size == (6420, 2778), im.size
for i in range(5):
    im.crop((i * 1284, 0, (i + 1) * 1284, 2778)).save(f"{out}/{i + 1}.png")
Image.open(f"{out}/icon.png").convert("RGB").save(f"{out}/icon.png")
PY
rm -f "$strip"

for png in "$out"/[1-5].png "$out/icon.png"; do
  [ "$(sips -g hasAlpha "$png" | awk '/hasAlpha/ {print $2}')" = "no" ] || { echo "$png has alpha" >&2; exit 1; }
  sips -g pixelWidth -g pixelHeight "$png" | awk -v p="$png" '/pixelWidth/ {w=$2} /pixelHeight/ {h=$2} END {print p, w "x" h}'
done
