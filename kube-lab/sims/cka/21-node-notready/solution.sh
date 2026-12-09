kubectl describe node w1 | grep -A5 Conditions      # Kubelet stopped posting node status
# on w1:
systemctl status kubelet                            # inactive, disabled
sudo systemctl start kubelet; sudo journalctl -u kubelet -n 20   # ca-old.crt: no such file
sudo sed -i 's#ca-old.crt#ca.crt#' /var/lib/kubelet/config.yaml
sudo systemctl enable --now kubelet
