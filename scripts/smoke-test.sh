#!/usr/bin/env bash
set -euo pipefail

TARGET_URL="${1:?Usage: $0 <https://your-cloudfront-or-alb-url>}"
HEALTH_URL="${TARGET_URL%/}/api/health"

echo "Running smoke test against ${HEALTH_URL}..."
HTTP_CODE=$(curl -s -o /dev/null -w "%{http_code}" --max-time 10 "${HEALTH_URL}")

if [[ "${HTTP_CODE}" -ge 200 && "${HTTP_CODE}" -lt 400 ]]; then
  echo "PASS: ${HEALTH_URL} returned HTTP ${HTTP_CODE}"
else
  echo "FAIL: ${HEALTH_URL} returned HTTP ${HTTP_CODE}" >&2
  exit 1
fi
