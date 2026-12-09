kubectl -n diner create secret generic todaysdish --from-literal=main=rendang
kubectl -n diner create deployment kitchen --image=nginx
kubectl -n diner set volume deploy/kitchen --add --name=food --type=secret \
  --secret-name=todaysdish --mount-path=/food/
kubectl -n diner exec -it deploy/kitchen -- bash -c 'ls /food; cat /food/main'
