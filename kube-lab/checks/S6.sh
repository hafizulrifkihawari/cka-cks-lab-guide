# CKS lab S6: Pod Security Admission
expect_eq "namespace hard enforces restricted" "restricted" \
  kubectl get ns hard -o jsonpath='{.metadata.labels.pod-security\.kubernetes\.io/enforce}'
expect_absent "a plain nginx pod is refused in hard" "kubectl get ns hard" -- \
  kubectl -n hard run "plain-$RANDOM" --image=nginx --dry-run=server
expect_eq "pod tight runs as uid 10001" "10001" kubectl -n hard exec tight -- id -u
