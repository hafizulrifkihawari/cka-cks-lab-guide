expect_eq "nap uses busybox" "busybox" jp cron cronjob/nap '{.spec.jobTemplate.spec.template.spec.containers[0].image}'
expect "nap has run at least once" sh -c \
  "[ -n \"\$(kubectl -n cron get cronjob nap -o jsonpath='{.status.lastScheduleTime}')\" ] || kubectl -n cron get jobs --no-headers 2>/dev/null | grep -q ."
read -r M H DOM MON DOW <<<"$(jp cron cronjob/nap '{.spec.schedule}')"
if [ "${DOM:-}" = '*' ] && [ "${MON:-}" = '*' ] && [ "${DOW:-}" = "$(date -u +%w)" ] && [ -n "${H:-}" ]; then
  DIFF=$(( (10#$H * 60 + 10#$M) - ($(date -u +%-H) * 60 + $(date -u +%-M)) ))
  if [ "$DIFF" -ge -30 ] && [ "$DIFF" -le 15 ]; then
    pass "the schedule is weekly, today, about 10 minutes from the task time"
  else
    fail "the schedule time is $DIFF minutes from now"
  fi
else
  fail "the schedule is weekly on today's weekday (got '${M:-} ${H:-} ${DOM:-} ${MON:-} ${DOW:-}')"
fi
