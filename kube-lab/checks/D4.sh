# Lab D4: NFS PersistentVolume, namespace lab
expect_eq "pvc-nfs is Bound" "Bound" jp lab pvc/pvc-nfs '{.status.phase}'
expect_eq "pvc-nfs uses pv-nfs" "pv-nfs" jp lab pvc/pvc-nfs '{.spec.volumeName}'
expect_eq "nfs-web has 2 ready pods" "2" jp lab deploy/nfs-web '{.status.readyReplicas}'
expect_eq "the pods read the shared file" "shared from cp" \
  kubectl -n lab exec deploy/nfs-web -- cat /usr/share/nginx/html/hello.txt
