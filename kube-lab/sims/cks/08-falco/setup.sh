fresh_ns dev-ns
kubectl -n dev-ns run bait --image=busybox --overrides='{"spec":{"nodeName":"cks-cp"}}' -- sleep 3600 >/dev/null
rm -f /tmp/cks-08-falco.txt
say "pod dev-ns/bait runs on cks-cp"
