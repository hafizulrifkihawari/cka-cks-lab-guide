sudo mkdir -p /etc/kubernetes/audit /var/log/kubernetes/audit
cat <<'EOF' | sudo tee /etc/kubernetes/audit/cks-12-policy.yaml
apiVersion: audit.k8s.io/v1
kind: Policy
omitStages: [RequestReceived]
rules:
- level: Metadata
  resources: [ { group: "", resources: [secrets] } ]
- level: Request
  resources: [ { group: "", resources: [configmaps] } ]
- level: Metadata
EOF
sudo vim /etc/kubernetes/manifests/kube-apiserver.yaml
#  - --audit-policy-file=/etc/kubernetes/audit/cks-12-policy.yaml
#  - --audit-log-path=/var/log/kubernetes/audit/cks-12.log
#  - --audit-log-maxage=3
#  - --audit-log-maxsize=50
#  - --audit-log-maxbackup=5
#  plus the two hostPath volumes and volumeMounts, as in cks-07
