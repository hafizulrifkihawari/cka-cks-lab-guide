sed -i 's#^clientCAFile: .*#clientCAFile: /etc/kubernetes/pki/ca-old.crt#' /var/lib/kubelet/config.yaml
systemctl disable --now kubelet
