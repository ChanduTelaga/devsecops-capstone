#!/usr/bin/env bash
# Run 30 minutes before the viva. Every line must say PASS.
pass() { printf 'PASS  %s\n' "$1"; }; fail() { printf 'FAIL  %s\n' "$1"; bad=1; }
bad=0
chk() { if eval "$2" >/dev/null 2>&1; then pass "$1"; else fail "$1  <- $3"; fi; }
chk "docker daemon running"        "docker info"                                  "sudo systemctl start docker"
chk "app image present"            "docker image inspect capstone-app:local"      "make build"
chk "internet (ghcr.io reachable)" "curl -fsS -m 5 -o /dev/null https://ghcr.io"  "use your phone hotspot"
chk "app answers on :8000"         "curl -fsS -m 3 http://127.0.0.1:8000/health"  "make up"
chk "Prometheus ready on :9090"    "curl -fsS -m 3 http://127.0.0.1:9090/-/ready" "make monitor"
chk "Grafana up on :3000"          "curl -fsS -m 3 http://127.0.0.1:3000/api/health" "make monitor"
chk "AWS server answers"           "curl -fsS -m 5 http://\${EC2_HOST:-127.0.0.1}:8000/health" "start the server in the AWS console, then export EC2_HOST=<new IP>"
chk "kind cluster up"              "kubectl get nodes"                            "kind create cluster --name capstone"
chk "results.csv has >= 20 rows"   "[ \$(wc -l < docs/results.csv) -ge 21 ]"      "run the experiments"
chk "evidence charts exist"        "[ -s docs/evidence/median_seconds.png ]"      "python3 scripts/summarise.py"
if [ "$bad" = 0 ]; then echo "ALL GOOD"; else echo "FIX THE FAIL LINES FIRST"; exit 1; fi
