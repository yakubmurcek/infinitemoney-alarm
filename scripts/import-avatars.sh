#!/usr/bin/env bash
# Imports generated portraits into the asset catalog.
#
# Usage: scripts/import-avatars.sh <dir>
#
# <dir> holds one square PNG per person, named after its `id` in
# App/people.json (bob_iger.png, jeff_bezos.png, ...). Each one is downscaled to
# 384 px (the 92 pt detail avatar at @3x, with headroom) and written as
# App/Assets.xcassets/Avatars/avatar_<id>.imageset, replacing any earlier one.
# Files whose name matches no id are reported and skipped.
set -euo pipefail

src="${1:?usage: $0 <dir-with-<id>.png-files>}"
root="$(cd "$(dirname "$0")/.." && pwd)"
dest="$root/App/Assets.xcassets/Avatars"
ids="$(python3 -c 'import json,sys; print("\n".join(p["id"] for p in json.load(open(sys.argv[1]))))' "$root/App/people.json")"

shopt -s nullglob
imported=0
for png in "$src"/*.png; do
  id="$(basename "$png" .png)"
  if ! grep -qx "$id" <<<"$ids"; then
    echo "skip: $id.png matches no id in people.json" >&2
    continue
  fi
  set_dir="$dest/avatar_$id.imageset"
  rm -rf "$set_dir"
  mkdir -p "$set_dir"
  sips -s format png -Z 384 "$png" --out "$set_dir/avatar_$id.png" >/dev/null
  cat > "$set_dir/Contents.json" <<JSON
{
  "images" : [
    {
      "filename" : "avatar_$id.png",
      "idiom" : "universal"
    }
  ],
  "info" : {
    "author" : "xcode",
    "version" : 1
  }
}
JSON
  echo "imported: $id"
  imported=$((imported + 1))
done
echo "$imported avatar(s) imported into $dest"
