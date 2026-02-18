#!/usr/bin/env bash
set -euo pipefail

BASE_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"

# ServiceMonitor CRD is installed by kube-prometheus-stack
kubectl apply -f "${BASE_DIR}/demo-app/servicemonitor.yaml"

echo "✅ ServiceMonitor applied."
kubectl get servicemonitors -n demo
