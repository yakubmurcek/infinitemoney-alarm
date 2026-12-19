#!/usr/bin/env python3
"""Growth research corpus: bulk posts about marketing small apps, in one SQLite file.

Sources (all free, no login):
  reddit  Arctic Shift (arctic-shift.photon-reddit.com), an archive of every Reddit post. Listing by
          subreddit and date works; its full-text search times out, so we pull whole subreddits in
          weekly windows and filter locally. Scores of posts older than ~a week are final; newer ones
          are still climbing.
  hn      Hacker News via the Algolia API (stories and Ask/Show HN matching each query).
  x       JSONL saved from his X searches in Chrome (one {"url","author","text","likes",...} per line).

  corpus.py reddit [--since 2025-09-01] [--subs a,b]   pull posts (resumes per subreddit)
  corpus.py hn [--since 2025-09-01]
  corpus.py x-import FILE.jsonl
  corpus.py candidates [--out FILE.jsonl] [--min-score 2] posts that report a channel AND a number
  corpus.py stats                                        counts per source, sub, month
  corpus.py mentions WORD...                             how many posts name each tool/channel

The DB defaults to research/corpus.sqlite next to the repo root (gitignored); GROWTH_DB overrides.
Run fetches (reddit, hn) on the fetch host ($FETCH_HOST), never from home; copy the DB home afterwards.
Arctic Shift is one community dev's free server: run ONE pull at a time, 2 s between requests. Its 422 + "Timeout"
means the query was too heavy (not a ban): the pull halves the window and stops after 3 failures in a row.
"""
import argparse
import json
import os
import re
import sqlite3
import sys
import time
import urllib.parse
import urllib.request
from datetime import date, datetime, timedelta, timezone
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
DB = Path(os.environ.get("GROWTH_DB", ROOT / "research" / "corpus.sqlite"))
UA = {"User-Agent": "growth-corpus/1.0 (indie app marketing research)"}

# Where indie app makers talk about getting users: app-first subs, then the builder and marketing subs
# where app launches and channel experiments get posted. Big generic subs (r/SaaS, r/startups,
# r/marketing) run to 100k+ posts a year and are mostly not about apps, so they stay out.
SUBS = [
    "iOSProgramming", "iosdev", "AppBusiness", "appdev", "AppStoreOptimization", "iosapps", "apphookup",
    "indiehackers", "SideProject", "microsaas", "EntrepreneurRideAlong", "vibecoding", "buildinpublic",
    "TikTokMarketing", "UGCcreators", "FlutterDev", "reactnative", "SaaSMarketing", "GrowthHacking",
]
HN_QUERIES = [
    "app store marketing", "ios app downloads", "indie app revenue", "apple search ads",
    "app store optimization", "marketing my app", "tiktok app marketing", "launched my app",
    "first 1000 users", "app store featured", "ugc creators app", "product hunt launch",
]

# Deal posts ("lifetime free for 48 hours") report prices, not results.
SKIP_COMMUNITIES = {"AppHookup"}
# A post counts as a candidate when it is about an app, names a channel, and reports a number.
APP = re.compile(r"\b(app ?store|ios|iphone|app|apps|testflight|play store|downloads?|installs?)\b", re.I)
CHANNELS = {
    "tiktok": r"tik ?tok", "instagram_reels": r"\breels?\b|instagram", "youtube_shorts": r"youtube|shorts\b",
    "ugc": r"\bugc\b|creators?\b|influencers?", "apple_ads": r"apple (search )?ads|\basa\b|search ads",
    "meta_ads": r"meta ads|facebook ads|fb ads", "google_ads": r"google ads|\buac\b|app campaigns",
    "tiktok_ads": r"tiktok ads|spark ads", "aso": r"\baso\b|app store optimi[sz]ation|keywords?|subtitle",
    "reddit": r"reddit|subreddit", "x_twitter": r"\btwitter\b|\bx\.com\b|on x\b|tweets?", "linkedin": r"linkedin",
    "product_hunt": r"product ?hunt", "hacker_news": r"hacker news|show hn", "seo_blog": r"\bseo\b|blog|landing page",
    "featuring": r"featured by apple|app store featur|apple featured|today tab", "press": r"\bpress\b|journalists?|techcrunch|9to5mac|macrumors",
    "newsletter": r"newsletters?", "cold_outreach": r"cold (email|dm|outreach)", "referral": r"referral|word of mouth|viral",
    "paywall": r"paywall|subscription|trial|lifetime|revenuecat|superwall|adapty",
}
CHANNEL_RES = {k: re.compile(v, re.I) for k, v in CHANNELS.items()}
# A result, not a price: "1.2k downloads", "$500 MRR", "$339 in proceeds", "CPI of $2". A bare "$4.99/mo" is a price.
NUMBER = re.compile(
    r"(\d[\d,.]*\s?[km]?\+?\s?(downloads?|installs?|users|subscribers|signups|sign-ups|paying|customers|"
    r"trials|subs\b|ratings|reviews)|\$\s?\d[\d,.]*\s?[km]?\s?(mrr|arr|in revenue|revenue|in proceeds|proceeds|"
    r"in sales|net|profit|spent|ad spend|on ads|budget)|\b(mrr|arr|revenue|proceeds|cpi|cpa|cpt|roas|cost per install)"
    r"\b[^.\n]{0,25}\$\s?\d)", re.I)


