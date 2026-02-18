#!/usr/bin/env bash
set -euo pipefail

NAMESPACE="${1:-demo}"
NAME="cpu-burn"

echo "Creating CPU burn pod in namespace: ${NAMESPACE}"
kubectl run "${NAME}" -n "${NAMESPACE}" --image=busybox --restart=Never -- sh -c 'while true; do :; done'

echo
echo "When done:"
echo "kubectl delete pod ${NAME} -n ${NAMESPACE}"
