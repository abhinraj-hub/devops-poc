# DevOps PoC: k3s, Helm, GitHub Actions, Prometheus, Grafana, Loki

## Architecture
```mermaid
flowchart LR
  Dev -->|push to main| GHA[GitHub Actions: build]
  GHA --> GHCR[(ghcr.io)]
  GHA --> R[Self-hosted runner: helm deploy]
  subgraph VM[EC2 VM running k3s]
    R
    T[Traefik ingress] --> F[frontend nginx] --> A[api x2] --> DB[(Postgres)]
    P[Prometheus] -->|scrape| A
    PT[Promtail] --> L[Loki]
    G[Grafana] --> P
    G --> L
  end
  GHCR --> VM
```

## Setup
1. EC2 m7i-flex.large, Amazon Linux 2023, 30 GB, public subnet.
2. `curl -sfL https://get.k3s.io | sh -`, then install git and Helm and copy /etc/rancher/k3s/k3s.yaml to ~/.kube/config.
3. Create secrets (never stored in Git):
   - `kubectl create ns app`
   - `kubectl -n app create secret generic db-secret --from-literal=password=<DB_PASSWORD>`
   - `kubectl create ns monitoring`
   - `kubectl -n monitoring create secret generic grafana-admin --from-literal=admin-user=admin --from-literal=admin-password=<PASSWORD>`
4. Add the prometheus-community and grafana Helm repos, then:
   - `helm upgrade --install mon prometheus-community/kube-prometheus-stack -n monitoring -f monitoring/prometheus-values.yaml`
   - `helm upgrade --install loki grafana/loki-stack -n monitoring -f monitoring/loki-values.yaml`
5. Register a self-hosted runner. A push to main builds and deploys.

## Viewing
- App: `curl http://localhost/api/visits` on the VM, or port 80 if allowed in the security group.
- Grafana: `kubectl -n monitoring port-forward --address 0.0.0.0 svc/mon-grafana 3000:80`, then http://<VM_IP>:3000 (port 3000 open to your IP only).
- Alerts: Explore > Prometheus > `ALERTS{namespace="app"}`.
- Logs: Explore > Loki > `{namespace="app"}`.
- Dashboards: Service Health and cluster metrics. To import, use Dashboards > New > Import and upload a file from monitoring/dashboards/.
- Scrape config, alert and recording rules: monitoring/prometheus-values.yaml. Loki and Promtail: monitoring/loki-values.yaml.

## Failure tests
- `bash tests/simulate-crashloop.sh`
- `bash tests/simulate-high-cpu.sh`

Both need Prometheus forwarded: `kubectl -n monitoring port-forward svc/mon-kube-prometheus-stack-prometheus 9090:9090 &`

## Teardown
`helm uninstall app -n app; helm uninstall mon loki -n monitoring; /usr/local/bin/k3s-uninstall.sh`, then remove the runner and terminate the EC2 instance.

## Assumptions and deviations
- 2 vCPU / 8 GB (AWS Free Tier options) instead of 4 vCPU / 4 GB; 30 GB disk instead of 40 GB.
- Amazon Linux 2023 instead of Ubuntu 22.04.
- Promtail and loki-stack are deprecated; Grafana Alloy and the current Loki chart are the next step.
- Delivery date: 23 Dec 2026.
