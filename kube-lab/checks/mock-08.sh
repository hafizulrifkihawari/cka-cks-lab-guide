expect_eq "M8 m07-kitchen is back on image nginx" "nginx" jp mock deploy/m07-kitchen '{.spec.template.spec.containers[0].image}'
REV=$(jp mock deploy/m07-kitchen '{.metadata.annotations.deployment\.kubernetes\.io/revision}')
if [ "${REV:-0}" -ge 3 ]; then pass "M8 the rollout history shows an update and a rollback"; else fail "M8 the rollout history shows an update and a rollback (revision ${REV:-none})"; fi
