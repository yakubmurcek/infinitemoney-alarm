#!/usr/bin/env bash
# Exports the screenshots of an .xcresult into a folder, named by test step.
#   scripts/export-shots.sh build/x.xcresult build/harness/x
set -euo pipefail
r="$1"; out="$2"; mkdir -p "$out"
xcrun xcresulttool export attachments --path "$r" --output-path "$out/raw" >/dev/null
python3 - "$out" <<'PY'
import json, pathlib, shutil, sys
out = pathlib.Path(sys.argv[1]); raw = out / "raw"
for test in json.loads((raw / "manifest.json").read_text()):
    for a in test["attachments"]:
        name = a["suggestedHumanReadableName"].rsplit("_0_", 1)[0]
        src = raw / a["exportedFileName"]
        shutil.copy(src, out / (name + src.suffix))
shutil.rmtree(raw)
PY
