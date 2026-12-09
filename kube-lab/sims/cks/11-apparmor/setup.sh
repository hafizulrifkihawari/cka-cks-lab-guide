fresh_ns guard
D=$(sim_files cks-11)
cat >"$D/writer.yaml" <<'EOF'
apiVersion: v1
kind: Pod
metadata: { name: writer, namespace: guard }
spec:
  nodeName: cks-cp
  containers:
  - name: app
    image: busybox
    command: ["sh", "-c", "while true; do cat /etc/hostname > /tmp/heartbeat; sleep 5; done"]
EOF
say "pod spec in $D/writer.yaml"
