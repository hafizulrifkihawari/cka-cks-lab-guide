expect_eq "M3 m03-pinned runs on w1" "w1" jp mock pod/m03-pinned '{.spec.nodeName}'
expect_eq "M3 m03-pinned uses nodeSelector" "w1" jp mock pod/m03-pinned '{.spec.nodeSelector.kubernetes\.io/hostname}'
