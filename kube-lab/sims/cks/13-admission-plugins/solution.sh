sudo grep admission /etc/kubernetes/manifests/kube-apiserver.yaml
sudo grep -- '--enable-admission-plugins=' /etc/kubernetes/manifests/kube-apiserver.yaml \
  | sed 's/.*=//' | tr ',' '\n' > /tmp/cks-13-enabled.txt
sudo vim /etc/kubernetes/manifests/kube-apiserver.yaml
#  - --enable-admission-plugins=NodeRestriction,AlwaysPullImages
#  - --disable-admission-plugins=DefaultStorageClass
kubectl run t --image=nginx --image-pull-policy=IfNotPresent --dry-run=server -o yaml | grep imagePullPolicy
