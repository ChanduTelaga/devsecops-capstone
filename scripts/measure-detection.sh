#!/usr/bin/env bash
# usage: measure-detection.sh RUN  (needs: make monitor, and jq)
set -euo pipefail
RUN="${1:?run number}"; PROM="${PROM:-http://127.0.0.1:9090}"; TIMEOUT="${TIMEOUT:-180}"
start=$(date +%s.%N); docker compose stop app >/dev/null 2>&1 || true
outcome=timeout
while :; do
  elapsed=$(awk -v a="$(date +%s.%N)" -v b="$start" 'BEGIN{printf "%.1f", a-b}')
  n=$(curl -fsS "$PROM/api/v1/alerts" 2>/dev/null | jq '[.data.alerts[]|select(.labels.alertname=="AppDown" and .state=="firing")]|length' 2>/dev/null || echo 0)
  [ "${n:-0}" -ge 1 ] && { outcome=firing; break; }
  awk -v e="$elapsed" -v t="$TIMEOUT" 'BEGIN{exit !(e>t)}' && break
  sleep 1
done
docker compose start app >/dev/null 2>&1 || true
"$(dirname "$0")/log-result.sh" A E5 "$RUN" compose "stop app" "$outcome" "$elapsed" "alert AppDown"
