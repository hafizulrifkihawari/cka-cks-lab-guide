fresh_ns audit
kubectl delete clusterrole pod-crud --ignore-not-found >/dev/null
kubectl delete clusterrolebinding pod-crud --ignore-not-found >/dev/null
rm -f /tmp/cka-13-token
say "namespace audit is empty"
