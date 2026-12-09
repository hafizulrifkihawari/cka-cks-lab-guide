expect_eq "M16 m16-direct is on w1 and Running" "w1 Running" jp mock pod/m16-direct '{.spec.nodeName} {.status.phase}'
expect_absent "M16 the scheduler did not place it" "kubectl -n mock get pod m16-direct" -- \
  sh -c "kubectl -n mock get events --field-selector involvedObject.name=m16-direct,reason=Scheduled --no-headers 2>/dev/null | grep -q ."
