WANT=$(jp relay deploy/relay '{.spec.replicas}')
expect_eq "relay has every replica ready" "${WANT:-x}" jp relay deploy/relay '{.status.readyReplicas}'
expect_eq "relay still has 2 containers" "2" sh -c \
  "kubectl -n relay get deploy relay -o jsonpath='{.spec.template.spec.containers[*].name}' | wc -w | tr -d ' '"
expect "the log line is in /tmp/cka-02-log.txt" grep -q '"GET / HTTP/1.1" 200' /tmp/cka-02-log.txt
