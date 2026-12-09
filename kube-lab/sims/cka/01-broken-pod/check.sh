expect_eq "web-1 is Running" "Running" jp triage pod/web-1 '{.status.phase}'
F=~/sim/cka-01/web.yaml
expect "the file has no image typo" sh -c "test -s $F && ! grep -q alpnie $F"
expect "the file has no impossible nodeSelector" sh -c "test -s $F && ! grep -q 'disktype: nvme' $F"
expect "the file passes a server dry run" kubectl -n triage apply --dry-run=server -f ~/sim/cka-01/web.yaml
