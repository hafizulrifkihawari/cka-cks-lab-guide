M=/etc/kubernetes/manifests/kube-apiserver.yaml
expect "the file lists NodeRestriction" grep -qx 'NodeRestriction' /tmp/cks-13-enabled.txt
expect "AlwaysPullImages is on" sh -c "sudo grep -- '--enable-admission-plugins=' $M | grep -q AlwaysPullImages"
expect "DefaultStorageClass is off" sh -c "sudo grep -- '--disable-admission-plugins=' $M | grep -q DefaultStorageClass"
expect_eq "a pod gets imagePullPolicy Always" "Always" sh -c \
  "kubectl run apt-$RANDOM --image=nginx --image-pull-policy=IfNotPresent --dry-run=server -o jsonpath='{.spec.containers[0].imagePullPolicy}'"
expect_eq "a PVC gets no default class" "dsc-test/" sh -c "cat <<'EOF' | kubectl apply --dry-run=server -o jsonpath='{.metadata.name}/{.spec.storageClassName}' -f -
apiVersion: v1
kind: PersistentVolumeClaim
metadata: { name: dsc-test }
spec:
  accessModes: [ReadWriteOnce]
  resources: { requests: { storage: 1Gi } }
EOF"
