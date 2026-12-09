expect_eq "w1 is Ready" "True" kubectl get node w1 -o jsonpath='{.status.conditions[?(@.type=="Ready")].status}'
