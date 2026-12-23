# RCA: API CrashLoopBackOff
Owner: Abhinraj K

## Impact
The new API pod crashed repeatedly and the rollout stalled. The two old pods stayed Running and Ready.

## Timeline (UTC)
- 22 Dec 11:23:01 bad option added to app-config, API restarted
- 22 Dec 11:24:41 AppCrashLoop firing (detected in 100s)
- 23 Dec ~01:10 bad option removed, rollout completed (01:10:11)

## 5 Whys
1. Why did the pod crash? Gunicorn exited: unrecognized arguments --bad-option.
2. Why did it get that argument? GUNICORN_CMD_ARGS was added to the ConfigMap.
3. Why was it accepted? The ConfigMap was patched directly on the cluster.
4. Why was there no check? Manual changes bypass Git and the pipeline.
5. Why did it stay broken overnight? Alerts have no notification receiver, and no one was watching.

## Corrective actions
| Action | Owner | Due |
|---|---|---|
| Add an Alertmanager email or Slack receiver | Abhinraj K | 30 Dec 2026 |
| Change config only through Git and Helm | Abhinraj K | 30 Dec 2026 |
| Deploy with --atomic for automatic rollback | Abhinraj K | 30 Dec 2026 |
