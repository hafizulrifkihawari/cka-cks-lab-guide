expect_eq "manual runs on w1" "w1 Running" jp default pod/manual '{.spec.nodeName} {.status.phase}'
expect_absent "the scheduler did not place manual" "kubectl get pod manual" -- \
  sh -c "kubectl get events --field-selector involvedObject.name=manual,reason=Scheduled --no-headers 2>/dev/null | grep -q ."
expect "the scheduler pod runs again" kubectl -n kube-system wait --for=condition=Ready pod -l component=kube-scheduler --timeout=10s
