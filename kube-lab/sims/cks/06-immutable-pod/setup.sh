kubectl get ns prod-b >/dev/null 2>&1 || kubectl create ns prod-b >/dev/null
kubectl -n prod-b delete pod frozen --ignore-not-found >/dev/null
say "namespace prod-b is ready"
