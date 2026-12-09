# Lab J1: Helm, namespace pkg
REVS=$(kubectl -n pkg get secrets -l owner=helm,name=web --no-headers 2>/dev/null | wc -l | tr -d ' ')
if [ "${REVS:-0}" -ge 3 ]; then pass "release 'web' has 3 or more revisions"; else fail "release 'web' has 3 or more revisions (got ${REVS:-0})"; fi
expect_eq "rollback restored 1 replica" "1" jp pkg deploy/web-podinfo '{.spec.replicas}'
