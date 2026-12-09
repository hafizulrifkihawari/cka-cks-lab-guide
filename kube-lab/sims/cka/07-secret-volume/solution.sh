kubectl -n diner create secret generic todaysdish --from-literal=main=rendang
kubectl -n diner create deployment kitchen --image=nginx
# kubectl has no 'set volume'; patch, or use kubectl edit
kubectl -n diner patch deploy kitchen -p '{"spec":{"template":{"spec":{"volumes":[{"name":"food","secret":{"secretName":"todaysdish"}}],"containers":[{"name":"nginx","volumeMounts":[{"name":"food","mountPath":"/food/"}]}]}}}}'
kubectl -n diner exec -it deploy/kitchen -- bash -c 'ls /food; cat /food/main'
