kubectl get ns web >/dev/null 2>&1 || kubectl create ns web >/dev/null
kubectl -n web get pod webone >/dev/null 2>&1 || kubectl -n web run webone --image=nginx --port=80 --labels=site=webone >/dev/null
kubectl -n web get svc webone-svc >/dev/null 2>&1 || kubectl -n web expose pod webone --name=webone-svc --port=80 --selector=site=webone >/dev/null
kubectl -n web get pod webtwo >/dev/null 2>&1 || kubectl -n web run webtwo --image=traefik/whoami --port=80 >/dev/null
kubectl -n web get svc webtwo-svc >/dev/null 2>&1 || kubectl -n web expose pod webtwo --name=webtwo-svc --port=80 >/dev/null
kubectl -n web label pod webone site=webone --overwrite >/dev/null
kubectl -n web set selector svc webone-svc site=webone >/dev/null
kubectl -n web patch svc webone-svc -p '{"spec":{"type":"ClusterIP"}}' >/dev/null
say "web/webone-svc and web/webtwo-svc are ready"
