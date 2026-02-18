#!/usr/bin/env bash
set -euo pipefail

NAMESPACE="monitoring"

echo "Prometheus   -> http://localhost:9090"
echo "Grafana      -> http://localhost:3000"
echo "Alertmanager -> http://localhost:9093"
echo

kubectl -n "${NAMESPACE}" port-forward svc/monitoring-kube-prometheus-prometheus 9090:9090 &
P1=$!
kubectl -n "${NAMESPACE}" port-forward svc/monitoring-grafana 3000:80 &
P2=$!
kubectl -n "${NAMESPACE}" port-forward svc/monitoring-kube-prometheus-alertmanager 9093:9093 &
P3=$!

trap 'kill $P1 $P2 $P3 2>/dev/null || true' EXIT
wait
