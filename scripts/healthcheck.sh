#!/usr/bin/env bash
# ------------------------------------------------------------------
# Simple external health monitor — the kind of check you would wire
# into cron, a systemd timer, or an uptime service.
#
# Usage:  ./scripts/healthcheck.sh [url]      (default http://localhost:8080/health)
# Exit codes: 0 = healthy, 1 = unhealthy  (cron + exit codes = alerting 101)
# ------------------------------------------------------------------
set -euo pipefail

URL="${1:-http://localhost:8080/health}"

# -f: fail on HTTP errors, -s: silent, -S: still show errors,
# --max-time: never hang forever (always set timeouts in automation!)
if body=$(curl -fsS --max-time 10 "$URL"); then
  echo "[$(date -Is)] HEALTHY  ${URL}  ${body}"
  exit 0
else
  echo "[$(date -Is)] UNHEALTHY ${URL}" >&2
  # Exercise: send yourself an alert here (mail, Slack webhook, ntfy.sh …)
  exit 1
fi
