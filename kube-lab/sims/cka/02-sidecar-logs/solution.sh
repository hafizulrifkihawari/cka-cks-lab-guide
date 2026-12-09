kubectl -n relay get pods                          # 0/2 or 1/2, restarts climbing
kubectl -n relay logs deploy/relay -c logger       # sh: tial: not found
kubectl -n relay describe pod -l app=relay | grep Readiness   # probes port 8080, nginx listens on 80
kubectl -n relay edit deploy relay                 # command: tail -F ... ; readinessProbe port: 80
kubectl -n relay rollout status deploy/relay
POD_IP=$(kubectl -n relay get pod -l app=relay -o jsonpath='{.items[0].status.podIP}')
curl -s "$POD_IP" >/dev/null
kubectl -n relay logs deploy/relay -c logger | tail -1 > /tmp/cka-02-log.txt
