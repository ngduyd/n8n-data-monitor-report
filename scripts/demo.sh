#!/usr/bin/env bash
set -euo pipefail
BASE_URL="${1:-http://localhost:5678/webhook/data-monitor}"
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
for name in feed-run-1 feed-run-2; do
  echo; echo "=== $name ==="
  curl -sS -X POST "$BASE_URL" -H 'Content-Type: application/json' --data-binary "@$ROOT/sample-data/$name.json" || true
  echo
  sleep 1
done
