expect_eq "storefront-lb is a LoadBalancer" "LoadBalancer" jp shop svc/storefront-lb '{.spec.type}'
IP=$(jp shop svc/storefront-lb '{.status.loadBalancer.ingress[0].ip}')
if [ -n "$IP" ]; then pass "storefront-lb has an external IP ($IP)"; else fail "storefront-lb has an external IP"; fi
expect_eq "/tmp/cka-10-ip.txt holds that IP" "${IP:-none}" sh -c "tr -d '[:space:]' </tmp/cka-10-ip.txt"
expect "the external IP serves nginx" sh -c "curl -s -m 5 http://${IP:-0.0.0.0}/ | grep -qi 'welcome to nginx'"
