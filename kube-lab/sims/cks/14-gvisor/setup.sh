if ! command -v runsc >/dev/null || ! sudo grep -q 'runtimes.runsc' /etc/containerd/config.toml; then
  say "installing gVisor on cks-cp"
  curl -fsSL https://gvisor.dev/archive.key | sudo gpg --dearmor --yes -o /usr/share/keyrings/gvisor-archive-keyring.gpg
  echo "deb [arch=$(dpkg --print-architecture) signed-by=/usr/share/keyrings/gvisor-archive-keyring.gpg] https://storage.googleapis.com/gvisor/releases release main" \
    | sudo tee /etc/apt/sources.list.d/gvisor.list >/dev/null
  sudo apt-get update -q >/dev/null && sudo DEBIAN_FRONTEND=noninteractive apt-get install -y -q runsc >/dev/null
  sudo grep -q 'runtimes.runsc' /etc/containerd/config.toml || printf '\n[plugins."io.containerd.grpc.v1.cri".containerd.runtimes.runsc]\n  runtime_type = "io.containerd.runsc.v1"\n' \
    | sudo tee -a /etc/containerd/config.toml >/dev/null
  sudo systemctl restart containerd
  sleep 10
fi
fresh_ns sandbox
kubectl delete runtimeclass gvisor --ignore-not-found >/dev/null
rm -f /tmp/cks-14-dmesg.txt
say "runsc is ready on every node"
