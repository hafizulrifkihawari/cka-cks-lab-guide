# Lab D5: ResourceQuota on storage, namespace small
expect_eq "quota allows 2 PVCs" "2" jp small quota/storage-cap '{.status.hard.persistentvolumeclaims}'
expect_eq "exactly 2 PVCs exist" "2" sh -c 'kubectl -n small get pvc --no-headers 2>/dev/null | wc -l | tr -d " "'
expect_absent "claim-3 was refused" "kubectl -n small get pvc claim-1" -- kubectl -n small get pvc claim-3
