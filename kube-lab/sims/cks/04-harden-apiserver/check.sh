M=/etc/kubernetes/manifests/kube-apiserver.yaml
AUTHZ=$(sudo grep -o -- '--authorization-mode=[^ ]*' $M)
case "$AUTHZ" in *Node*RBAC*|*RBAC*Node*) pass "authorization is Node,RBAC" ;; *) fail "authorization is Node,RBAC (got $AUTHZ)" ;; esac
expect "NodeRestriction is on" sh -c "sudo grep -- '--enable-admission-plugins=' $M | grep -q NodeRestriction"
expect "profiling is off" sudo grep -q -- '--profiling=false' $M
expect_eq "anonymous cannot list secrets" "no" kubectl auth can-i list secrets -A --as=system:anonymous
