expect_eq "ConfigMap ledger/balance is back" "1000" jp ledger cm/balance '{.data.amount}'
not_ready() { kubectl get nodes --no-headers | awk '$2!="Ready"' | grep -q .; }
if not_ready; then fail "every node is Ready"; else pass "every node is Ready"; fi
