#!/usr/bin/env python3
"""Per-channel numbers from extracted records: counts, outcomes, medians and ranges, never success rates.

  aggregate.py EXTRACTED.jsonl... [--ios-only] [--with-promo] [--min-n 3]

Counts only relevant, first-hand, non-promo posts about apps (any platform unless --ios-only). Each record's
experience for a channel is one report. Medians are over reports that state the number.
"""
import argparse
import json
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
    kept = [r for r in recs if r.get("relevant") and r.get("first_hand") and (a.with_promo or not r.get("promo"))
            and (r.get("product") in ("ios_app", "cross_platform_app") or (not a.ios_only and "app" in str(r.get("product"))))]
    promo = sum(1 for r in recs if r.get("relevant") and r.get("promo"))
    print(f"{len(recs)} posts read, {len(kept)} first-hand app reports kept, {promo} promotional left out\n")
    by = defaultdict(list)
    for r in kept:
        for e in r.get("experiences") or []:
            by[e.get("channel") or "other"].append((r, e))
    print("| channel | reports | worked / mixed / failed / unclear | downloads | spend | cost per install | revenue | timeframe days |")
    print("|---|---|---|---|---|---|---|---|")
    for ch, items in sorted(by.items(), key=lambda kv: -len(kv[1])):
        if len(items) < a.min_n:
            continue
        es = [e for _, e in items]
        oc = {k: sum(1 for e in es if e.get("outcome") == k) for k in ("worked", "mixed", "failed", "unclear")}
        cpi = [e.get("cost_per_install_usd") or ((e.get("spend_usd") or 0) / e["downloads"]
               if e.get("spend_usd") and e.get("downloads") else None) for e in es]
        print(f"| {ch} | {len(items)} | {oc['worked']} / {oc['mixed']} / {oc['failed']} / {oc['unclear']} | "
              f"{fmt([e.get('downloads') for e in es])} | {fmt([e.get('spend_usd') for e in es], True)} | "
              f"{fmt(cpi, True)} | {fmt([e.get('revenue_usd') for e in es], True)} | "
              f"{fmt([e.get('timeframe_days') for e in es])} |")


if __name__ == "__main__":
    main()
