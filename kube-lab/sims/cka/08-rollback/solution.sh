kubectl -n rollout set image deploy/menu nginx=nginx:1.26-alpine
kubectl -n rollout rollout status deploy/menu
kubectl -n rollout get pods -o jsonpath='{.items[*].spec.containers[0].image}{"\n"}'
kubectl -n rollout rollout undo deploy/menu
kubectl -n rollout rollout history deploy/menu
