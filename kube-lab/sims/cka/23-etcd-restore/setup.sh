install_etcd_tools
fresh_ns ledger
kubectl -n ledger create configmap balance --from-literal=amount=1000 >/dev/null
sudo mkdir -p /opt/backup
sudo ETCDCTL_API=3 etcdctl snapshot save /opt/backup/ledger.db \
  --endpoints=https://127.0.0.1:2379 --cacert=/etc/kubernetes/pki/etcd/ca.crt \
  --cert=/etc/kubernetes/pki/etcd/server.crt --key=/etc/kubernetes/pki/etcd/server.key >/dev/null
kubectl delete ns ledger --wait=true >/dev/null
say "snapshot saved, then namespace ledger deleted"
