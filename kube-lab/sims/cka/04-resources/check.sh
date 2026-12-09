expect_eq "the requests file is right" "cpu=250m memory=32Mi" sh -c "tr -s ' \n' ' ' </tmp/cka-04-requests.txt | sed 's/ $//'"
expect_eq "CPU limit is 500m" "500m" jp budget pod/hungry '{.spec.containers[0].resources.limits.cpu}'
expect_eq "memory limit is 96Mi" "96Mi" jp budget pod/hungry '{.spec.containers[0].resources.limits.memory}'
STARTED=$(jp budget pod/hungry '{.status.containerStatuses[0].state.running.startedAt}')
if [ -n "$STARTED" ] && [ $(( $(date +%s) - $(date -d "$STARTED" +%s) )) -ge 60 ]; then
  pass "hungry has run for a minute or more"
else
  fail "hungry has run for a minute or more (wait, then check again)"
fi
