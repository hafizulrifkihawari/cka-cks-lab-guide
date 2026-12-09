expect_eq "menu is back on nginx:1.27" "nginx:1.27" jp rollout deploy/menu '{.spec.template.spec.containers[0].image}'
REV=$(jp rollout deploy/menu '{.metadata.annotations.deployment\.kubernetes\.io/revision}')
if [ "${REV:-0}" -ge 3 ]; then pass "the history shows an update and a rollback"; else fail "the history shows an update and a rollback (revision ${REV:-none})"; fi
expect "every menu pod runs nginx:1.27" sh -c \
  "! kubectl -n rollout get pods -l app=menu -o jsonpath='{.items[*].spec.containers[0].image}' | tr ' ' '\n' | grep -v '^nginx:1.27$' | grep -q ."
