expect_eq "reviewvol is 200Mi NFS" "200Mi /srv/nfs/review" kubectl get pv reviewvol -o jsonpath='{.spec.capacity.storage} {.spec.nfs.path}'
expect_eq "reviewpvc is Bound to reviewvol" "Bound reviewvol" jp store pvc/reviewpvc '{.status.phase} {.spec.volumeName}'
expect_eq "shelf mounts the claim" "reviewpvc" \
  jp store deploy/shelf '{.spec.template.spec.volumes[?(@.persistentVolumeClaim)].persistentVolumeClaim.claimName}'
expect "the mount path is /newvol" sh -c \
  "kubectl -n store get deploy shelf -o jsonpath='{.spec.template.spec.containers[0].volumeMounts[*].mountPath}' | grep -qw /newvol"
expect "proof.txt reached the NFS share" test -f /srv/nfs/review/proof.txt
