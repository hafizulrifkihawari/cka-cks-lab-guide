# CKS lab S4: OPA Gatekeeper
expect "Gatekeeper is running" kubectl -n gatekeeper-system rollout status deploy/gatekeeper-controller-manager --timeout=5s
expect "constraint ns-must-have-owner exists" kubectl get k8srequiredlabels ns-must-have-owner
expect_absent "a namespace without owner is denied" "kubectl get k8srequiredlabels ns-must-have-owner" -- \
  kubectl create namespace "no-owner-$RANDOM" --dry-run=server
expect_absent "a non-registry.k8s.io image is denied in locked" "kubectl get k8sallowedrepos only-k8s-registry" -- \
  kubectl -n locked run "bad-$RANDOM" --image=nginx --dry-run=server
expect "a registry.k8s.io image is allowed in locked" \
  kubectl -n locked run "good-$RANDOM" --image=registry.k8s.io/pause:3.10 --dry-run=server
