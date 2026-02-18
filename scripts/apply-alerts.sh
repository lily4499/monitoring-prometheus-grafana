#!/usr/bin/env bash
set -euo pipefail

BASE_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"

kubectl apply -f "${BASE_DIR}/alerts/prometheus-rule-golden-signals.yaml"
kubectl apply -f "${BASE_DIR}/alerts/app-metrics-alerts.yaml"

kubectl get prometheusrules -n monitoring
