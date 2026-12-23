#!/bin/bash
source "$(dirname "$0")/wait-alert.sh"
SECONDS=0
echo "$(date -u +%T) Injecting bad startup config"
kubectl -n app patch configmap app-config --type merge -p '{"data":{"GUNICORN_CMD_ARGS":"--bad-option"}}'
kubectl -n app rollout restart deploy/api
wait_alert AppCrashLoop
kubectl -n app get pods
read -p "Take screenshots, then press Enter to recover..."
echo "$(date -u +%T) Removing bad config"
kubectl -n app patch configmap app-config --type json -p '[{"op":"remove","path":"/data/GUNICORN_CMD_ARGS"}]'
kubectl -n app rollout restart deploy/api
kubectl -n app rollout status deploy/api
echo "$(date -u +%T) Recovered"
