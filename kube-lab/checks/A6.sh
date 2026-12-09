# Lab A6: ReplicaSet orphan and adopt, namespace lab
expect_eq "replicaset 'rs-one' has 2 ready pods" "2" jp lab rs/rs-one '{.status.readyReplicas}'
ISO=$(kubectl -n lab get pods -l app=isolated -o name 2>/dev/null | head -1)
if [ -n "$ISO" ]; then pass "a pod has label app=isolated"; else fail "a pod has label app=isolated"; fi
if [ -n "$ISO" ] && [ -z "$(kubectl -n lab get "$ISO" -o jsonpath='{.metadata.ownerReferences}')" ]; then
  pass "the isolated pod has no owner"
else
  fail "the isolated pod has no owner"
fi
