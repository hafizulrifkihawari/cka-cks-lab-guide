expect_eq "M15 m15-ing uses class nginx" "nginx" jp mock ingress/m15-ing '{.spec.ingressClassName}'
expect_eq "M15 web.lab goes to m13-svc:80" "web.lab m13-svc 80" \
  jp mock ingress/m15-ing '{.spec.rules[0].host} {.spec.rules[0].http.paths[0].backend.service.name} {.spec.rules[0].http.paths[0].backend.service.port.number}'
