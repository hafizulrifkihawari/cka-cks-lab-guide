sudo cp /etc/kubernetes/manifests/kube-apiserver.yaml /root/kube-apiserver.yaml.before-cka-22
sudo sed -i 's#--etcd-servers=https://127.0.0.1:2379#--etcd-servers=https://127.0.0.1:2381#' \
  /etc/kubernetes/manifests/kube-apiserver.yaml
say "kubectl will stop answering in a few seconds"
