sudo kube-bench run --targets=master,node | grep -E '^\[FAIL\]'
sudo vim /var/lib/kubelet/config.yaml     # authentication.anonymous.enabled: false ; authorization.mode: Webhook
sudo systemctl restart kubelet
sudo vim /etc/kubernetes/manifests/kube-apiserver.yaml   # - --profiling=false
sudo kube-bench run --targets=master,node | grep -E '4.2.1|4.2.2|1.2.1[0-9]' | head
