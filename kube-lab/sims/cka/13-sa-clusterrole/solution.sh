kubectl -n audit create serviceaccount inspector
cat <<'EOF' | kubectl apply -f -
apiVersion: rbac.authorization.k8s.io/v1
kind: ClusterRole
metadata: { name: pod-crud }
rules:
- apiGroups: ["*"]
  resources: [pods]
  verbs: [create, delete, list]
EOF
kubectl create clusterrolebinding pod-crud --clusterrole=pod-crud --serviceaccount=audit:inspector
kubectl -n audit create token inspector > /tmp/cka-13-token
