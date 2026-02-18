#!/usr/bin/env bash
set -euo pipefail

if [[ $# -lt 1 ]]; then
  echo "Usage: $0 <URL>"
  echo "Example: $0 http://localhost:8080/"
  exit 1
fi

URL="$1"
echo "Sending traffic to: ${URL}"
echo "CTRL+C to stop..."

while true; do
  curl -sS "${URL}" >/dev/null || true
done
