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
kubectl -n store set volume deploy/shelf --add --name=review \
  --type=persistentVolumeClaim --claim-name=reviewpvc --mount-path=/newvol
kubectl -n store rollout status deploy/shelf
kubectl -n store exec deploy/shelf -- sh -c 'echo ok > /newvol/proof.txt'
