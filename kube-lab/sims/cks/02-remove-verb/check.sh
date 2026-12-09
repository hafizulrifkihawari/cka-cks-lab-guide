G="--as=amy --as-group=ops"
SA="--as=system:serviceaccount:prod-a:ops-bot"
expect_eq "group ops cannot create pods" "no" kubectl -n prod-a auth can-i create pods $G
expect_eq "group ops cannot create deployments" "no" kubectl -n prod-a auth can-i create deployments.apps $G
expect_eq "group ops can still list pods" "yes" kubectl -n prod-a auth can-i list pods $G
expect_eq "group ops can still watch deployments" "yes" kubectl -n prod-a auth can-i watch deployments.apps $G
expect_eq "ops-bot cannot create pods" "no" kubectl -n prod-a auth can-i create pods $SA
expect_eq "ops-bot can still list pods" "yes" kubectl -n prod-a auth can-i list pods $SA
