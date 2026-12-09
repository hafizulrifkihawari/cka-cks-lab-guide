expect_eq "securityreview is Running" "Running" jp secure pod/securityreview '{.status.phase}'
expect_eq "the app reads its config" "listen=8080" kubectl -n secure logs securityreview -c app
UIDNOW=$(kubectl -n secure exec securityreview -c app -- id -u 2>/dev/null)
expect_eq "the app runs as the file owner" "1500" echo "$UIDNOW"
expect_eq "the file mode is still 600" "600" kubectl -n secure exec securityreview -c app -- stat -c %a /config/app.conf
