#!/usr/bin/env bash
# usage: scripts/deploy-ec2.sh TAG [EXPERIMENT] [RUN]
set -euo pipefail
: "${IMAGE_REPO:?export IMAGE_REPO=ghcr.io/<your-lowercase-username>/devsecops-capstone}"
: "${EC2_HOST:?export EC2_HOST=<public IP of your AWS server>}"
TAG="${1:?usage: deploy-ec2.sh TAG [EXPERIMENT] [RUN]}"
OPTS=(-o StrictHostKeyChecking=accept-new -o ConnectTimeout=10)
scp "${OPTS[@]}" ops/deploy.sh "ubuntu@$EC2_HOST:/home/ubuntu/deploy.sh"
# shellcheck disable=SC2029
ssh "${OPTS[@]}" "ubuntu@$EC2_HOST" sudo env IMAGE_REPO="$IMAGE_REPO" STATE_DIR=/home/ubuntu \
  EXPERIMENT="${2:-deploy}" RUN="${3:-0}" bash /home/ubuntu/deploy.sh "$TAG"
