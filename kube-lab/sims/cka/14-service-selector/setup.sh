kubectl get ns web >/dev/null 2>&1 || kubectl create ns web >/dev/null
kubectl -n web delete pod webone --ignore-not-found >/dev/null
kubectl -n web delete svc webone-svc --ignore-not-found >/dev/null
kubectl -n web run webone --image=nginx --port=80 >/dev/null
kubectl -n web create service nodeport webone-svc --tcp=80:80 >/dev/null
say "pod web/webone and service web/webone-svc created"
