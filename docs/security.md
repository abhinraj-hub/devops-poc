# Security notes
- Database and Grafana passwords are Kubernetes Secrets created on the VM, not stored in Git.
- The pipeline uses the built-in GITHUB_TOKEN to push images.
- A NetworkPolicy allows only API pods to reach Postgres.
- The API container runs as a non-root user.
- Grafana uses plain HTTP, so port 3000 is limited to one IP.
- Risks: the self-hosted runner on a public repo has sudo-capable user access and a cluster-admin kubeconfig.
- Not yet done: least-privilege RBAC for the runner, image scanning (for example Trivy), TLS.
