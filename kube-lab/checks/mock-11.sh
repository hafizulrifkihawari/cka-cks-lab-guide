expect_eq "M11 m11-secure is Running" "Running" jp mock pod/m11-secure '{.status.phase}'
expect_eq "M11 the root filesystem is read-only" "true" jp mock pod/m11-secure '{.spec.containers[0].securityContext.readOnlyRootFilesystem}'
NONROOT=$(jp mock pod/m11-secure '{.spec.securityContext.runAsNonRoot}{.spec.containers[0].securityContext.runAsNonRoot}')
case "$NONROOT" in *true*) pass "M11 runAsNonRoot is set" ;; *) fail "M11 runAsNonRoot is set" ;; esac
UID_NOW=$(kubectl -n mock exec m11-secure -- id -u 2>/dev/null)
if [ -n "$UID_NOW" ] && [ "$UID_NOW" != 0 ]; then pass "M11 the container does not run as root"; else fail "M11 the container does not run as root"; fi
