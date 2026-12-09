expect_eq "RuntimeClass gvisor uses runsc" "runsc" kubectl get runtimeclass gvisor -o jsonpath='{.handler}'
expect_eq "sandboxed uses RuntimeClass gvisor" "gvisor Running" jp sandbox pod/sandboxed '{.spec.runtimeClassName} {.status.phase}'
expect "the pod's dmesg shows gVisor" sh -c "kubectl -n sandbox exec sandboxed -- dmesg 2>/dev/null | grep -qi gvisor"
expect "the saved dmesg shows gVisor" grep -qi gvisor /tmp/cks-14-dmesg.txt
