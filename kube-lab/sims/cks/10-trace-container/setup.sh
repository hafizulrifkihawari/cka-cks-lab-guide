command -v strace >/dev/null || sudo DEBIAN_FRONTEND=noninteractive apt-get install -y -q strace >/dev/null
fresh_ns watch
kubectl -n watch run traced --image=nginx --overrides='{"spec":{"nodeName":"cks-cp"}}' >/dev/null
kubectl -n watch wait --for=condition=Ready pod/traced --timeout=120s >/dev/null
rm -f /tmp/cks-10-trace.txt
say "pod watch/traced runs on cks-cp"
