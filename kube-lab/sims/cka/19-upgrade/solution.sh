# Follow Lab H in the tutorial. Short form, on cp:
sudo sed -i 's#/v1.34/#/v1.35/#' /etc/apt/sources.list.d/kubernetes.list && sudo apt-get update
sudo apt-mark unhold kubeadm && sudo apt-get install -y kubeadm=1.35.2-1.1 && sudo apt-mark hold kubeadm
sudo kubeadm upgrade plan && sudo kubeadm upgrade apply v1.35.2
kubectl drain cp --ignore-daemonsets
sudo apt-mark unhold kubelet kubectl && sudo apt-get install -y kubelet=1.35.2-1.1 kubectl=1.35.2-1.1 && sudo apt-mark hold kubelet kubectl
sudo systemctl daemon-reload && sudo systemctl restart kubelet && kubectl uncordon cp
# on w1: same repo + kubeadm steps, then 'sudo kubeadm upgrade node'; drain w1 from cp; kubelet; uncordon
