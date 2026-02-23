#!/usr/bin/env bash
set -euo pipefail

if [[ $# -lt 1 ]]; then
  echo "Usage: cms-check-slug.sh <slug>" >&2
  exit 1
fi

SLUG="$1"
SESSION="/tmp/cms-session.txt"

if [[ ! -f "$SESSION" ]]; then
  echo "ERROR: No session cookie found. Run cms-login.sh first." >&2
  exit 1
fi

RESPONSE=$(curl -s -w "\n%{http_code}" "https://www.bitcoinomist.io/api/cms/articles" \
  -b "$SESSION")

HTTP_CODE=$(echo "$RESPONSE" | tail -1)
BODY=$(echo "$RESPONSE" | sed '$d')

if [[ "$HTTP_CODE" -ge 200 && "$HTTP_CODE" -lt 300 ]]; then
  echo "$BODY" | python3 -c "
import sys, json
data = json.load(sys.stdin)
slugs = [a['slug'] for a in data.get('articles', [])]
slug = sys.argv[1]
print('EXISTS' if slug in slugs else 'OK')
" "$SLUG"
else
  echo "ERROR: Failed to fetch articles (HTTP $HTTP_CODE): $BODY" >&2
  exit 1
fi
