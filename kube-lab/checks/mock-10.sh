expect_eq "M10 m10-guard selects app=m10-api" "m10-api" jp mock netpol/m10-guard '{.spec.podSelector.matchLabels.app}'
IP=$(kubectl -n mock get pods -l app=m10-api -o jsonpath='{.items[0].status.podIP}' 2>/dev/null)
probe() {
  kubectl -n mock run "chk-$1-$RANDOM" --rm -i --restart=Never --image=busybox $2 \
    --command -- wget -qO- -T3 "http://$IP" >/dev/null 2>&1
}
if [ -n "$IP" ] && probe a "--labels=role=client"; then pass "M10 a role=client pod reaches port 80"; else fail "M10 a role=client pod reaches port 80"; fi
if [ -n "$IP" ] && ! probe b ""; then pass "M10 other pods are blocked"; else fail "M10 other pods are blocked"; fi
