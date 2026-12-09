count() { kubectl -n mock get pods -l "$1" --no-headers 2>/dev/null | wc -l | tr -d ' '; }
expect_eq "M5 the 3 penguin pods remain" "3" count owner=penguin
expect_absent "M5 no gopher pods remain" "kubectl -n mock get pod m05-pod-1" -- \
  sh -c "kubectl -n mock get pods -l owner=gopher --no-headers 2>/dev/null | grep -q ."
