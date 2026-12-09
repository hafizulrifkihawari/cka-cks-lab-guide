expect_eq "M13 m13-svc is ClusterIP" "ClusterIP" jp mock svc/m13-svc '{.spec.type}'
expect "M13 m13-svc has an endpoint" sh -c \
  "kubectl -n mock get endpointslice -l kubernetes.io/service-name=m13-svc -o jsonpath='{.items[*].endpoints[*].addresses[*]}' | grep -q ."
