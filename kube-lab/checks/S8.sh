# CKS lab S8: default deny in namespace netsec
expect "NetworkPolicy default-deny exists" kubectl -n netsec get netpol default-deny
reach() { kubectl -n netsec run "p-$RANDOM" --rm -i --restart=Never --image=busybox $1 \
  --command -- wget -qO- -T3 http://web >/dev/null 2>&1; }
if reach "--labels=role=client"; then pass "a role=client pod reaches web"; else fail "a role=client pod reaches web"; fi
if kubectl -n netsec get pod web >/dev/null 2>&1 && ! reach ""; then pass "other pods cannot reach web"; else fail "other pods cannot reach web"; fi
