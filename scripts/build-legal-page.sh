#!/usr/bin/env bash
# Renders PRIVACY_POLICY.md into public/index.html for the Vercel project
# `sleeplikeceo` (https://sleeplikeceo.vercel.app), which serves as the app's
# privacy policy URL and support URL in App Store Connect. The markdown file is
# the single source of truth.
set -euo pipefail
cd "$(dirname "$0")/.."
mkdir -p public
{
  cat <<'HEAD'
<!doctype html>
<html lang="en">
<head>
<meta charset="utf-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
<title>Sleep Like CEO: Privacy and Support</title>
<style>
  body { max-width: 720px; margin: 2rem auto; padding: 0 1rem;
         font: 17px/1.6 -apple-system, BlinkMacSystemFont, "Segoe UI", sans-serif;
         background: #fff; color: #1c1c1e; }
  @media (prefers-color-scheme: dark) {
    body { background: #111; color: #eee; }
    a { color: #7ab8ff; }
  }
  h1, h2 { line-height: 1.25; }
</style>
</head>
<body>
HEAD
  # Section anchors (#privacy, #subscriptions, #support) for links from the app.
  npx --yes marked@15 --gfm -i PRIVACY_POLICY.md \
    | perl -pe 's|<h2>([A-Za-z]+)</h2>|<h2 id="\L$1\E">$1</h2>|'
  printf '</body>\n</html>\n'
} > public/index.html
