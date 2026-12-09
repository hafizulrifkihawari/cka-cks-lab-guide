# Lab B7: LimitRange, namespace limits
expect "LimitRange 'defaults' exists" kubectl -n limits get limitrange defaults
expect_eq "pod 'plain' got the default CPU limit" "500m" jp limits pod/plain '{.spec.containers[0].resources.limits.cpu}'
expect_eq "pod 'plain' got the default memory request" "64Mi" jp limits pod/plain '{.spec.containers[0].resources.requests.memory}'
expect_absent "pod 'greedy' was refused" \
  "kubectl -n limits get pod plain" -- kubectl -n limits get pod greedy
