#!/usr/bin/env bash
set -euo pipefail

# Find project root and source .env
PROJECT_ROOT="$(cd "$(dirname "$0")/../../../.." && pwd)"
ENV_FILE="$PROJECT_ROOT/.env"

if [[ ! -f "$ENV_FILE" ]]; then
  echo "ERROR: .env file not found at $ENV_FILE" >&2
  exit 1
fi

source "$ENV_FILE"

if [[ -z "${CMS_EMAIL:-}" || -z "${CMS_PASSWORD:-}" ]]; then
  echo "ERROR: CMS_EMAIL or CMS_PASSWORD not set in .env" >&2
  exit 1
fi

RESPONSE=$(curl -s -w "\n%{http_code}" -X POST "https://www.bitcoinomist.io/api/cms/login" \
  -H "Content-Type: application/json" \
  -d "$(CMS_EMAIL="$CMS_EMAIL" CMS_PASSWORD="$CMS_PASSWORD" python3 -c "
import json, os
print(json.dumps({'email': os.environ['CMS_EMAIL'], 'password': os.environ['CMS_PASSWORD']}))")" \
  -c /tmp/cms-session.txt)

HTTP_CODE=$(echo "$RESPONSE" | tail -1)
BODY=$(echo "$RESPONSE" | sed '$d')

if [[ "$HTTP_CODE" -ge 200 && "$HTTP_CODE" -lt 300 ]]; then
  echo "OK"
else
  echo "ERROR: Login failed (HTTP $HTTP_CODE): $BODY" >&2
  exit 1
fi
