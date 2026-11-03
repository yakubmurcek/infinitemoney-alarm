#!/usr/bin/env python3
"""Per-channel numbers from extracted records: counts, outcomes, medians and ranges, never success rates.

  aggregate.py EXTRACTED.jsonl... [--ios-only] [--with-promo] [--min-n 3]

Counts relevant, first-hand, non-promo posts about apps (any platform unless --ios-only) that name a channel; same-day
crossposts once; each channel once per post. Medians are over reports that state the number. Cost per install only
uses reports that state both spend and installs, so it leans optimistic: the column after it counts the ones that don't.
"""
import argparse
import json
import re
import statistics
from collections import defaultdict


def fmt(xs, money=False):
    xs = sorted(x for x in xs if isinstance(x, (int, float)) and x >= 0)
    if not xs:
        return "-"
    p = "$" if money else ""
    med = statistics.median(xs)
    return f"{p}{med:,.0f} ({p}{xs[0]:,.0f}-{p}{xs[-1]:,.0f}, n={len(xs)})" if med >= 10 or not money \
        else f"{p}{med:,.2f} ({p}{xs[0]:,.2f}-{p}{xs[-1]:,.2f}, n={len(xs)})"


def crosspost_key(r):
    """Same post shared to several subs on one day: same title and date. Keeps the first copy."""
    return (re.sub(r"\W+", " ", (r.get("title") or r.get("headline_metric") or "").lower()).strip(), r.get("date"))


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("files", nargs="+")
    ap.add_argument("--ios-only", action="store_true")
    ap.add_argument("--with-promo", action="store_true")
    ap.add_argument("--min-n", type=int, default=3)
    a = ap.parse_args()
    seen, recs = set(), []
    for f in a.files:
        for line in open(f):
            r = json.loads(line)
            if r["id"] in seen:
                continue
            seen.add(r["id"])
            recs.append(r)
    app = lambda r: r.get("product") in ("ios_app", "cross_platform_app") or (not a.ios_only and "app" in str(r.get("product")))
    pool = [r for r in recs if r.get("relevant") and r.get("first_hand") and app(r)]
    promo = sum(1 for r in pool if r.get("promo"))
    kept, keys, dupes = [], set(), 0
    for r in pool:
        if (r.get("promo") and not a.with_promo) or not r.get("experiences"):
            continue
        k = crosspost_key(r)
        if k[0] and k in keys:
            dupes += 1
            continue
        keys.add(k)
        kept.append(r)
    print(f"{len(recs)} posts read; {len(kept)} first-hand app reports with a channel kept; "
          f"{promo} promotional and {dupes} same-day crossposts left out\n")
    by = defaultdict(list)
    for r in kept:
        chans = {}
        for e in r.get("experiences") or []:  # one report per channel per post, even if listed twice
            chans.setdefault(e.get("channel") or "other", e)
        for ch, e in chans.items():
            by[ch].append((r, e))
    print("| channel | reports | worked / mixed / failed / unclear | downloads | spend | cost per install "
          "(spend and installs both stated) | spend, installs not stated | timeframe days |")
    print("|---|---|---|---|---|---|---|---|")
    for ch, items in sorted(by.items(), key=lambda kv: -len(kv[1])):
        if len(items) < a.min_n:
            continue
        es = [e for _, e in items]
        oc = {k: sum(1 for e in es if e.get("outcome") == k) for k in ("worked", "mixed", "failed", "unclear")}
        cpi = [e["spend_usd"] / e["downloads"] for e in es if e.get("spend_usd") and e.get("downloads")]
        blind = sum(1 for e in es if e.get("spend_usd") and not e.get("downloads"))
        print(f"| {ch} | {len(items)} | {oc['worked']} / {oc['mixed']} / {oc['failed']} / {oc['unclear']} | "
              f"{fmt([e.get('downloads') for e in es])} | {fmt([e.get('spend_usd') for e in es], True)} | "
              f"{fmt(cpi, True)} | {blind} | {fmt([e.get('timeframe_days') for e in es])} |")
    print("\nRevenue is left out: posts mix MRR, monthly and lifetime figures. Downloads are often the app's total,"
          " not the channel's (independent spot-check 2026-11-03: ~12% of numbers credited to the wrong channel).")


if __name__ == "__main__":
    main()
