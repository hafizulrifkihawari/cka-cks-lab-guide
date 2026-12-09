#!/usr/bin/env bash
# Prepare one node for kubeadm. Run INSIDE each VM as root.
# Usage: sudo bash prep-node.sh [minor] [package-version]
#   minor            Kubernetes apt repo, default v1.34
#   package-version  exact deb version, default 1.34.2-1.1
# lab.sh runs this on every node. Lab H adds the next minor repo by hand.
set -euo pipefail

K8S_MINOR="${1:-v1.34}"
K8S_PKG="${2:-1.34.2-1.1}"

if [ -f /etc/kube-lab-prepared ]; then
  echo "==> Node already prepared ($(cat /etc/kube-lab-prepared)), skipping"
  exit 0
fi

echo "==> Disable swap"
swapoff -a
sed -i '/\sswap\s/d' /etc/fstab

echo "==> Load kernel modules"
cat <<EOF >/etc/modules-load.d/k8s.conf
overlay
br_netfilter
EOF
modprobe overlay
modprobe br_netfilter

echo "==> Sysctl for bridged traffic and forwarding"
cat <<EOF >/etc/sysctl.d/k8s.conf
net.bridge.bridge-nf-call-iptables  = 1
net.bridge.bridge-nf-call-ip6tables = 1
net.ipv4.ip_forward                 = 1
EOF
sysctl --system >/dev/null

echo "==> Install base packages and containerd"
export DEBIAN_FRONTEND=noninteractive
apt-get update -q
apt-get install -y -q apt-transport-https ca-certificates curl gpg \
  containerd nfs-common jq bash-completion
mkdir -p /etc/containerd
containerd config default >/etc/containerd/config.toml
sed -i 's/SystemdCgroup = false/SystemdCgroup = true/' /etc/containerd/config.toml
systemctl restart containerd

echo "==> Point crictl at containerd"
cat <<EOF >/etc/crictl.yaml
runtime-endpoint: unix:///run/containerd/containerd.sock
image-endpoint: unix:///run/containerd/containerd.sock
EOF

echo "==> Install kubelet, kubeadm, kubectl ($K8S_PKG from $K8S_MINOR)"
mkdir -p /etc/apt/keyrings
curl -fsSL "https://pkgs.k8s.io/core:/stable:/$K8S_MINOR/deb/Release.key" \
  | gpg --dearmor --yes -o /etc/apt/keyrings/kubernetes-apt-keyring.gpg
echo "deb [signed-by=/etc/apt/keyrings/kubernetes-apt-keyring.gpg] https://pkgs.k8s.io/core:/stable:/$K8S_MINOR/deb/ /" \
  >/etc/apt/sources.list.d/kubernetes.list
apt-get update -q
apt-get install -y -q \
  "kubelet=$K8S_PKG" "kubeadm=$K8S_PKG" "kubectl=$K8S_PKG"
apt-mark hold kubelet kubeadm kubectl

echo "$K8S_PKG" >/etc/kube-lab-prepared
echo "==> Node prepared."
