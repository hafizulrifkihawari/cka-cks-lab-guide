count() { kubectl -n zoo get pods -l "$1" --no-headers 2>/dev/null | wc -l | tr -d ' '; }
expect_eq "the 3 penguin pods remain" "3" count mascot=penguin
expect_absent "no gopher pods remain" "kubectl -n zoo get pod pet-1" -- \
  sh -c "kubectl -n zoo get pods -l mascot=gopher --no-headers 2>/dev/null | grep -q ."
