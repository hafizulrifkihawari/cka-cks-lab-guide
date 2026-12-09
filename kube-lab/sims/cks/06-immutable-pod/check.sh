expect_eq "frozen is Running" "Running" jp prod-b pod/frozen '{.status.phase}'
expect_eq "the root filesystem is read-only" "true" jp prod-b pod/frozen '{.spec.containers[0].securityContext.readOnlyRootFilesystem}'
expect_eq "privilege escalation is off" "false" jp prod-b pod/frozen '{.spec.containers[0].securityContext.allowPrivilegeEscalation}'
PRIV=$(jp prod-b pod/frozen '{.metadata.name}:{.spec.containers[0].securityContext.privileged}')
case "$PRIV" in frozen:true|"") fail "the container is not privileged" ;; *) pass "the container is not privileged" ;; esac
expect_absent "a write to the image fails" "kubectl -n prod-b exec frozen -- true" -- \
  kubectl -n prod-b exec frozen -- touch /usr/share/nginx/html/x
IP=$(jp prod-b pod/frozen '{.status.podIP}')
expect "nginx still serves port 80" sh -c "curl -s -m 5 http://$IP/ | grep -qi 'welcome to nginx'"
