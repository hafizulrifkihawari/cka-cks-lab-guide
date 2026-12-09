expect_eq "ConfigMap ledger/balance is back" "1000" jp ledger cm/balance '{.data.amount}'
expect "every node is Ready" all_nodes_ready
