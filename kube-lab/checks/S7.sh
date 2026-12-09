# CKS lab S7: audit and encryption at rest
M=/etc/kubernetes/manifests/kube-apiserver.yaml
expect "the API server writes an audit log" sudo grep -q -- '--audit-log-path=' $M
expect "the audit log has events" sudo sh -c 'test -s /var/log/kubernetes/audit/audit.log'
expect "the API server uses an encryption config" sudo grep -q -- '--encryption-provider-config=' $M
E="sudo ETCDCTL_API=3 etcdctl --endpoints=https://127.0.0.1:2379 --cacert=/etc/kubernetes/pki/etcd/ca.crt --cert=/etc/kubernetes/pki/etcd/server.crt --key=/etc/kubernetes/pki/etcd/server.key"
N="enc-check-$RANDOM"
kubectl create secret generic "$N" --from-literal=k=v >/dev/null 2>&1
expect "a new Secret is encrypted in etcd" sh -c "$E get /registry/secrets/default/$N | grep -aq 'k8s:enc:'"
kubectl delete secret "$N" >/dev/null 2>&1
expect "Secret 'before' was rewritten encrypted" sh -c "$E get /registry/secrets/default/before | grep -aq 'k8s:enc:'"
