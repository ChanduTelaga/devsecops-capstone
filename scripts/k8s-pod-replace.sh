#!/usr/bin/env bash
# usage: k8s-pod-replace.sh RUN
set -euo pipefail
RUN="${1:?run number}"; want=2
pod=$(kubectl get pods -l app=capstone-app -o jsonpath='{.items[0].metadata.name}')
start=$(date +%s.%N); kubectl delete pod "$pod" --wait=false >/dev/null
outcome=timeout
for _ in $(seq 1 120); do
  ready=$(kubectl get deploy capstone-app -o jsonpath='{.status.readyReplicas}' 2>/dev/null || true)
  names=$(kubectl get pods -l app=capstone-app -o name | grep -c . || true)
  if [ "${ready:-0}" = "$want" ] && ! kubectl get pod "$pod" >/dev/null 2>&1 && [ "$names" = "$want" ]; then outcome=recovered; break; fi
  sleep 0.5
done
secs=$(awk -v a="$(date +%s.%N)" -v b="$start" 'BEGIN{printf "%.2f", a-b}')
"$(dirname "$0")/log-result.sh" B E3 "$RUN" kind "delete pod" "$outcome" "$secs" "$pod"
