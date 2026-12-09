expect "the Corefile serves cluster.local" sh -c \
  "kubectl -n kube-system get cm coredns -o jsonpath='{.data.Corefile}' | grep -q 'kubernetes cluster.local '"
expect "a pod resolves kubernetes.default" kubectl run "dns-$RANDOM" --rm -i --restart=Never --image=busybox:1.36 \
  --command -- nslookup kubernetes.default.svc.cluster.local
KIP=$(kubectl get svc kubernetes -o jsonpath='{.spec.clusterIP}' 2>/dev/null)
expect_eq "/tmp/cka-16-dns.txt has the Service IP" "${KIP:-unknown}" \
  sh -c "tr -d '[:space:]' </tmp/cka-16-dns.txt"
