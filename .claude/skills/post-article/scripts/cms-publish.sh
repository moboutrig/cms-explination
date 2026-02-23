#!/usr/bin/env bash
set -euo pipefail

if [[ $# -lt 1 ]]; then
  echo "Usage: cms-publish.sh <json-file>" >&2
  exit 1
fi

JSON_FILE="$1"
SESSION="/tmp/cms-session.txt"

if [[ ! -f "$SESSION" ]]; then
  echo "ERROR: No session cookie found. Run cms-login.sh first." >&2
  exit 1
fi

if [[ ! -f "$JSON_FILE" ]]; then
  echo "ERROR: JSON file not found: $JSON_FILE" >&2
  exit 1
fi

RESPONSE=$(curl -s -w "\n%{http_code}" -X POST "https://www.bitcoinomist.io/api/cms/articles" \
  -b "$SESSION" \
  -H "Content-Type: application/json" \
  -d @"$JSON_FILE")

HTTP_CODE=$(echo "$RESPONSE" | tail -1)
BODY=$(echo "$RESPONSE" | sed '$d')

if [[ "$HTTP_CODE" -ge 200 && "$HTTP_CODE" -lt 300 ]]; then
  echo "$BODY" | python3 -c "
import sys, json
data = json.load(sys.stdin)
article = data.get('article', data)
article_id = article.get('id', 'unknown')
slug = article.get('slug', 'unknown')
print(f'SUCCESS id={article_id} slug={slug}')
"
else
  echo "ERROR: Publish failed (HTTP $HTTP_CODE): $BODY" >&2
  exit 1
fi
