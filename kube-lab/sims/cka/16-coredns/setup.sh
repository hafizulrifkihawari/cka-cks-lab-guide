kubectl -n kube-system get cm coredns -o yaml | sed 's/kubernetes cluster.local /kubernetes cluster.lokal /' \
  | kubectl apply -f - >/dev/null
kubectl -n kube-system rollout restart deploy/coredns >/dev/null
kubectl -n kube-system rollout status deploy/coredns --timeout=120s >/dev/null
rm -f /tmp/cka-16-dns.txt
say "DNS is broken"
