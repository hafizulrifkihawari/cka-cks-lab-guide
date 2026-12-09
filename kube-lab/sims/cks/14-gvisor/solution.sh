cat <<'EOF' | kubectl apply -f -
apiVersion: node.k8s.io/v1
kind: RuntimeClass
metadata: { name: gvisor }
handler: runsc
---
apiVersion: v1
kind: Pod
metadata: { name: sandboxed, namespace: sandbox }
spec:
  runtimeClassName: gvisor
  containers: [ { name: web, image: nginx } ]
EOF
kubectl -n sandbox exec sandboxed -- dmesg | tee /tmp/cks-14-dmesg.txt     # "Starting gVisor..."
kubectl -n sandbox exec sandboxed -- uname -r                              # not the host kernel
