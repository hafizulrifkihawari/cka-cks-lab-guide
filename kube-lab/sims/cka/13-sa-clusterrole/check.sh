SA=system:serviceaccount:audit:inspector
expect "ServiceAccount inspector exists" kubectl -n audit get sa inspector
expect_eq "pod-crud covers all API groups" "*" kubectl get clusterrole pod-crud -o jsonpath='{.rules[0].apiGroups[*]}'
for v in create delete list; do expect_eq "inspector can $v pods everywhere" "yes" kubectl auth can-i "$v" pods -A --as=$SA; done
expect_eq "inspector cannot get pods" "no" kubectl auth can-i get pods -A --as=$SA
expect_eq "the token file has one line" "1" sh -c 'grep -c . /tmp/cka-13-token'
SERVER=$(kubectl config view --minify -o jsonpath='{.clusters[0].cluster.server}')
WHO=$(kubectl --kubeconfig=/dev/null --server="$SERVER" --certificate-authority=/etc/kubernetes/pki/ca.crt \
  --token="$(cat /tmp/cka-13-token 2>/dev/null)" auth whoami -o jsonpath='{.status.userInfo.username}' 2>/dev/null)
expect_eq "the token logs in as inspector" "$SA" echo "$WHO"
