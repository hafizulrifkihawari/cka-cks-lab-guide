CID=$(sudo crictl ps --name traced -q)
PID=$(sudo crictl inspect "$CID" | jq .info.pid)
sudo timeout 15 strace -f -e trace=process,openat -p "$PID" -o /tmp/cks-10-trace.txt &
sleep 2; kubectl -n watch exec traced -- nginx -s reload; wait
grep nginx.conf /tmp/cks-10-trace.txt | head
