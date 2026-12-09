#!/usr/bin/env bash
# kube-lab — one command for the kubeadm lab clusters on multipass.
# Run on the Mac host.
#
#   lab.sh up [cka|cks|single]      build the cluster, join workers, take a "clean" snapshot
#   lab.sh status [profile]         VMs, IPs, nodes
#   lab.sh snapshot <name> [profile]
#   lab.sh restore <name> [profile] go back to a snapshot (default name: clean)
#   lab.sh snapshots [profile]      list snapshots
#   lab.sh check <lab-id> [profile] run checks/<lab-id>.sh against the cluster
#   lab.sh check mock               run every mock exam check and print one score
#   lab.sh check <lab-id> --local   run the check with your own kubectl (KinD)
#   lab.sh shell [node]             open a shell on a node (default: control plane)
#   lab.sh down [profile]           delete the VMs (asks first)
#
# Profiles:
#   cka     cp (4G) + w1 (2G), Kubernetes 1.34.2  — CKA labs, upgrade path to 1.35
#   cks     cks-cp (4G) + cks-w1 (2G), 1.35.2     — CKS labs
#   single  single (4G), 1.35.2, untainted         — CKS chapter 2-3 tools
set -euo pipefail
HERE="$(cd "$(dirname "$0")" && pwd)"
IMAGE=24.04

profile_nodes() {
  case "$1" in
    cka) echo "cp w1" ;;
    cks) echo "cks-cp cks-w1" ;;
    single) echo "single" ;;
    *) echo "error: unknown profile '$1' (use cka, cks or single)" >&2; exit 2 ;;
  esac
}

profile_version() {
  case "$1" in
    cka) echo "v1.34 1.34.2-1.1" ;;
    *) echo "v1.35 1.35.2-1.1" ;;
  esac
}

node_memory() {
  case "$1" in
    *w1) echo 2G ;;
    *) echo 4G ;;
  esac
}

# The first node of a profile is its control plane.
cp_of() { set -- $(profile_nodes "$1"); echo "$1"; }

ip_of() { multipass info "$1" | awk '/IPv4/{print $2; exit}'; }

exists() { multipass info "$1" >/dev/null 2>&1; }

state_of() { multipass info "$1" 2>/dev/null | awk '/^State:/{print $2}'; }

# Pick the profile whose VMs exist, so most commands need no profile argument.
detect_profile() {
  local p
  for p in cka cks single; do
    if exists "$(cp_of "$p")"; then echo "$p"; return; fi
  done
  echo cka
}

need_multipass() {
  if ! multipass list >/dev/null 2>&1; then
    cat >&2 <<'EOF'
error: multipass does not answer. Start its daemon, then run this again:
  sudo launchctl kickstart -k system/com.canonical.multipassd
EOF
    exit 1
  fi
}

cmd_up() {
  local profile="${1:-cka}" node cp ip minor pkg join
  local nodes; nodes=$(profile_nodes "$profile")
  read -r minor pkg <<<"$(profile_version "$profile")"
  cp=$(cp_of "$profile")

  echo "==> [1/5] Launch VMs ($nodes), Ubuntu $IMAGE"
  for node in $nodes; do
    if exists "$node"; then
      echo "$node exists, keeping it"
      [ "$(state_of "$node")" = Running ] || multipass start "$node"
    else
      multipass launch --name "$node" --cpus 2 --memory "$(node_memory "$node")" \
        --disk 20G "$IMAGE"
    fi
  done

  echo "==> [2/5] Prepare nodes (containerd, kubeadm $pkg)"
  for node in $nodes; do
    echo "---- $node ----"
    multipass transfer "$HERE/prep-node.sh" "$node:/tmp/prep-node.sh"
    multipass exec "$node" -- sudo bash /tmp/prep-node.sh "$minor" "$pkg"
  done

  echo "==> [3/5] Initialize the control plane on $cp"
  ip=$(ip_of "$cp")
  [ -n "$ip" ] || { echo "error: $cp has no IPv4 address" >&2; exit 1; }
  multipass transfer "$HERE/init-cp.sh" "$cp:/tmp/init-cp.sh"
  multipass exec "$cp" -- sudo bash /tmp/init-cp.sh "$ip"

  echo "==> [4/5] Join workers"
  for node in $nodes; do
    [ "$node" = "$cp" ] && continue
    if multipass exec "$node" -- test -f /etc/kubernetes/kubelet.conf; then
      echo "$node already joined"
      continue
    fi
    join=$(multipass exec "$cp" -- sudo kubeadm token create --print-join-command)
    # shellcheck disable=SC2086 # the join command must split into words
    multipass exec "$node" -- sudo $join
  done
  if [ "$profile" = single ]; then
    multipass exec "$cp" -- kubectl taint nodes --all \
      node-role.kubernetes.io/control-plane- 2>/dev/null || true
  fi

  echo "==> [5/5] Wait for nodes, copy lab files, take the 'clean' snapshot"
  multipass exec "$cp" -- kubectl wait --for=condition=Ready node --all --timeout=600s
  multipass exec "$cp" -- kubectl -n kube-system rollout status \
    deployment/calico-kube-controllers --timeout=300s
  copy_assets "$cp"
  multipass exec "$cp" -- kubectl get nodes -o wide

  if snapshot_exists "$cp" clean; then
    echo "snapshot 'clean' exists, keeping it"
  else
    take_snapshot "$profile" clean
  fi
  echo
  echo "==> Ready. Open a shell: bash $HERE/lab.sh shell"
  echo "    Reset at any time:   bash $HERE/lab.sh restore clean"
}

