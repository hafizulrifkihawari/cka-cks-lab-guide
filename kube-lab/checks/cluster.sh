# Lab V: the cluster is built and healthy.
not_ready() { kubectl get nodes --no-headers | awk '$2!="Ready"' | grep -q .; }
if not_ready; then fail "every node is Ready"; else pass "every node is Ready"; fi
expect "the API server answers /readyz" kubectl get --raw /readyz
expect "CoreDNS is available" kubectl -n kube-system rollout status deploy/coredns --timeout=5s
expect "Calico runs on every node" kubectl -n kube-system rollout status ds/calico-node --timeout=5s
expect "metrics-server returns node metrics" kubectl top nodes
expect_eq "local-path is the default StorageClass" "true" \
  kubectl get sc local-path \
  -o jsonpath='{.metadata.annotations.storageclass\.kubernetes\.io/is-default-class}'
