fresh_ns triage
D=$(sim_files cka-01)
cat >"$D/web.yaml" <<'EOF'
apiVersion: v1
kind: Pod
metadata:
  name: web-1
  labels: { app: web-1 }
spec:
  nodeSelector:
    disktype: nvme
  containers:
  - name: web
    image: nginx:1.27-alpnie
    ports:
    - containerPort: 80
EOF
kubectl -n triage apply -f "$D/web.yaml" >/dev/null
say "pod triage/web-1 created from $D/web.yaml"
