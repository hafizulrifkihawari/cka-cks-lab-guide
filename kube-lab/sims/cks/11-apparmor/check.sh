expect_eq "writer is Running" "Running" jp guard pod/writer '{.status.phase}'
expect_eq "the pod uses cks-11-guard" "Localhost cks-11-guard" \
  sh -c "kubectl -n guard get pod writer -o jsonpath='{.spec.containers[0].securityContext.appArmorProfile.type} {.spec.containers[0].securityContext.appArmorProfile.localhostProfile}{.spec.securityContext.appArmorProfile.type} {.spec.securityContext.appArmorProfile.localhostProfile}' | xargs"
expect "the process runs under the profile" sh -c "kubectl -n guard exec writer -- cat /proc/1/attr/current | grep -q cks-11-guard"
expect_absent "a write outside /tmp is denied" "kubectl -n guard exec writer -- true" -- \
  kubectl -n guard exec writer -- touch /root/x
expect "a write in /tmp works" kubectl -n guard exec writer -- touch /tmp/y
expect "the profile file is in /etc/apparmor.d" sudo grep -rqs 'profile cks-11-guard' /etc/apparmor.d
