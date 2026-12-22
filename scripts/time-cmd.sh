#!/usr/bin/env bash
# usage: time-cmd.sh PATH EXPERIMENT RUN TARGET ACTION -- command...
set -uo pipefail
P="$1" E="$2" R="$3" T="$4" A="$5"; shift 5; [ "$1" = "--" ] && shift
start=$(date +%s.%N); outcome=success
"$@" || outcome=failed
secs=$(awk -v a="$(date +%s.%N)" -v b="$start" 'BEGIN{printf "%.2f", a-b}')
"$(dirname "$0")/log-result.sh" "$P" "$E" "$R" "$T" "$A" "$outcome" "$secs"
