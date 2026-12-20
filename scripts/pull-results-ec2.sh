#!/usr/bin/env bash
set -euo pipefail
: "${EC2_HOST:?export EC2_HOST=<public IP of your AWS server>}"
mkdir -p docs
[ -s docs/results.csv ] || echo "timestamp,path,experiment,run,target,action,outcome,seconds,notes" > docs/results.csv
# shellcheck disable=SC2016
ssh -o StrictHostKeyChecking=accept-new "ubuntu@$EC2_HOST" \
  'f=/home/ubuntu/deploy-log.csv; if [ -f "$f" ]; then cat "$f"; rm -f "$f"; fi' >> docs/results.csv
echo "rows now: $(($(wc -l < docs/results.csv) - 1))"
