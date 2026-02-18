#!/usr/bin/env bash
set -euo pipefail

BASE_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"

kubectl get ns demo >/dev/null 2>&1 || kubectl create namespace demo
kubectl apply -f "${BASE_DIR}/demo-app/configmap.yaml"
kubectl apply -f "${BASE_DIR}/demo-app/deployment.yaml"
kubectl apply -f "${BASE_DIR}/demo-app/service.yaml"

echo "✅ Demo app deployed."
kubectl get pods -n demo
kubectl get svc -n demo
