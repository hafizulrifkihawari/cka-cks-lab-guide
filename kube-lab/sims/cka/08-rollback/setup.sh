fresh_ns rollout
kubectl -n rollout create deployment menu --image=nginx:1.27 --replicas=2 >/dev/null
kubectl -n rollout rollout status deploy/menu --timeout=120s >/dev/null
say "deployment rollout/menu runs nginx:1.27"
