expect_eq "M9 m09-pv is 200Mi" "200Mi" kubectl get pv m09-pv -o jsonpath='{.spec.capacity.storage}'
expect_eq "M9 m09-claim is Bound to m09-pv" "Bound m09-pv" jp mock pvc/m09-claim '{.status.phase} {.spec.volumeName}'
expect_eq "M9 m07-kitchen mounts the claim" "m09-claim" \
  jp mock deploy/m07-kitchen '{.spec.template.spec.volumes[?(@.persistentVolumeClaim)].persistentVolumeClaim.claimName}'
expect "M9 the mount path is /data" sh -c \
  "kubectl -n mock get deploy m07-kitchen -o jsonpath='{.spec.template.spec.containers[0].volumeMounts[*].mountPath}' | grep -qw /data"
