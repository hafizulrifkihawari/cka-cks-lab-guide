expect "the trace file has 10 or more lines" sh -c "[ \$(wc -l </tmp/cks-10-trace.txt) -ge 10 ]"
expect "the trace shows files opened" grep -q 'openat' /tmp/cks-10-trace.txt
expect "the trace shows nginx config reads" grep -q 'nginx.conf' /tmp/cks-10-trace.txt