copy_assets() {
  local cp="$1"
  if [ -d "$HERE/assets" ] && [ -n "$(ls -A "$HERE/assets" 2>/dev/null)" ]; then
    multipass exec "$cp" -- mkdir -p lab
    multipass transfer --recursive "$HERE/assets/." "$cp:lab/"
    echo "lab files copied to ~/lab on $cp"
  fi
}

snapshot_exists() {
  multipass list --snapshots 2>/dev/null | awk -v n="$1" -v s="$2" '$1==n && $2==s{f=1} END{exit !f}'
}

take_snapshot() {
  local profile="$1" name="$2" node nodes
  nodes=$(profile_nodes "$profile")
  echo "stopping $nodes to take snapshot '$name' (multipass needs stopped VMs)"
  # shellcheck disable=SC2086
  multipass stop $nodes
  for node in $nodes; do
    multipass snapshot --name "$name" "$node"
  done
  # shellcheck disable=SC2086
  multipass start $nodes
  echo "snapshot '$name' taken"
}

cmd_snapshot() {
  local name="${1:?usage: lab.sh snapshot <name> [profile]}" profile="${2:-$(detect_profile)}"
  if snapshot_exists "$(cp_of "$profile")" "$name"; then
    echo "error: snapshot '$name' exists. Pick another name." >&2
    exit 1
  fi
  take_snapshot "$profile" "$name"
}

cmd_restore() {
  local name="${1:-clean}" profile="${2:-$(detect_profile)}" node nodes cp
  nodes=$(profile_nodes "$profile")
  cp=$(cp_of "$profile")
  snapshot_exists "$cp" "$name" || { echo "error: no snapshot '$name' on $cp" >&2; exit 1; }
  # shellcheck disable=SC2086
  multipass stop $nodes
  for node in $nodes; do
    multipass restore --destructive "$node.$name"
  done
  # shellcheck disable=SC2086
  multipass start $nodes
  echo "==> restored '$name'. Waiting for nodes..."
  multipass exec "$cp" -- kubectl wait --for=condition=Ready node --all --timeout=300s
  multipass exec "$cp" -- kubectl get nodes
}

cmd_status() {
  local profile="${1:-$(detect_profile)}" cp
  cp=$(cp_of "$profile")
  echo "profile: $profile"
  multipass list
  if [ "$(state_of "$cp")" = Running ]; then
    echo
    multipass exec "$cp" -- kubectl get nodes -o wide || true
  fi
}

cmd_check() {
  local id="${1:?usage: lab.sh check <lab-id> [profile|--local]}" where="${2:-}"
  local files=() f
  case "$id" in *[!A-Za-z0-9_-]*) echo "error: bad lab id '$id'" >&2; exit 2 ;; esac
  if [ "$id" = mock ]; then
    for f in "$HERE"/checks/mock-*.sh; do files+=("$f"); done
  else
    files=("$HERE/checks/$id.sh")
  fi
  [ -f "${files[0]}" ] || { echo "error: no check for '$id' (looked for ${files[0]})" >&2; exit 1; }
  {
    cat "$HERE/checks/lib.sh"
    for f in "${files[@]}"; do
      echo "section '$(basename "$f" .sh)'"
      cat "$f"
    done
    echo summary
  } >"${TMPDIR:-/tmp}/kube-lab-check.$$"
  local script="${TMPDIR:-/tmp}/kube-lab-check.$$" rc=0
  if [ "$where" = --local ]; then
    bash "$script" || rc=$?
  else
    multipass exec "$(cp_of "${where:-$(detect_profile)}")" -- bash -s <"$script" || rc=$?
  fi
  rm -f "$script"
  return "$rc"
}

cmd_shell() {
  local node="${1:-$(cp_of "$(detect_profile)")}"
  multipass shell "$node"
}

cmd_down() {
  local profile="${1:-$(detect_profile)}" nodes answer
  nodes=$(profile_nodes "$profile")
  read -r -p "Delete VMs $nodes and all their snapshots? [y/N] " answer
  [ "$answer" = y ] || [ "$answer" = Y ] || { echo "cancelled"; exit 0; }
  # shellcheck disable=SC2086
  multipass delete $nodes
  multipass purge
}

main() {
  local cmd="${1:-help}"
  [ $# -gt 0 ] && shift
  case "$cmd" in
    help|-h|--help) awk 'NR>1 && /^#/{sub(/^# ?/,""); print; next} NR>1{exit}' "$0"; return ;;
  esac
  case "$cmd ${2:-}" in
    "check --local") ;;
    *) need_multipass ;;
  esac
  case "$cmd" in
    up) cmd_up "$@" ;;
    status) cmd_status "$@" ;;
    snapshot) cmd_snapshot "$@" ;;
    snapshots) multipass list --snapshots ;;
    restore) cmd_restore "$@" ;;
    check) cmd_check "$@" ;;
    shell) cmd_shell "$@" ;;
    down) cmd_down "$@" ;;
    *) echo "error: unknown command '$cmd'. Run: lab.sh help" >&2; exit 2 ;;
  esac
}

main "$@"
