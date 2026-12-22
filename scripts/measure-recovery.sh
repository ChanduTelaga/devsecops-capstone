#!/usr/bin/env bash
# usage: measure-recovery.sh PATH URL EXPERIMENT RUN TARGET -- command...
set -euo pipefail
PATHL="$1" URL="$2" EXP="$3" RUN="$4" TARGET="$5"; shift 5; [ "$1" = "--" ] && shift
TIMEOUT="${TIMEOUT:-120}"
start=$(date +%s.%N)
"$@" >/dev/null 2>&1 || true
seen_down=no; outcome=timeout
while :; do
  now=$(date +%s.%N)
  elapsed=$(awk -v a="$now" -v b="$start" 'BEGIN{printf "%.2f", a-b}')
  if curl -fsS -m 2 "$URL" >/dev/null 2>&1; then
    if [ "$seen_down" = yes ] || awk -v e="$elapsed" 'BEGIN{exit !(e>3)}'; then outcome=recovered; break; fi
  else seen_down=yes; fi
  awk -v e="$elapsed" -v t="$TIMEOUT" 'BEGIN{exit !(e>t)}' && break
  sleep 0.5
done
"$(dirname "$0")/log-result.sh" "$PATHL" "$EXP" "$RUN" "$TARGET" "fault+wait" "$outcome" "$elapsed" "seen_down=$seen_down"
