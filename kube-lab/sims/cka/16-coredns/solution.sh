kubectl run t --rm -it --image=busybox:1.36 --restart=Never -- nslookup kubernetes.default   # NXDOMAIN
kubectl -n kube-system logs deploy/coredns | tail
kubectl -n kube-system edit cm coredns        # 'kubernetes cluster.lokal' -> 'kubernetes cluster.local'
kubectl -n kube-system rollout restart deploy/coredns
kubectl run t --rm -it --image=busybox:1.36 --restart=Never -- nslookup kubernetes.default.svc.cluster.local
echo 10.96.0.1 > /tmp/cka-16-dns.txt
