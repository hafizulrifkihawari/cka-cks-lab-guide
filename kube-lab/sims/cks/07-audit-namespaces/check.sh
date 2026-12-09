M=/etc/kubernetes/manifests/kube-apiserver.yaml
L=/var/log/kubernetes/audit/cks-07.log
expect "the API server uses the policy file" sudo grep -q -- '--audit-policy-file=/etc/kubernetes/audit/cks-07-policy.yaml' $M
expect "the API server writes the log file" sudo grep -q -- "--audit-log-path=$L" $M
expect "Secret probe create is logged at Metadata" sh -c \
  "sudo cat $L | jq -c 'select(.objectRef.resource==\"secrets\" and .objectRef.namespace==\"prod-a\" and .objectRef.name==\"probe\" and .verb==\"create\" and .level==\"Metadata\")' | grep -q ."
kubectl -n dev-ns create configmap audit-test-$RANDOM --from-literal=a=b >/dev/null 2>&1
kubectl -n default create configmap audit-noise-$RANDOM --from-literal=a=b >/dev/null 2>&1
sleep 3
expect "dev-ns events are logged at RequestResponse" sh -c \
  "sudo cat $L | jq -c 'select(.objectRef.namespace==\"dev-ns\" and .level==\"RequestResponse\")' | grep -q ."
expect_absent "other namespaces are not logged" "sudo test -s $L" -- sh -c \
  "sudo cat $L | jq -c 'select(.objectRef.namespace==\"default\")' | grep -q ."
