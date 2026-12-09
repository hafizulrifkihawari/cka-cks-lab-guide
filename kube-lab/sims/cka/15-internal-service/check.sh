expect_eq "webtwo is Running" "Running" jp web pod/webtwo '{.status.phase}'
expect_eq "webtwo-svc is ClusterIP" "ClusterIP" jp web svc/webtwo-svc '{.spec.type}'
CIP=$(jp web svc/webtwo-svc '{.spec.clusterIP}')
expect "webtwo-svc returns the whoami page" sh -c "curl -s -m 5 http://$CIP/ | grep -q 'Hostname: webtwo'"
