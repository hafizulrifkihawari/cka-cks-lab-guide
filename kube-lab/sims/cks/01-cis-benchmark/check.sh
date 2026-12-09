K=/var/lib/kubelet/config.yaml
expect_eq "kubelet anonymous auth is off" "false" sh -c "sudo grep -A1 'anonymous:' $K | awk '/enabled/{print \$2}'"
expect_eq "kubelet authorization mode is Webhook" "Webhook" sh -c "sudo awk '/^authorization:/{f=1} f&&/mode:/{print \$2; exit}' $K"
expect "the API server sets --profiling=false" sudo grep -q -- '--profiling=false' /etc/kubernetes/manifests/kube-apiserver.yaml
expect_eq "cks-cp is Ready" "True" kubectl get node cks-cp -o jsonpath='{.status.conditions[?(@.type=="Ready")].status}'
