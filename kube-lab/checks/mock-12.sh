SA=system:serviceaccount:mock:m12-bot
expect "M12 ServiceAccount m12-bot exists" kubectl -n mock get sa m12-bot
for v in create delete list; do expect_eq "M12 m12-bot can $v pods in all namespaces" "yes" kubectl auth can-i "$v" pods -A --as=$SA; done
expect_eq "M12 m12-bot cannot get pods" "no" kubectl auth can-i get pods -A --as=$SA
expect_eq "M12 m12-bot cannot list secrets" "no" kubectl auth can-i list secrets -A --as=$SA
expect_eq "M12 /tmp/m12-token holds one line" "1" sh -c 'grep -c . /tmp/m12-token 2>/dev/null'
SERVER=$(kubectl config view --minify -o jsonpath='{.clusters[0].cluster.server}')
WHO=$(kubectl --kubeconfig=/dev/null --server="$SERVER" --certificate-authority=/etc/kubernetes/pki/ca.crt \
  --token="$(cat /tmp/m12-token 2>/dev/null)" auth whoami -o jsonpath='{.status.userInfo.username}' 2>/dev/null)
expect_eq "M12 the token logs in as m12-bot" "$SA" echo "$WHO"
