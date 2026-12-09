fresh_ns budget
cat <<'EOF' | kubectl -n budget apply -f - >/dev/null
apiVersion: v1
kind: Pod
metadata: { name: hungry }
spec:
  volumes:
  - name: cache
    emptyDir: { medium: Memory, sizeLimit: 128Mi }
  containers:
  - name: fill
    image: busybox
    command: ["sh", "-c", "rm -f /cache/fill; dd if=/dev/zero of=/cache/fill bs=1M count=80 && sleep 3600"]
    volumeMounts: [ { name: cache, mountPath: /cache } ]
    resources:
      requests: { cpu: 250m, memory: 32Mi }
      limits:   { cpu: 300m, memory: 64Mi }
EOF
rm -f /tmp/cka-04-requests.txt
say "pod budget/hungry created"