def connect():
    DB.parent.mkdir(parents=True, exist_ok=True)
    db = sqlite3.connect(DB)
    db.executescript("""
        CREATE TABLE IF NOT EXISTS posts (
            source TEXT, id TEXT, community TEXT, title TEXT, body TEXT, author TEXT,
            score INTEGER, comments INTEGER, created TEXT, url TEXT, extra TEXT,
            PRIMARY KEY (source, id));
        CREATE TABLE IF NOT EXISTS progress (key TEXT PRIMARY KEY, until TEXT);
    """)
    return db


PAUSE = 2  # seconds between Arctic Shift requests


def get(url, tries=4):
    for i in range(tries):
        try:
            with urllib.request.urlopen(urllib.request.Request(url, headers=UA), timeout=90) as r:
                return json.load(r)
        except Exception as e:
            if i == tries - 1:
                raise
            print(f"  retry {i + 1} after {e}", file=sys.stderr)
            time.sleep(10 * (i + 1))


def upsert(db, rows):
    db.executemany("INSERT OR REPLACE INTO posts VALUES (?,?,?,?,?,?,?,?,?,?,?)", rows)
    db.commit()


def iso(ts):
    return datetime.fromtimestamp(ts, timezone.utc).isoformat(timespec="seconds")


def pull_reddit(db, subs, since):
    """Arctic Shift answers 422 + "Timeout" when a query is too heavy, so a busy week is split: on a failure
    the window halves (7 -> 3 -> 1 day) and is retried once; three failures in a row stop the run."""
    fields = "id,title,selftext,author,score,num_comments,created_utc,url,link_flair_text,subreddit"
    fails = 0
    for sub in subs:
        key = f"reddit:{sub}"
        row = db.execute("SELECT until FROM progress WHERE key = ?", (key,)).fetchone()
        start = date.fromisoformat(row[0]) if row else since
        total, days = 0, 7
        while start < date.today():
            end = min(start + timedelta(days=days), date.today())
            after, rows = start.isoformat(), []
            try:
                while True:  # page inside the window: 100 per request, oldest first
                    q = urllib.parse.urlencode({"subreddit": sub, "after": after, "before": end.isoformat(),
                                                "limit": 100, "sort": "asc", "fields": fields})
                    data = get(f"https://arctic-shift.photon-reddit.com/api/posts/search?{q}", tries=1).get("data") or []
                    rows += data
                    time.sleep(PAUSE)
                    if len(data) < 100:
                        break
                    after = str(int(data[-1]["created_utc"]) + 1)
            except Exception as e:
                fails += 1
                print(f"  r/{sub} {start}+{days}d: {e} ({fails} in a row)", file=sys.stderr)
                if fails >= 3:
                    print(f"STOPPED: 3 failures in a row at r/{sub} {start}; rerun to resume", file=sys.stderr)
                    return False
                days = max(days // 2, 1)
                time.sleep(PAUSE * 5)
                continue
            fails = 0
            upsert(db, [("reddit", p["id"], p.get("subreddit") or sub, p.get("title") or "",
                         p.get("selftext") or "", p.get("author") or "", p.get("score") or 0,
                         p.get("num_comments") or 0, iso(p["created_utc"]),
                         f"https://www.reddit.com/r/{p.get('subreddit') or sub}/comments/{p['id']}/",
                         json.dumps({"flair": p.get("link_flair_text"), "link": p.get("url")}))
                        for p in rows])
            total += len(rows)
            db.execute("INSERT OR REPLACE INTO progress VALUES (?, ?)", (key, end.isoformat()))
            db.commit()
            start = end
        print(f"r/{sub}: {total} posts", flush=True)
    return True


def pull_hn(db, since):
    ts = int(datetime.combine(since, datetime.min.time(), timezone.utc).timestamp())
    for query in HN_QUERIES:
        n = 0
        for page in range(10):
            q = urllib.parse.urlencode({"query": query, "tags": "story", "hitsPerPage": 100, "page": page,
                                        "numericFilters": f"created_at_i>{ts}"})
            hits = get(f"https://hn.algolia.com/api/v1/search_by_date?{q}")["hits"]
            upsert(db, [("hn", h["objectID"], "hackernews", h.get("title") or "", h.get("story_text") or "",
                         h.get("author") or "", h.get("points") or 0, h.get("num_comments") or 0,
                         iso(h["created_at_i"]), f"https://news.ycombinator.com/item?id={h['objectID']}",
                         json.dumps({"link": h.get("url"), "query": query})) for h in hits])
            n += len(hits)
            time.sleep(0.5)
            if len(hits) < 100:
                break
        print(f"hn '{query}': {n}")


def import_x(db, path):
    rows = []
    for line in Path(path).read_text().splitlines():
        if not line.strip():
            continue
        p = json.loads(line)
        rows.append(("x", p["url"].rstrip("/").rsplit("/", 1)[-1], "x", "", p.get("text") or "",
                     p.get("author") or "", int(p.get("likes") or 0), int(p.get("replies") or 0),
                     p.get("created") or "", p["url"], json.dumps({k: p.get(k) for k in ("views", "reposts", "query")})))
    upsert(db, rows)
    print(f"x: {len(rows)} posts")


def channels_of(text):
    return [k for k, r in CHANNEL_RES.items() if r.search(text)]


def candidates(db, out, min_score, since):
    n = 0
    with open(out, "w") as f:
        for source, pid, comm, title, body, author, score, comments, created, url in db.execute(
                "SELECT source,id,community,title,body,author,score,comments,created,url FROM posts "
                "WHERE created >= ? AND (source != 'reddit' OR score >= ?) ORDER BY score DESC", (since, min_score)):
            text = f"{title}\n{body}"
            if body in ("[removed]", "[deleted]") and len(title) < 60:
                continue
            chans = channels_of(text)
            if comm in SKIP_COMMUNITIES or not (APP.search(text) and chans and NUMBER.search(text)):
                continue
            f.write(json.dumps({"source": source, "id": pid, "community": comm, "score": score,
                                "comments": comments, "created": created[:10], "url": url, "author": author,
                                "channels": chans, "title": title, "body": body[:6000]}) + "\n")
            n += 1
    print(f"{n} candidates -> {out}")


def stats(db):
    for row in db.execute("SELECT source, community, COUNT(*), MIN(created), MAX(created) FROM posts "
                          "GROUP BY 1, 2 ORDER BY 3 DESC"):
        print(*row, sep="\t")


def mentions(db, words, since):
    for w in words:
        r = re.compile(rf"\b{re.escape(w)}\b", re.I)
        n = sum(1 for (t,) in db.execute("SELECT title || ' ' || body FROM posts WHERE created >= ?", (since,))
                if r.search(t))
        print(f"{w}\t{n}")


def main():
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument("cmd", choices=["reddit", "hn", "x-import", "candidates", "stats", "mentions"])
    ap.add_argument("args", nargs="*")
    ap.add_argument("--since", default="2025-09-01")
    ap.add_argument("--subs", default=",".join(SUBS))
    ap.add_argument("--out", default=str(DB.parent / "candidates.jsonl"))
    ap.add_argument("--min-score", type=int, default=2)
    a = ap.parse_args()
    db = connect()
    since = date.fromisoformat(a.since)
    if a.cmd == "reddit":
        pull_reddit(db, [s for s in a.subs.split(",") if s], since)
    elif a.cmd == "hn":
        pull_hn(db, since)
    elif a.cmd == "x-import":
        import_x(db, a.args[0])
    elif a.cmd == "candidates":
        candidates(db, a.out, a.min_score, a.since)
    elif a.cmd == "stats":
        stats(db)
    else:
        mentions(db, a.args, a.since)


if __name__ == "__main__":
    main()
