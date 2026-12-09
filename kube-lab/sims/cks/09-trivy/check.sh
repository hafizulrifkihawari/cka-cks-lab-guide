expect_absent "legacy (nginx:1.19) is deleted" "kubectl -n scan get deploy tools" -- kubectl -n scan get deploy legacy
expect "tools (busybox) still runs" kubectl -n scan get deploy tools
expect "the file lists nginx:1.19" grep -qx 'nginx:1.19' /tmp/cks-09-critical.txt
expect "the file does not list busybox:1.37" sh -c "test -s /tmp/cks-09-critical.txt && ! grep -q busybox /tmp/cks-09-critical.txt"
