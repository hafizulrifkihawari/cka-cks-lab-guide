kubectl apply -f https://raw.githubusercontent.com/kubernetes/ingress-nginx/controller-v1.15.1/deploy/static/provider/baremetal/deploy.yaml
kubectl -n ingress-nginx rollout status deploy/ingress-nginx-controller
kubectl -n web create ingress two-sites --class=nginx \
  --rule="webone.com/*=webone-svc:80" --rule="webtwo.org/*=webtwo-svc:80"
CTRL=$(kubectl -n ingress-nginx get svc ingress-nginx-controller -o jsonpath='{.spec.clusterIP}')
curl -s -H 'Host: webone.com' http://$CTRL/ | grep title
curl -s -H 'Host: webtwo.org' http://$CTRL/ | grep Hostname
