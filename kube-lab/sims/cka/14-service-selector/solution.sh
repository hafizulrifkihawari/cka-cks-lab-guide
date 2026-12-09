kubectl -n web get endpointslices -l kubernetes.io/service-name=webone-svc   # no endpoints
kubectl -n web label pod webone site=webone
kubectl -n web set selector svc webone-svc site=webone
kubectl -n web get svc webone-svc        # note the 3xxxx port
# Mac: curl http://$(multipass info w1 | awk '/IPv4/{print $2}'):<nodePort>
kubectl -n web patch svc webone-svc -p '{"spec":{"type":"ClusterIP"}}'
curl -s $(kubectl -n web get svc webone-svc -o jsonpath='{.spec.clusterIP}') | grep title
