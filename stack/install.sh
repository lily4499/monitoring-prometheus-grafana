#!/usr/bin/env bash
set -euo pipefail

NAMESPACE="monitoring"
RELEASE="monitoring"
CHART="prometheus-community/kube-prometheus-stack"
VALUES_FILE="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)/values.yaml"

kubectl get ns "${NAMESPACE}" >/dev/null 2>&1 || kubectl create namespace "${NAMESPACE}"

helm repo add prometheus-community https://prometheus-community.github.io/helm-charts >/dev/null 2>&1 || true
helm repo update

helm upgrade --install "${RELEASE}" "${CHART}" \
  -n "${NAMESPACE}" \
  -f "${VALUES_FILE}"

echo
echo "✅ Monitoring stack installed."
kubectl get pods -n "${NAMESPACE}"
