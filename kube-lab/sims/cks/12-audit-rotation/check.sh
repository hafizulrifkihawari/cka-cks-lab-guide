M=/etc/kubernetes/manifests/kube-apiserver.yaml
L=/var/log/kubernetes/audit/cks-12.log
for f in "--audit-policy-file=/etc/kubernetes/audit/cks-12-policy.yaml" "--audit-log-path=$L" \
  "--audit-log-maxage=3" "--audit-log-maxsize=50" "--audit-log-maxbackup=5"; do
  expect "the API server has $f" sudo grep -q -- "$f" $M
done
N=$RANDOM
kubectl create secret generic "s12-$N" --from-literal=a=b >/dev/null 2>&1
kubectl create configmap "c12-$N" --from-literal=a=b >/dev/null 2>&1
kubectl get namespaces >/dev/null 2>&1
sleep 3
lvl() { sudo cat $L | jq -r "select(.objectRef.resource==\"$1\" and .objectRef.name==\"$2\" and .verb==\"create\") | .level" | sort -u; }
expect_eq "a Secret create is logged at Metadata" "Metadata" lvl secrets "s12-$N"
expect_eq "a ConfigMap create is logged at Request" "Request" lvl configmaps "c12-$N"
expect "a namespace list is logged at Metadata" sh -c \
  "sudo cat $L | jq -c 'select(.objectRef.resource==\"namespaces\" and .verb==\"list\" and .level==\"Metadata\")' | grep -q ."
