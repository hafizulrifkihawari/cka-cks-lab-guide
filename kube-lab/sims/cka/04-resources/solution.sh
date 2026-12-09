kubectl -n budget get pod hungry -o jsonpath='{.spec.containers[0].resources}{"\n"}'
echo "cpu=250m memory=32Mi" > /tmp/cka-04-requests.txt
kubectl -n budget describe pod hungry | grep -A3 'Last State'     # OOMKilled
kubectl -n budget get pod hungry -o yaml > hungry.yaml
# limits: cpu 500m; memory 96Mi (64Mi is killed; the container fills 80Mi)
kubectl -n budget replace --force -f hungry.yaml
