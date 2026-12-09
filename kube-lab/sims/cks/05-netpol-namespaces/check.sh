ip() { kubectl -n "$1" get pod web -o jsonpath='{.status.podIP}'; }
reach() { kubectl -n "$1" run "p-$RANDOM" --rm -i --restart=Never --image=busybox --labels="$2" \
  --command -- wget -qO- -T3 "http://$3/" >/dev/null 2>&1; }
PB=$(ip prod-b); DV=$(ip dev-ns)
if reach prod-a workgroup=dev "$PB"; then pass "prod-a dev pods reach prod-b"; else fail "prod-a dev pods reach prod-b"; fi
# A blocked probe proves nothing unless the pod exists, so the target IP must be known.
if [ -n "$PB" ] && ! reach prod-a workgroup=ops "$PB"; then pass "prod-a ops pods cannot reach prod-b"; else fail "prod-a ops pods cannot reach prod-b"; fi
if [ -n "$DV" ] && ! reach prod-a workgroup=dev "$DV"; then pass "prod-a cannot reach dev-ns"; else fail "prod-a cannot reach dev-ns"; fi
if [ -n "$DV" ] && ! reach prod-b workgroup=dev "$DV"; then pass "prod-b cannot reach dev-ns"; else fail "prod-b cannot reach dev-ns"; fi
EXCEPT=$(kubectl -n dev-ns get netpol -o jsonpath='{range .items[*].spec.ingress[*].from[*]}{.ipBlock.except}{end}' 2>/dev/null)
MISSING=""
while read -r a; do
  [ -n "$a" ] || continue
  case "$EXCEPT" in *"$a/32"*) ;; *) MISSING="$MISSING $a" ;; esac
done <~/sim/cks-05/example-ips.txt
if [ -n "$EXCEPT" ] && [ -z "$MISSING" ]; then pass "dev-ns excludes every example.com address"; else fail "dev-ns excludes every example.com address (missing:${MISSING:- all})"; fi
