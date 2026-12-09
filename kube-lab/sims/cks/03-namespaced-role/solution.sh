kubectl -n prod-b create role pod-watcher --verb=list,watch --resource=pods
kubectl -n prod-b create rolebinding maya-pod-watcher --role=pod-watcher --user=maya
kubectl auth can-i --list -n prod-b --as=maya
