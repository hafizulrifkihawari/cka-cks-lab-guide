kubectl get nodes                                    # connection refused
sudo crictl ps -a --name kube-apiserver              # Exited, many attempts
sudo crictl logs $(sudo crictl ps -a --name kube-apiserver -q | head -1) 2>&1 | tail
# dial tcp 127.0.0.1:2381: connection refused  -> wrong etcd port
sudo grep listen-client /etc/kubernetes/manifests/etcd.yaml     # 2379
sudo sed -i 's#127.0.0.1:2381#127.0.0.1:2379#' /etc/kubernetes/manifests/kube-apiserver.yaml
watch sudo crictl ps --name kube-apiserver
