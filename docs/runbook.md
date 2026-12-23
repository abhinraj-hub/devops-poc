# Runbook (namespace: app)
Start with: `kubectl -n app get pods` and `kubectl -n app logs <pod> --previous`

- Restart: `kubectl -n app rollout restart deploy/api`
- Scale: `kubectl -n app scale deploy/api --replicas=3`
- Rollback: `helm -n app history app`, then `helm -n app rollback app <REVISION>`
- CrashLoop: read the logs, fix the config in Git, redeploy.
- High CPU: `kubectl top pods -n app`, then delete the busy pod.
- Failover: the API has 2 replicas. The database and VM are single points of failure.
- Node down: start the EC2 instance, check `systemctl status k3s`, restart port-forwards.
