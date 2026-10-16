#!/usr/bin/env bash
# Turns the raw captures in build/screenshots/ (from app-store-screenshots.sh, or
# downloaded from the live listing) into captioned App Store frames, 1284x2778,
# in upload order, in build/store-frames/. Headless Chrome renders
# scripts/store-frames/frame.html once per frame; "|" in a headline is a line break.
# Captions only claim what docs/marketing-assets.md lists as facts; no names in
# headlines (publicity rights), no prices (Guideline 2.3.7).
set -euo pipefail
cd "$(dirname "$0")/.."
src="$PWD/build/screenshots"
out="$PWD/build/store-frames"
chrome="/Applications/Google Chrome.app/Contents/MacOS/Google Chrome"
mkdir -p "$out"

frames=(
  "1|3-detail-bob-iger.png|Up at 04:15.|In bed by 22:00.|One tap sets their wake time as your alarm."
  "2|2-list.png|Pick whose morning|to borrow.|10 founders and leaders, from 04:15 to 08:00."
  "3|4-detail-jeff-bezos.png|Nobody here sleeps|under 6 hours.|See the bedtime behind every wake time."
  "4|1-onboarding.png|No ads. No account.|No tracking.|Rings through silent mode and Focus."
)

urlencode() { python3 -c 'import sys, urllib.parse; print(urllib.parse.quote(sys.argv[1]))' "$1"; }

for f in "${frames[@]}"; do
  IFS='|' read -r n img h1 h2 sub <<<"$f"
  [ -f "$src/$img" ] || { echo "missing $src/$img" >&2; exit 1; }
  url="file://$PWD/scripts/store-frames/frame.html?img=$(urlencode "file://$src/$img")&h=$(urlencode "$h1|$h2")&s=$(urlencode "$sub")"
  png="$out/$n.png"
  "$chrome" --headless=new --disable-gpu --hide-scrollbars --force-device-scale-factor=1 \
    --allow-file-access-from-files --virtual-time-budget=3000 \
    --window-size=1284,2778 --screenshot="$png" "$url" >/dev/null 2>&1
  # App Store Connect rejects alpha channels.
  [ "$(sips -g hasAlpha "$png" | awk '/hasAlpha/ {print $2}')" = "no" ] || { echo "$png has alpha" >&2; exit 1; }
  sips -g pixelWidth -g pixelHeight "$png" | awk -v p="$png" '/pixelWidth/ {w=$2} /pixelHeight/ {h=$2} END {print p, w "x" h; if (w != 1284 || h != 2778) exit 1}'
done
