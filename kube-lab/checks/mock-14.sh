expect_eq "M14 /tmp/m14-fqdn has the full name" "m13-svc.mock.svc.cluster.local" \
  sh -c "sed 's/\.$//' /tmp/m14-fqdn 2>/dev/null | tr -d '[:space:]'"
