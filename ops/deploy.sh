#!/usr/bin/env bash
# Runs ON THE SERVER. usage: IMAGE_REPO=ghcr.io/<user>/devsecops-capstone ./deploy.sh <tag>
set -euo pipefail
IMAGE_REPO="${IMAGE_REPO:?set IMAGE_REPO, e.g. ghcr.io/<user>/devsecops-capstone}"
NEW_TAG="${1:?usage: deploy.sh <tag>}"
NAME=capstone-app; PORT="${PORT:-8000}"; BIND="${BIND:-0.0.0.0}"
STATE_DIR="${STATE_DIR:-${HOME:-/root}}"
STATE="$STATE_DIR/.capstone-current-tag"; LOG="$STATE_DIR/deploy-log.csv"
PREV_TAG="$(cat "$STATE" 2>/dev/null || true)"
start=$(date +%s.%N)
run_tag() {
  docker pull "$IMAGE_REPO:$1"
  docker rm -f "$NAME" >/dev/null 2>&1 || true
  # shellcheck disable=SC2086
  docker run -d --name "$NAME" --restart unless-stopped -p "$BIND:$PORT:8000" ${EXTRA_DOCKER_ARGS:-} "$IMAGE_REPO:$1" >/dev/null
}
healthy() { for _ in $(seq 1 20); do curl -fsS "http://127.0.0.1:$PORT/health" >/dev/null 2>&1 && return 0; sleep 2; done; return 1; }
log() { # outcome seconds -> same columns as docs/results.csv (no header; pull-results adds it)
  echo "$(date -Is),${PATH_LABEL:-A},${EXPERIMENT:-deploy},${RUN:-0},server,deploy.sh $NEW_TAG,$1,$2," >> "$LOG"; }
secs() { awk -v a="$(date +%s.%N)" -v b="$start" 'BEGIN{printf "%.2f", a-b}'; }
run_tag "$NEW_TAG"
if healthy; then
  echo "$NEW_TAG" > "$STATE"; s=$(secs); log success "$s"; echo "Deployed $NEW_TAG in ${s}s"
else
  echo "Health check failed for $NEW_TAG"; result=rolled-back
  if [ -n "$PREV_TAG" ] && [ "$PREV_TAG" != "$NEW_TAG" ]; then
    run_tag "$PREV_TAG"
    if healthy; then echo "Rolled back to $PREV_TAG"; else result=rollback-failed; fi
  else result=failed-no-previous; fi
  log "$result" "$(secs)"; exit 1
fi
