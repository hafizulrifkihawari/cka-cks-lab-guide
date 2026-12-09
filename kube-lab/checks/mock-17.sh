SIZE=$(sudo stat -c %s /opt/backup/etcd.db 2>/dev/null || echo 0)
if [ "$SIZE" -gt 1000000 ]; then pass "M17 /opt/backup/etcd.db is a snapshot"; else fail "M17 /opt/backup/etcd.db is a snapshot (size $SIZE)"; fi
