if ! command -v trivy >/dev/null; then
  say "installing trivy v0.77.0"
  curl -sfL https://raw.githubusercontent.com/aquasecurity/trivy/main/contrib/install.sh \
    | sudo sh -s -- -b /usr/local/bin v0.77.0 >/dev/null
fi
fresh_ns scan
kubectl -n scan create deployment legacy --image=nginx:1.19 >/dev/null
kubectl -n scan create deployment edge --image=nginx:1.27-alpine >/dev/null
kubectl -n scan create deployment tools --image=busybox:1.37 -- sleep 3600 >/dev/null
rm -f /tmp/cks-09-critical.txt
say "deployments legacy, edge and tools run in namespace scan"
