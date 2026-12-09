expect "the API server answers /readyz" kubectl get --raw /readyz
expect "the manifest points at etcd port 2379" sudo grep -q -- '--etcd-servers=https://127.0.0.1:2379' /etc/kubernetes/manifests/kube-apiserver.yaml
