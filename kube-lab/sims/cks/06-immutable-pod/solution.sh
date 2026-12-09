cat <<'EOF' | kubectl apply -f -
apiVersion: v1
kind: Pod
metadata: { name: frozen, namespace: prod-b }
spec:
  containers:
  - name: web
    image: nginx
    securityContext:
      readOnlyRootFilesystem: true
      allowPrivilegeEscalation: false
      privileged: false
    volumeMounts:                      # nginx writes only to these two places
    - { name: cache, mountPath: /var/cache/nginx }
    - { name: run,   mountPath: /var/run }
  volumes:
  - { name: cache, emptyDir: {} }
  - { name: run,   emptyDir: {} }
EOF
kubectl -n prod-b logs frozen | head        # the entrypoint skips its config edits on a read-only file system
kubectl -n prod-b exec frozen -- touch /x   # Read-only file system
