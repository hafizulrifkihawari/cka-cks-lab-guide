kubectl -n prod-a get rolebindings -o wide
kubectl -n prod-a edit role ops-role        # verbs: get, list, watch
kubectl -n prod-a edit role ops-sa-role     # verbs: get, list
kubectl -n prod-a auth can-i create pods --as=amy --as-group=ops
kubectl -n prod-a auth can-i create pods --as=system:serviceaccount:prod-a:ops-bot
