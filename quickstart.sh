#!/usr/bin/env bash
set -euo pipefail

BASE_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

echo "[1/5] Deploy demo app..."
"${BASE_DIR}/scripts/deploy-demo-app.sh"

echo
echo "[2/5] Install monitoring stack (Prometheus + Grafana)..."
"${BASE_DIR}/stack/install.sh"

echo
echo "[3/5] Apply ServiceMonitor (connect app -> Prometheus)..."
"${BASE_DIR}/scripts/deploy-servicemonitor.sh"

echo
echo "[4/5] Apply alert rules..."
"${BASE_DIR}/scripts/apply-alerts.sh"

echo
echo "[5/5] Grafana admin password:"
"${BASE_DIR}/scripts/get-grafana-password.sh"

echo
echo "Next:"
echo "  - Run: ${BASE_DIR}/stack/port-forward.sh"
echo "  - Demo app: kubectl -n demo port-forward svc/demo-metrics-app 8080:80"
echo "  - Generate traffic: ${BASE_DIR}/scripts/load-test.sh http://localhost:8080/"
