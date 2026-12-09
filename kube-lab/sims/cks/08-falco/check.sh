expect "a Falco service runs" sh -c "systemctl list-units --type=service --state=running | grep -q falco"
expect "the alert names the pod bait" grep -q 'bait' /tmp/cks-08-falco.txt
expect "the alert is about a shell" grep -qiE 'shell|terminal' /tmp/cks-08-falco.txt
