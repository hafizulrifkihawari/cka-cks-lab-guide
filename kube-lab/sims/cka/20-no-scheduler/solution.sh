kubectl run manual --image=busybox --overrides='{"spec":{"nodeName":"w1"}}' -- sleep 3600
kubectl get pod manual -o wide
ls /etc/kubernetes/                         # kube-scheduler.yaml.off
sudo mv /etc/kubernetes/kube-scheduler.yaml.off /etc/kubernetes/manifests/kube-scheduler.yaml
kubectl -n kube-system get pods -l component=kube-scheduler -w
kubectl run sched-test --image=busybox -- sleep 60 && kubectl get pod sched-test -o wide
