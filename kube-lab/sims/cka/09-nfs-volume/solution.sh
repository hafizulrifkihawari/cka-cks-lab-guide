cat <<EOF | kubectl apply -f -
apiVersion: v1
kind: PersistentVolume
metadata: { name: reviewvol }
spec:
  capacity: { storage: 200Mi }
  accessModes: [ReadWriteMany]
  persistentVolumeReclaimPolicy: Retain
  storageClassName: ""
  nfs: { server: $(hostname -I | awk '{print $1}'), path: /srv/nfs/review }
---
apiVersion: v1
kind: PersistentVolumeClaim
metadata: { name: reviewpvc, namespace: store }
spec:
  accessModes: [ReadWriteMany]
  storageClassName: ""
  volumeName: reviewvol
  resources: { requests: { storage: 200Mi } }
EOF
kubectl -n store patch deploy shelf -p '{"spec":{"template":{"spec":{"volumes":[{"name":"review","persistentVolumeClaim":{"claimName":"reviewpvc"}}],"containers":[{"name":"nginx","volumeMounts":[{"name":"review","mountPath":"/newvol"}]}]}}}}'
kubectl -n store rollout status deploy/shelf
kubectl -n store exec deploy/shelf -- sh -c 'echo ok > /newvol/proof.txt'
