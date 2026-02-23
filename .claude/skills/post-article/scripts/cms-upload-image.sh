#!/usr/bin/env bash
set -euo pipefail

if [[ $# -lt 2 ]]; then
  echo "Usage: cms-upload-image.sh <slug> <image-path>" >&2
  exit 1
fi

SLUG="$1"
IMAGE_PATH="$2"
SESSION="/tmp/cms-session.txt"

if [[ ! -f "$SESSION" ]]; then
  echo "ERROR: No session cookie found. Run cms-login.sh first." >&2
  exit 1
fi

if [[ ! -f "$IMAGE_PATH" ]]; then
  echo "ERROR: Image file not found: $IMAGE_PATH" >&2
  exit 1
fi

RESPONSE=$(curl -s -w "\n%{http_code}" -X POST "https://www.bitcoinomist.io/api/cms/upload" \
  -b "$SESSION" \
  -F "slug=$SLUG" \
  -F "file=@$IMAGE_PATH")

HTTP_CODE=$(echo "$RESPONSE" | tail -1)
BODY=$(echo "$RESPONSE" | sed '$d')

if [[ "$HTTP_CODE" -ge 200 && "$HTTP_CODE" -lt 300 ]]; then
  PUBLIC_URL=$(echo "$BODY" | python3 -c "import sys, json; print(json.load(sys.stdin)['publicUrl'])")
  echo "$PUBLIC_URL"
else
  echo "ERROR: Image upload failed (HTTP $HTTP_CODE): $BODY" >&2
  exit 1
fi
