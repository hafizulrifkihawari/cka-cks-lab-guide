# Lab H: cluster upgraded to 1.35.2
expect_eq "the API server runs v1.35.2" "v1.35.2" \
  sh -c "kubectl version -o json | jq -r .serverVersion.gitVersion"
for n in $(kubectl get nodes -o name); do
  expect_eq "${n#node/} kubelet is v1.35.2" "v1.35.2" kubectl get "$n" -o jsonpath='{.status.nodeInfo.kubeletVersion}'
  expect_eq "${n#node/} is schedulable" "" kubectl get "$n" -o jsonpath='{.spec.unschedulable}'
done
