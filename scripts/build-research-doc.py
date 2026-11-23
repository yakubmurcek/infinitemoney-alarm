#!/usr/bin/env python3
"""Builds docs/research-onboarding-paywall-2026-11.md from docs/research/1.1/:
the decisions file first, then each appendix with its headings pushed one level down."""
import pathlib, re
root = pathlib.Path(__file__).resolve().parent.parent
src = root / "docs/research/1.1"
parts = [src / "00-decisions.md"]
appendix = [("A", "A-apps-alarm-sleep.md"), ("B", "B-apps-habit-quiz.md"), ("C", "C-videos-reports.md")]
out = [parts[0].read_text().rstrip(), ""]
for letter, name in appendix:
    text = (src / name).read_text()
    lines = text.splitlines()
    title = re.sub(r"^#\s*", "", lines[0])
    out += ["", "---", "", f"# Appendix {letter}: {title}", ""]
    for line in lines[1:]:
        out.append("#" + line if line.startswith("#") else line)
(root / "docs/research-onboarding-paywall-2026-11.md").write_text("\n".join(out) + "\n")
print("ok", sum(1 for _ in out), "lines")
