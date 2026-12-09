if ! kubectl get ns metallb-system >/dev/null 2>&1; then
  say "installing MetalLB v0.16.2"
  kubectl apply -f https://raw.githubusercontent.com/metallb/metallb/v0.16.2/config/manifests/metallb-native.yaml >/dev/null
  kubectl -n metallb-system rollout status deploy/controller --timeout=180s >/dev/null
fi
NET=$(cp_ip); NET=${NET%.*}
for i in $(seq 1 20); do
  cat <<EOF | kubectl apply -f - >/dev/null 2>&1 && break
apiVersion: metallb.io/v1beta1
kind: IPAddressPool
metadata: { name: lab-pool, namespace: metallb-system }
spec:
  addresses: [ "$NET.240-$NET.250" ]
---
apiVersion: metallb.io/v1beta1
kind: L2Advertisement
metadata: { name: lab-l2, namespace: metallb-system }
EOF
  sleep 5
done
fresh_ns shop
rm -f /tmp/cka-10-ip.txt
say "MetalLB hands out $NET.240-$NET.250"
