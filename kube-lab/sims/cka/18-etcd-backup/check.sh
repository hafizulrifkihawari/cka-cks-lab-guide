SIZE=$(sudo stat -c %s /opt/backup/etcd-cka.db 2>/dev/null || echo 0)
if [ "$SIZE" -gt 1000000 ]; then pass "/opt/backup/etcd-cka.db is a snapshot"; else fail "/opt/backup/etcd-cka.db is a snapshot (size $SIZE)"; fi
expect "etcdutl reads the snapshot" sudo etcdutl snapshot status /opt/backup/etcd-cka.db
expect "the status file has the hash and revision" sudo sh -c "grep -qiE 'hash|[0-9a-f]{8}' /opt/backup/etcd-cka.status"
