fresh_ns secure
cat <<'EOF' | kubectl -n secure apply -f - >/dev/null
apiVersion: v1
kind: Pod
metadata: { name: securityreview }
spec:
  securityContext:
    runAsNonRoot: true
    runAsUser: 3000
  volumes:
  - name: config
    emptyDir: {}
  initContainers:
  - name: prepare
    image: busybox
    securityContext: { runAsUser: 0, runAsNonRoot: false }
    command: ["sh", "-c", "echo listen=8080 > /config/app.conf; chown 1500:1500 /config/app.conf; chmod 600 /config/app.conf"]
    volumeMounts: [ { name: config, mountPath: /config } ]
  containers:
  - name: app
    image: busybox
    command: ["sh", "-c", "cat /config/app.conf && sleep 3600"]
    volumeMounts: [ { name: config, mountPath: /config } ]
EOF
say "pod secure/securityreview created"
