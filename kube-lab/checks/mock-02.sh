WANT=$(jp mock deploy/m02-app '{.spec.replicas}')
expect_eq "M2 every m02-app pod is ready" "${WANT:-x}" jp mock deploy/m02-app '{.status.readyReplicas}'
STATES=$(kubectl -n mock get pods -l app=m02-app \
  -o jsonpath='{range .items[*].status.containerStatuses[*]}{.ready}{"\n"}{end}' 2>/dev/null)
if [ -n "$STATES" ] && ! grep -q false <<<"$STATES"; then
  pass "M2 both containers are ready in every pod"
else
  fail "M2 both containers are ready in every pod"
fi
