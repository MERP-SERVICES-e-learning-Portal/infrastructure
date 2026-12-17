#!/usr/bin/env bash
set -euo pipefail

echo "Bootstrapping MERP k3s Platform Add-ons..."

helm repo add ingress-nginx https://kubernetes.github.io/ingress-nginx
helm repo add jetstack https://charts.jetstack.io
helm repo add cnpg https://cloudnative-pg.github.io/charts
helm repo add bitnami https://charts.bitnami.com/bitnami
helm repo add prometheus-community https://prometheus-community.github.io/helm-charts
helm repo update

# 1. NGINX Ingress Controller (DaemonSet with Cloudflare CF-Connecting-IP support)
helm upgrade --install ingress-nginx ingress-nginx/ingress-nginx \
  --namespace ingress-nginx --create-namespace \
  -f k8s/platform/ingress-nginx-values.yaml

# 2. cert-manager + Let's Encrypt ClusterIssuer
helm upgrade --install cert-manager jetstack/cert-manager \
  --namespace cert-manager --create-namespace \
  --set crds.enabled=true
kubectl apply -f k8s/platform/cert-issuer.yaml

# 3. CloudNativePG Operator + HA PostgreSQL Cluster (1 Primary + 2 Read Replicas + PgBouncer)
helm upgrade --install cnpg cnpg/cloudnative-pg \
  --namespace cnpg-system --create-namespace
kubectl apply -f k8s/base/namespace.yaml
kubectl apply -f k8s/platform/postgres-cluster.yaml

# 4. Redis (Cache & BullMQ Queues)
helm upgrade --install merp-redis bitnami/redis \
  --namespace merp-platform \
  --set architecture=replication \
  --set replica.replicaCount=2

# 5. Prometheus + Grafana + Alertmanager + MERP Alert Rules
helm upgrade --install monitoring prometheus-community/kube-prometheus-stack \
  --namespace monitoring --create-namespace
kubectl apply -f k8s/monitoring/merp-alerts.yaml

echo "Cluster platform add-ons installed! Next: create real merp-secrets and run kubectl apply -k k8s/overlays/prod"
