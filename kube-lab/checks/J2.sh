# Lab J2: Kustomize overlay, namespace pkg
expect_eq "prod-web runs 3 replicas" "3" jp pkg deploy/prod-web '{.spec.replicas}'
expect_eq "prod-web uses nginx:1.27" "nginx:1.27" jp pkg deploy/prod-web '{.spec.template.spec.containers[0].image}'
CM=$(jp pkg deploy/prod-web '{.spec.template.spec.containers[0].envFrom[0].configMapRef.name}')
case "$CM" in prod-web-config-*) pass "the ConfigMap name has a hash suffix" ;; *) fail "the ConfigMap name has a hash suffix (got '$CM')" ;; esac
expect_eq "ENV is prod" "prod" jp pkg "cm/$CM" '{.data.ENV}'
