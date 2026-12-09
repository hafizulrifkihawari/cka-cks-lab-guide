expect_eq "webone-svc selects site=webone" "webone" jp web svc/webone-svc '{.spec.selector.site}'
expect_eq "webone has label site=webone" "webone" jp web pod/webone '{.metadata.labels.site}'
expect_eq "webone-svc is ClusterIP" "ClusterIP" jp web svc/webone-svc '{.spec.type}'
CIP=$(jp web svc/webone-svc '{.spec.clusterIP}')
expect "the cluster IP serves nginx" sh -c "curl -s -m 5 http://$CIP/ | grep -qi 'welcome to nginx'"
