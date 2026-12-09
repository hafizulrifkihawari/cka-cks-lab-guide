kubectl -n web run webtwo --image=traefik/whoami --port=80
kubectl -n web expose pod webtwo --name=webtwo-svc --port=80
curl -s $(kubectl -n web get svc webtwo-svc -o jsonpath='{.spec.clusterIP}')
