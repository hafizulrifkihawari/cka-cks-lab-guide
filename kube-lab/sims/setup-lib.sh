# Helpers for simulation setup scripts. lab.sh sends checks/lib.sh, this file and
# the question's setup.sh to the control plane, and runs them as the login user.

say() { printf '  · %s\n' "$*"; }

# Delete and create a namespace, so a question starts from an empty one.
fresh_ns() {
  local ns
  for ns in "$@"; do
    kubectl delete namespace "$ns" --ignore-not-found --wait=true >/dev/null 2>&1
    kubectl create namespace "$ns" >/dev/null
  done
}

# Task files go to ~/sim/<id>/ on the control plane.
sim_files() { mkdir -p "$HOME/sim/$1"; echo "$HOME/sim/$1"; }

wait_apiserver() {
  local i
  for i in $(seq 1 60); do
    kubectl get --raw /readyz >/dev/null 2>&1 && return 0
    sleep 3
  done
  echo "the API server did not come back in 3 minutes" >&2
  return 1
}

# Edit the API server manifest with sed expressions, then wait for the restart.
apiserver_sed() {
  local m=/etc/kubernetes/manifests/kube-apiserver.yaml
  sudo cp "$m" "/root/kube-apiserver.yaml.$(date +%s)" 2>/dev/null || true
  sudo sed -i "$@" "$m"
  sleep 10
  wait_apiserver
}

# etcdctl and etcdutl that match the running etcd.
install_etcd_tools() {
  command -v etcdctl >/dev/null && command -v etcdutl >/dev/null && return 0
  local image ver arch tmp
  image=$(kubectl -n kube-system get pod -l component=etcd \
    -o jsonpath='{.items[0].spec.containers[0].image}')
  ver=${image##*:}; ver=${ver%%-*}
  arch=$(dpkg --print-architecture)
  tmp=$(mktemp -d)
  say "installing etcdctl and etcdutl v$ver"
  curl -fsSL "https://github.com/etcd-io/etcd/releases/download/v$ver/etcd-v$ver-linux-$arch.tar.gz" \
    | tar -xz -C "$tmp" --strip-components=1
  sudo install "$tmp/etcdctl" "$tmp/etcdutl" /usr/local/bin/
  rm -rf "$tmp"
}

# An NFS export on the control plane.
ensure_nfs_export() {
  local dir="$1"
  if ! dpkg -s nfs-kernel-server >/dev/null 2>&1; then
    say "installing the NFS server"
    sudo DEBIAN_FRONTEND=noninteractive apt-get install -y -q nfs-kernel-server >/dev/null
  fi
  sudo mkdir -p "$dir"
  sudo chmod 777 "$dir"
  grep -q "^$dir " /etc/exports 2>/dev/null ||
    echo "$dir *(rw,sync,no_root_squash,no_subtree_check)" | sudo tee -a /etc/exports >/dev/null
  sudo exportfs -ra
}

cp_ip() { hostname -I | awk '{print $1}'; }
