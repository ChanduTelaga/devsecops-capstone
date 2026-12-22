#!/usr/bin/env bash
# usage: log-result.sh PATH EXPERIMENT RUN TARGET ACTION OUTCOME SECONDS [NOTES]
set -euo pipefail
[ $# -ge 7 ] || { echo "usage: $0 PATH EXPERIMENT RUN TARGET ACTION OUTCOME SECONDS [NOTES]"; exit 2; }
F="${RESULTS_FILE:-docs/results.csv}"
mkdir -p "$(dirname "$F")"
[ -s "$F" ] || echo "timestamp,path,experiment,run,target,action,outcome,seconds,notes" > "$F"
clean() { printf '%s' "$1" | tr -d '"\n,'; }
printf '%s,%s,%s,%s,%s,%s,%s,%s,%s\n' "$(date -Is)" "$(clean "$1")" "$(clean "$2")" "$(clean "$3")" \
  "$(clean "$4")" "$(clean "$5")" "$(clean "$6")" "$(clean "$7")" "$(clean "${8:-}")" >> "$F"
echo "logged: $2 run $3 -> $6 (${7}s)"
