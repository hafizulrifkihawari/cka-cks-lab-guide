sudo etcdutl snapshot restore /opt/backup/ledger.db --data-dir /var/lib/etcd-restored
sudo sed -i 's#path: /var/lib/etcd$#path: /var/lib/etcd-restored#' /etc/kubernetes/manifests/etcd.yaml
# the kubelet restarts etcd with the old data; wait, then:
watch sudo crictl ps --name etcd
kubectl -n ledger get cm balance
