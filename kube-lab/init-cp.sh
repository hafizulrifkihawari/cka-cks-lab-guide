#!/usr/bin/env bash
# Initialize the control plane. Run INSIDE the cp VM as root.
# Usage: sudo bash init-cp.sh <CP_IP>
# lab.sh runs this. Calico v3.33.1, metrics-server v0.9.1, local-path v0.0.38.
set -euo pipefail

CALICO=v3.33.1
METRICS=v0.9.1
LOCAL_PATH=v0.0.38
POD_CIDR=10.244.0.0/16

CP_IP="${1:-}"
if [ -z "$CP_IP" ]; then
  echo "ERROR: pass the control-plane IP. Example: sudo bash init-cp.sh 192.168.64.5" >&2
  exit 1
fi

# kubeadm init fails on a node that already has a cluster.
# To start again, run 'sudo kubeadm reset -f' first.
if [ -f /etc/kubernetes/admin.conf ]; then
  echo "==> kubeadm init already ran on this node, skipping it"
else
  echo "==> kubeadm init (advertise $CP_IP)"
  # 10.244.0.0/16, not Calico's default 192.168.0.0/16: multipass on macOS puts the VMs
  # on 192.168.64.0/24, and an overlapping pod range breaks routing.
  kubeadm init --pod-network-cidr="$POD_CIDR" \
    --apiserver-advertise-address="$CP_IP" \
    --control-plane-endpoint="$CP_IP:6443"
fi

echo "==> Configure kubectl for the login user"
LOGIN="${SUDO_USER:-root}"
USER_HOME=$(getent passwd "$LOGIN" | cut -d: -f6)
mkdir -p "$USER_HOME/.kube"
cp /etc/kubernetes/admin.conf "$USER_HOME/.kube/config"
chown -R "$(id -u "$LOGIN")":"$(id -g "$LOGIN")" "$USER_HOME/.kube"

if ! grep -q 'kube-lab shell setup' "$USER_HOME/.bashrc"; then
  cat <<'EOF' >>"$USER_HOME/.bashrc"
# kube-lab shell setup (same as the exam terminal)
source <(kubectl completion bash)
alias k=kubectl
complete -o default -F __start_kubectl k
export do="--dry-run=client -o yaml"
EOF
fi

export KUBECONFIG=/etc/kubernetes/admin.conf

echo "==> Install Calico CNI $CALICO"
curl -fsSL "https://raw.githubusercontent.com/projectcalico/calico/$CALICO/manifests/calico.yaml" \
  | sed -e 's|# - name: CALICO_IPV4POOL_CIDR|- name: CALICO_IPV4POOL_CIDR|' \
        -e "s|#   value: \"192.168.0.0/16\"|  value: \"$POD_CIDR\"|" \
  | kubectl apply -f -

echo "==> Install metrics-server $METRICS (kubelet certs are self-signed in this lab)"
kubectl apply -f \
  "https://github.com/kubernetes-sigs/metrics-server/releases/download/$METRICS/components.yaml"
MS_ARGS=$(kubectl -n kube-system get deployment metrics-server \
  -o jsonpath='{.spec.template.spec.containers[0].args}')
if ! grep -q -- '--kubelet-insecure-tls' <<<"$MS_ARGS"; then
  kubectl -n kube-system patch deployment metrics-server --type=json -p \
    '[{"op":"add","path":"/spec/template/spec/containers/0/args/-","value":"--kubelet-insecure-tls"}]'
fi

echo "==> Install local-path StorageClass $LOCAL_PATH and make it the default"
kubectl apply -f \
  "https://raw.githubusercontent.com/rancher/local-path-provisioner/$LOCAL_PATH/deploy/local-path-storage.yaml"
kubectl patch storageclass local-path -p \
  '{"metadata":{"annotations":{"storageclass.kubernetes.io/is-default-class":"true"}}}'

echo "==> Control plane ready."
