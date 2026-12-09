expect "an IngressClass exists" sh -c "kubectl get ingressclass --no-headers 2>/dev/null | grep -q ."
HOSTS=$(kubectl -n web get ingress -o jsonpath='{range .items[*].spec.rules[*]}{.host}={.http.paths[0].backend.service.name}{" "}{end}' 2>/dev/null)
case "$HOSTS" in *webone.com=webone-svc*) pass "webone.com routes to webone-svc" ;; *) fail "webone.com routes to webone-svc" ;; esac
case "$HOSTS" in *webtwo.org=webtwo-svc*) pass "webtwo.org routes to webtwo-svc" ;; *) fail "webtwo.org routes to webtwo-svc" ;; esac
CTRL=$(kubectl get svc -A -l 'app.kubernetes.io/component=controller' -o jsonpath='{.items[0].spec.clusterIP}' 2>/dev/null)
[ -n "$CTRL" ] || CTRL=$(kubectl get svc -A -l 'app.kubernetes.io/name=traefik' -o jsonpath='{.items[0].spec.clusterIP}' 2>/dev/null)
if [ -z "$CTRL" ]; then
  fail "found the controller Service (label app.kubernetes.io/component=controller or name=traefik)"
else
  expect "Host webone.com returns nginx" sh -c "curl -s -m 5 -H 'Host: webone.com' http://$CTRL/ | grep -qi 'welcome to nginx'"
  expect "Host webtwo.org returns whoami" sh -c "curl -s -m 5 -H 'Host: webtwo.org' http://$CTRL/ | grep -q 'Hostname: webtwo'"
fi
