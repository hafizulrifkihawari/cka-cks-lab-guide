expect_eq "M4 CPU limit is twice the request (500m)" "500m" jp mock pod/m04-hungry '{.spec.containers[0].resources.limits.cpu}'
expect_eq "M4 memory limit is 96Mi" "96Mi" jp mock pod/m04-hungry '{.spec.containers[0].resources.limits.memory}'
STARTED=$(jp mock pod/m04-hungry '{.status.containerStatuses[0].state.running.startedAt}')
if [ -n "$STARTED" ] && [ $(( $(date +%s) - $(date -d "$STARTED" +%s) )) -ge 60 ]; then
  pass "M4 m04-hungry has run for a minute or more"
else
  fail "M4 m04-hungry has run for a minute or more"
fi
