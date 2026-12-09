sudo mkdir -p /etc/kubernetes/audit /var/log/kubernetes/audit
cat <<'EOF' | sudo tee /etc/kubernetes/audit/cks-07-policy.yaml
apiVersion: audit.k8s.io/v1
kind: Policy
omitStages: [RequestReceived]
rules:
- level: RequestResponse
  namespaces: [dev-ns]
- level: Metadata
  namespaces: [prod-a]
  verbs: [create, update, patch, delete]
  resources: [ { group: "", resources: [secrets] } ]
- level: None
EOF
sudo vim /etc/kubernetes/manifests/kube-apiserver.yaml
#  - --audit-policy-file=/etc/kubernetes/audit/cks-07-policy.yaml
#  - --audit-log-path=/var/log/kubernetes/audit/cks-07.log
#  volumeMounts:  { name: audit-policy, mountPath: /etc/kubernetes/audit, readOnly: true }
#                 { name: audit-log,    mountPath: /var/log/kubernetes/audit }
#  volumes:       hostPath /etc/kubernetes/audit (Directory), /var/log/kubernetes/audit (DirectoryOrCreate)
kubectl -n prod-a create secret generic probe --from-literal=x=y
sudo tail -1 /var/log/kubernetes/audit/cks-07.log | jq .
