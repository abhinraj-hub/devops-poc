#!/bin/bash
source "$(dirname "$0")/wait-alert.sh"
POD=$(kubectl -n app get pod -l app=api -o jsonpath='{.items[0].metadata.name}')
SECONDS=0
echo "$(date -u '+%F %T') Starting CPU stress in $POD"
kubectl -n app exec $POD -- timeout 600 python -c "open('/proc/1/fd/1','w').write('CPU stress test started\n')
while True: pass" &
wait_alert AppHighCPU
kubectl top pods -n app
read -p "Take screenshots, then press Enter to recover..."
echo "$(date -u '+%F %T') Mitigation: restarting $POD"
kubectl -n app delete pod $POD
kubectl -n app rollout status deploy/api
echo "$(date -u '+%F %T') Recovered"
kubectl -n app get pods
