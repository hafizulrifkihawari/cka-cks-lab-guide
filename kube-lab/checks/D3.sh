# Lab D3: ConfigMap and Secret, namespace lab
expect_eq "pod 'config-demo' is Running" "Running" jp lab pod/config-demo '{.status.phase}'
expect_eq "the Secret is mounted as a file" "s3cr3t-lab" kubectl -n lab exec config-demo -- cat /etc/secret/password
expect_eq "APP_COLOR comes from the ConfigMap" "app-config" \
  jp lab pod/config-demo '{.spec.containers[0].env[?(@.name=="APP_COLOR")].valueFrom.configMapKeyRef.name}'
