cat <<'EOF' | kubectl apply -f -
apiVersion: networking.k8s.io/v1
kind: NetworkPolicy
metadata: { name: from-prod-a-dev, namespace: prod-b }
spec:
  podSelector: { matchLabels: { workgroup: dev } }
  policyTypes: [Ingress]
  ingress:
  - from:
    - namespaceSelector: { matchLabels: { kubernetes.io/metadata.name: prod-a } }
      podSelector: { matchLabels: { workgroup: dev } }
EOF
# dev-ns: allow the outside world except example.com, and except the pod network
EXC=$(sed 's#$#/32#' ~/sim/cks-05/example-ips.txt | paste -sd, -)
cat <<EOF | kubectl apply -f -
apiVersion: networking.k8s.io/v1
kind: NetworkPolicy
metadata: { name: guard, namespace: dev-ns }
spec:
  podSelector: {}
  policyTypes: [Ingress]
  ingress:
  - from:
    - ipBlock:
        cidr: 0.0.0.0/0
        except: [10.244.0.0/16, ${EXC}]     # the pod network, then example.com
EOF
