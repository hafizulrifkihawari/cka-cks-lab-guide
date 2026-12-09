kubectl -n triage describe pod web-1 | tail -5     # FailedScheduling: no node has disktype=nvme
kubectl get nodes --show-labels
vim ~/sim/cka-01/web.yaml       # delete the nodeSelector block; image: nginx:1.27-alpine
kubectl -n triage replace --force -f ~/sim/cka-01/web.yaml
kubectl -n triage get pod web-1 -w
