kubectl delete pod manual --ignore-not-found >/dev/null
if [ -f /etc/kubernetes/manifests/kube-scheduler.yaml ]; then
  sudo mv /etc/kubernetes/manifests/kube-scheduler.yaml /etc/kubernetes/kube-scheduler.yaml.off
fi
sleep 15
say "the scheduler is stopped"
