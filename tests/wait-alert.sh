# Usage: wait_alert AlertName
wait_alert() {
  until curl -s localhost:9090/api/v1/alerts | python3 -c "import sys,json; sys.exit(not any(a['labels']['alertname']=='$1' and a['state']=='firing' for a in json.load(sys.stdin)['data']['alerts']))"; do sleep 10; done
  echo "$(date -u +%T) ALERT FIRING: $1 (detected after ${SECONDS}s)"
}
