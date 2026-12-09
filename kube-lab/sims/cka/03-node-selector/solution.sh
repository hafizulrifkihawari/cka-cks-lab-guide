kubectl label node w1 tier=edge
kubectl -n place get pod placed -o yaml > placed.yaml
# add under spec:   nodeSelector: { tier: edge }
kubectl -n place replace --force -f placed.yaml
kubectl -n place get pod placed -o wide
