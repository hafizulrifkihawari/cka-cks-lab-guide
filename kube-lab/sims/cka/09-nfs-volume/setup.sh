ensure_nfs_export /srv/nfs/review
sudo rm -f /srv/nfs/review/proof.txt
fresh_ns store
kubectl delete pv reviewvol --ignore-not-found >/dev/null
kubectl -n store create deployment shelf --image=nginx >/dev/null
say "NFS share $(cp_ip):/srv/nfs/review is ready; deployment store/shelf created"
