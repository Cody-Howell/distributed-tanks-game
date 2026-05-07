# Kubernetes manifests

These manifests deploy the project to a Kubernetes cluster with:
- Backend Deployment + ClusterIP Service (HTTP) + Headless Service (Erlang node clustering)
- Frontend Deployment + Service
- Nginx Proxy Deployment + Service + ConfigMap
- Single Frontend Ingress (all traffic routed through nginx proxy)

## Backend Clustering Architecture

Uses `Cluster.Strategy.Kubernetes.DNS` from libcluster to auto-discover Erlang nodes:
- **backend-headless** (Headless Service) - Exposes all pod IPs for libcluster discovery
- **backend** (ClusterIP) - Routes external HTTP traffic to backend pods on port 4000
- **RELEASE_NODE** set to `backend@$(POD_IP)` - Unique node name per pod
- **Polling interval** - 5 seconds (configurable in config/runtime.exs)

## 1) Update placeholders

Replace placeholders in these files:
- `REPLACE_WITH_DOCKERHUB_USERNAME` in `backend-deployment.yaml` and `frontend-deployment.yaml`

No cluster host placeholder replacement is required.

If you deploy using GitHub Actions (`.github/workflows/build-and-push.yml`), this replacement is done automatically from the `DOCKERHUB_USERNAME` secret during the deploy step.

## 2) Create backend secret

```bash
kubectl -n cttanks create secret generic backend-secrets \
  --from-literal=SECRET_KEY_BASE="$(openssl rand -base64 48)" \
  --from-literal=RELEASE_COOKIE="distributed_secret_cookie_123"
```

## 3) Deploy

```bash
kubectl -n cttanks apply -f kube/backend-deployment.yaml
kubectl -n cttanks apply -f kube/backend-service.yaml
kubectl -n cttanks apply -f kube/backend-headless-service.yaml
kubectl -n cttanks apply -f kube/frontend-deployment.yaml
kubectl -n cttanks apply -f kube/frontend-service.yaml
kubectl -n cttanks apply -f kube/nginx-configmap.yaml
kubectl -n cttanks apply -f kube/nginx-deployment.yaml
kubectl -n cttanks apply -f kube/nginx-service.yaml
kubectl -n cttanks apply -f kube/frontend-ingress.yaml
```

Backend currently deploys with `replicas: 2`.

## 4) Verify

```bash
kubectl get pods
kubectl get svc
kubectl get ingress
```

## HTTP-only troubleshooting

If the browser still auto-opens `https://tanks.codyhowell.dev` after switching to HTTP-only manifests, clear HSTS and site data for the domain in your browser. Previously cached HSTS rules can force HTTPS even when your cluster serves only HTTP.

## Notes

- The GitHub Actions workflow in `.github/workflows/build-and-push.yml` builds and pushes:
  - `DOCKERHUB_USERNAME/distributedfinalproject-frontend`
  - `DOCKERHUB_USERNAME/distributedfinalproject-backend`
- Required repository secrets:
  - `DOCKERHUB_USERNAME`
  - `DOCKERHUB_TOKEN`
