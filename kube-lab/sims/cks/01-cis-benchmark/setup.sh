if ! command -v kube-bench >/dev/null; then
  say "installing kube-bench v0.17.0"
  ARCH=$(dpkg --print-architecture)
  curl -fsSL -o /tmp/kube-bench.deb \
    "https://github.com/aquasecurity/kube-bench/releases/download/v0.17.0/kube-bench_0.17.0_linux_${ARCH}.deb"
  sudo apt-get install -y -q /tmp/kube-bench.deb >/dev/null
fi
K=/var/lib/kubelet/config.yaml
sudo sed -i '/anonymous:/{n;s/enabled: false/enabled: true/}' "$K"
sudo sed -i 's/^  mode: Webhook/  mode: AlwaysAllow/' "$K"
sudo systemctl restart kubelet
if ! sudo grep -q -- '--profiling' /etc/kubernetes/manifests/kube-apiserver.yaml; then
  apiserver_sed '/- kube-apiserver$/a\    - --profiling=true' >/dev/null
fi
say "the control plane node is loosened"
