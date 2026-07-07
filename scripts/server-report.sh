#!/usr/bin/env bash
# ------------------------------------------------------------------
# Daily server status report — a tour of the classic Linux inspection
# commands every sysadmin should know (docs/01-linux-basics.md).
#
# Usage: ./scripts/server-report.sh
# ------------------------------------------------------------------
set -uo pipefail

section() { printf '\n===== %s =====\n' "$1"; }

section "SYSTEM"
uname -a
uptime

section "MEMORY"
free -h

section "DISK"
df -h --exclude-type=tmpfs --exclude-type=devtmpfs 2>/dev/null || df -h

section "TOP 5 PROCESSES BY CPU"
ps aux --sort=-%cpu | head -6

section "TOP 5 PROCESSES BY MEMORY"
ps aux --sort=-%mem | head -6

section "LISTENING PORTS"
ss -tulpn 2>/dev/null | head -20

section "DOCKER"
if command -v docker &>/dev/null; then
  docker ps --format 'table {{.Names}}\t{{.Status}}\t{{.Ports}}'
  echo
  docker system df
else
  echo "docker not installed"
fi

section "RECENT AUTH FAILURES (last 10)"
if [[ -r /var/log/auth.log ]]; then
  grep -i "failed" /var/log/auth.log | tail -10 || echo "none"
elif command -v journalctl &>/dev/null; then
  journalctl -u ssh -u sshd --since today 2>/dev/null | grep -i "failed" | tail -10 || echo "none"
fi

section "APP HEALTH"
curl -fsS --max-time 5 http://localhost:8080/health 2>/dev/null && echo || echo "app not responding on :8080"
