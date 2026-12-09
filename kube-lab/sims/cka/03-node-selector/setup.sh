fresh_ns place
kubectl label node w1 tier- >/dev/null 2>&1
kubectl -n place run placed --image=nginx >/dev/null
say "pod place/placed created"
