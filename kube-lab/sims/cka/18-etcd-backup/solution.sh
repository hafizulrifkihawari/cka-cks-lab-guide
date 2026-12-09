sudo grep -E 'listen-client|cert-file|key-file|trusted-ca' /etc/kubernetes/manifests/etcd.yaml
sudo mkdir -p /opt/backup
sudo ETCDCTL_API=3 etcdctl snapshot save /opt/backup/etcd-cka.db \
  --endpoints=https://127.0.0.1:2379 \
  --cacert=/etc/kubernetes/pki/etcd/ca.crt \
  --cert=/etc/kubernetes/pki/etcd/server.crt \
  --key=/etc/kubernetes/pki/etcd/server.key
sudo etcdutl snapshot status /opt/backup/etcd-cka.db -w table | sudo tee /opt/backup/etcd-cka.status
