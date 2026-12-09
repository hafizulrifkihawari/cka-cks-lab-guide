cat <<'EOF' | kubectl -n vault apply -f -
apiVersion: networking.k8s.io/v1
kind: NetworkPolicy
metadata: { name: netblock }
spec:
  podSelector: { matchLabels: { app: api } }
  policyTypes: [Ingress]          # no ingress rules: everything in is blocked
EOF
# test, then open port 80 only:
kubectl -n vault patch netpol netblock --type=merge -p \
  '{"spec":{"ingress":[{"ports":[{"protocol":"TCP","port":80}]}]}}'
API=$(kubectl -n vault get pod -l app=api -o jsonpath='{.items[0].status.podIP}')
kubectl -n vault run t --rm -it --image=busybox --restart=Never -- wget -qO- -T3 $API:80
