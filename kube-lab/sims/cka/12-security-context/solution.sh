kubectl -n secure get pod securityreview         # CrashLoopBackOff
kubectl -n secure logs securityreview -c app     # Permission denied
kubectl -n secure debug securityreview -it --copy-to=dbg --container=app -- sh -c 'ls -ln /config'
kubectl -n secure delete pod dbg
kubectl -n secure get pod securityreview -o yaml > sr.yaml
# pod securityContext: runAsUser: 1500 (keep runAsNonRoot: true)
kubectl -n secure replace --force -f sr.yaml
