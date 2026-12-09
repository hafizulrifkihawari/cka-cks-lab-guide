expect_eq "Secret todaysdish has main=rendang" "rendang" sh -c \
  "kubectl -n diner get secret todaysdish -o jsonpath='{.data.main}' | base64 -d"
expect_eq "kitchen mounts the Secret" "todaysdish" \
  jp diner deploy/kitchen '{.spec.template.spec.volumes[?(@.secret)].secret.secretName}'
expect_eq "a kitchen pod reads /food/main" "rendang" kubectl -n diner exec deploy/kitchen -- cat /food/main
