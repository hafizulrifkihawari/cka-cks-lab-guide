fresh_ns vault
for app in api bystander; do
cat <<EOF | kubectl -n vault apply -f - >/dev/null
apiVersion: apps/v1
kind: Deployment
metadata: { name: $app }
spec:
  replicas: 1
  selector: { matchLabels: { app: $app } }
  template:
    metadata: { labels: { app: $app } }
    spec:
      containers:
      - name: web
        image: nginx
      - name: admin
        image: registry.k8s.io/e2e-test-images/agnhost:2.47
        args: ["netexec", "--http-port=8080"]
EOF
done
kubectl -n vault rollout status deploy/api --timeout=180s >/dev/null
kubectl -n vault rollout status deploy/bystander --timeout=180s >/dev/null
say "deployments vault/api and vault/bystander are ready"
