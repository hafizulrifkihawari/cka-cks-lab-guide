expect_eq "w1 has label tier=edge" "edge" kubectl get node w1 -o jsonpath='{.metadata.labels.tier}'
expect_eq "placed uses nodeSelector tier=edge" "edge" jp place pod/placed '{.spec.nodeSelector.tier}'
expect_eq "placed runs on w1" "w1 Running" jp place pod/placed '{.spec.nodeName} {.status.phase}'
