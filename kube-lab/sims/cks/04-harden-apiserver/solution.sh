cat ~/sim/cks-04/weaken.sh
sudo vim /etc/kubernetes/manifests/kube-apiserver.yaml
#   - --authorization-mode=Node,RBAC
#   - --enable-admission-plugins=NodeRestriction
#   - --profiling=false
watch sudo crictl ps --name kube-apiserver
kubectl auth can-i list secrets -A --as=system:anonymous      # no
