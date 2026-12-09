# Lab A8: Custom Resource Definition
expect "CRD backups.lab.example.com exists" kubectl get crd backups.lab.example.com
expect_eq "backup 'nightly' keeps 7 copies" "7" jp lab backup/nightly '{.spec.retain}'
expect_absent "the invalid backup 'broken' was refused" \
  "kubectl -n lab get backup nightly" -- kubectl -n lab get backup broken
