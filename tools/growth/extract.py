#!/usr/bin/env python3
"""Turn candidate posts into structured records (tools/growth/schema.md) with headless Claude.

  extract.py CANDIDATES.jsonl OUT.jsonl [--batch 10] [--model sonnet] [--limit N]

Resumes: posts whose id is already in OUT are skipped. Runs where the `claude` CLI is logged in
(the research box, `$GROWTH_HOST`). A batch that fails or returns bad JSON is logged and skipped;
rerun to retry it.
"""
import argparse
import json
import re
import subprocess
import sys
from pathlib import Path

SCHEMA = (Path(__file__).parent / "schema.md").read_text()
PROMPT = """You extract structured data from posts by people marketing apps. Follow this schema exactly:

{schema}

Rules: read each post fully; only record numbers the post states (no guesses); paraphrase, never quote more than
25 words; `promo` is true when the author sells a course, agency, tool or service related to the advice, or the
post reads as an ad for one; deal posts ("free for 48 hours") are relevant=false. Return ONLY a JSON array with one
object per post, in input order, each with the post's "id" exactly as given. No prose, no code fence.

Posts:
{posts}"""


def call(batch, model):
    posts = "\n\n".join(
        f"--- id: {p['source']}:{p['id']} | url: {p['url']} | date: {p['created']} | r/{p['community']} | "
        f"score {p['score']} | comments {p['comments']}\nTITLE: {p['title']}\n{p['body']}" for p in batch)
    r = subprocess.run(["claude", "-p", "--model", model], input=PROMPT.format(schema=SCHEMA, posts=posts),
                       capture_output=True, text=True, timeout=900)
    text = r.stdout.strip()
    m = re.search(r"\[.*\]", text, re.S)
    if r.returncode or not m:
        raise RuntimeError(f"claude exit {r.returncode}: {(r.stderr or text)[-300:]}")
    return json.loads(m.group(0))


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("candidates")
    ap.add_argument("out")
    ap.add_argument("--batch", type=int, default=10)
    ap.add_argument("--model", default="sonnet")
    ap.add_argument("--limit", type=int, default=0)
    a = ap.parse_args()
    out = Path(a.out)
    done = set()
    if out.exists():
        done = {json.loads(l)["id"] for l in out.read_text().splitlines() if l.strip()}
    todo = [p for p in map(json.loads, Path(a.candidates).read_text().splitlines())
            if f"{p['source']}:{p['id']}" not in done]
    if a.limit:
        todo = todo[:a.limit]
    print(f"{len(done)} done, {len(todo)} to go", flush=True)
    ok = 0
    for i in range(0, len(todo), a.batch):
        batch = todo[i:i + a.batch]
        try:
            rows = call(batch, a.model)
        except Exception as e:
            print(f"batch {i}: {e}", file=sys.stderr, flush=True)
            continue
        wanted = {f"{p['source']}:{p['id']}": p for p in batch}
        with out.open("a") as f:
            for row in rows:
                p = wanted.get(row.get("id"))
                if p:  # keep the corpus facts next to the extraction
                    row.update(score=p["score"], comments=p["comments"], community=p["community"])
                    f.write(json.dumps(row) + "\n")
                    ok += 1
        print(f"{min(i + a.batch, len(todo))}/{len(todo)} posts, {ok} records", flush=True)


if __name__ == "__main__":
    main()
