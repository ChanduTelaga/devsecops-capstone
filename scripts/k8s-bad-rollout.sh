#!/usr/bin/env bash
# usage: k8s-bad-rollout.sh RUN
set -euo pipefail
RUN="${1:?run number}"
start=$(date +%s.%N)
kubectl set image deployment/capstone-app app=capstone-app:bad >/dev/null
sleep 15   # let the new pod fail its readiness check
stuck=no; kubectl rollout status deployment/capstone-app --timeout=5s >/dev/null 2>&1 || stuck=yes
kubectl rollout undo deployment/capstone-app >/dev/null
outcome=timeout
kubectl rollout status deployment/capstone-app --timeout=90s >/dev/null 2>&1 && outcome=recovered
secs=$(awk -v a="$(date +%s.%N)" -v b="$start" 'BEGIN{printf "%.2f", a-b}')
"$(dirname "$0")/log-result.sh" B E4 "$RUN" kind "bad image then undo" "$outcome" "$secs" "rollout_stalled=$stuck"
