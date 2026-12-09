kubectl get ns web >/dev/null 2>&1 || kubectl create ns web >/dev/null
kubectl -n web delete pod webtwo --ignore-not-found >/dev/null
kubectl -n web delete svc webtwo-svc --ignore-not-found >/dev/null
say "namespace web is ready"
