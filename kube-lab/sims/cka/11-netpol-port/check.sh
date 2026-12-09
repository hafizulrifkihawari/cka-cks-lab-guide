expect_eq "netblock selects app=api" "api" jp vault netpol/netblock '{.spec.podSelector.matchLabels.app}'
ip_of() { kubectl -n vault get pods -l "app=$1" -o jsonpath='{.items[0].status.podIP}'; }
reach() { kubectl -n vault run "probe-$RANDOM" --rm -i --restart=Never --image=busybox --command -- \
  wget -qO- -T3 "http://$1:$2/" >/dev/null 2>&1; }
API=$(ip_of api); BY=$(ip_of bystander)
if [ -n "$API" ] && reach "$API" 80; then pass "api answers on port 80"; else fail "api answers on port 80"; fi
if [ -n "$API" ] && ! reach "$API" 8080; then pass "api port 8080 is blocked"; else fail "api port 8080 is blocked"; fi
if [ -n "$BY" ] && reach "$BY" 8080; then pass "bystander is not affected"; else fail "bystander is not affected"; fi
