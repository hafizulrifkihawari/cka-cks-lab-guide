U=--as=maya
expect_eq "maya can list pods in prod-b" "yes" kubectl -n prod-b auth can-i list pods $U
expect_eq "maya can watch pods in prod-b" "yes" kubectl -n prod-b auth can-i watch pods $U
expect_eq "maya cannot get one pod in prod-b" "no" kubectl -n prod-b auth can-i get pods $U
expect_eq "maya cannot delete pods in prod-b" "no" kubectl -n prod-b auth can-i delete pods $U
expect_eq "maya cannot list pods in default" "no" kubectl -n default auth can-i list pods $U
expect_eq "maya cannot list secrets in prod-b" "no" kubectl -n prod-b auth can-i list secrets $U
