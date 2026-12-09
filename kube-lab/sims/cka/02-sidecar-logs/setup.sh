fresh_ns relay
cat <<'EOF' | kubectl -n relay apply -f - >/dev/null
apiVersion: apps/v1
kind: Deployment
metadata: { name: relay }
spec:
  replicas: 1
  selector: { matchLabels: { app: relay } }
  template:
    metadata: { labels: { app: relay } }
    spec:
      volumes:
      - name: logs
        emptyDir: {}
      containers:
      - name: web
        image: nginx:1.27
        ports: [ { containerPort: 80 } ]
        readinessProbe:
          httpGet: { path: /, port: 8080 }
          periodSeconds: 5
        volumeMounts: [ { name: logs, mountPath: /var/log/nginx } ]
      - name: logger
        image: busybox
        command: ["sh", "-c", "tial -F /logs/access.log"]
        volumeMounts: [ { name: logs, mountPath: /logs } ]
EOF
rm -f /tmp/cka-02-log.txt
say "deployment relay/relay created"
