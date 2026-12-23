# RCA: High CPU in one API pod
Owner: Abhinraj K

## Impact
One of two API pods ran at its 300m CPU limit. Other pods showed normal CPU.

## Timeline (UTC, 23 Dec)
- 01:10:38 CPU stress started
- 01:13:39 AppHighCPU firing (detected in 181s)
- 01:16:19 mitigation: pod deleted
- 01:16:22 recovered

## 5 Whys
1. Why was CPU high? A busy-loop process ran inside the pod.
2. Why could it run? Anyone with kubectl exec access can start processes.
3. Why did it use only 300m? The CPU limit contained it.
4. Why did it need manual action? CPU load does not fail the health probes.
5. Why no automatic scaling? No autoscaler is configured.

## Corrective actions
| Action | Owner | Due |
|---|---|---|
| Restrict pods/exec with RBAC | Abhinraj K | 30 Dec 2026 |
| Add a HorizontalPodAutoscaler | Abhinraj K | 30 Dec 2026 |
| Add an Alertmanager receiver | Abhinraj K | 30 Dec 2026 |
