#!/usr/bin/env bash
# kube-lab — one command for the kubeadm lab clusters on multipass.
# Run on the Mac host.
#
#   lab.sh up [cka|cks|single] [--workers 2]
#                                   build the cluster, join workers, take a "clean" snapshot
#                                   (--workers 2 adds w2 to the cka profile, for Lab B)
#   lab.sh status [profile]         VMs, IPs, nodes
#   lab.sh snapshot <name> [profile]
#   lab.sh restore <name> [profile] go back to a snapshot (default name: clean)
#   lab.sh snapshots [profile]      list snapshots
#   lab.sh check <lab-id> [profile] run checks/<lab-id>.sh against the cluster
#   lab.sh check mock               run every mock exam check and print one score
#   lab.sh check <lab-id> --local   run the check with your own kubectl context
#   lab.sh shell [node]             open a shell on a node (default: control plane)
#   lab.sh sim list [cka|cks]       list the exam simulation questions
#   lab.sh sim start <id> [--fresh] set up one question, e.g. cka-07 (--fresh: restore 'clean' first)
#   lab.sh sim check [id]           check your answer (default: the question you started last)
#   lab.sh sim solution [id]        print the reference solution
#   lab.sh down [profile]           delete the VMs (asks first)
#
# Profiles:
#   cka     cp (4G) + w1 (2G) [+ w2 (1.5G)], Kubernetes 1.34.2 — CKA labs, upgrade to 1.35
#   cks     cks-cp (4G) + cks-w1 (2G), 1.35.2     — CKS labs
#   single  single (4G), 1.35.2, untainted         — CKS chapter 2-3 tools
set -euo pipefail
HERE="$(cd "$(dirname "$0")" && pwd)"
IMAGE=24.04

# w2 is optional: it belongs to the cka profile once it exists, or when WORKERS=2.
WORKERS=1

profile_nodes() {
  case "$1" in
    cka)
      if [ "$WORKERS" = 2 ] || multipass info w2 >/dev/null 2>&1; then echo "cp w1 w2"; else echo "cp w1"; fi ;;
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
    w2) echo 1536M ;;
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
  local profile=cka node cp ip minor pkg join
  while [ $# -gt 0 ]; do
    case "$1" in
      --workers) WORKERS="${2:?--workers needs 1 or 2}"; shift ;;
      cka|cks|single) profile="$1" ;;
      *) echo "error: unknown option '$1'" >&2; exit 2 ;;
    esac
    shift
  done
  case "$WORKERS" in 1|2) ;; *) echo "error: --workers must be 1 or 2" >&2; exit 2 ;; esac
  if [ "$WORKERS" = 2 ] && [ "$profile" != cka ]; then
    echo "error: --workers 2 is for the cka profile only" >&2; exit 2
  fi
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

  local missing=""
  for node in $(profile_nodes "$profile"); do
    snapshot_exists "$node" clean || missing="$missing $node"
  done
  if [ -n "$missing" ] && snapshot_exists "$cp" clean; then
    echo "note:$missing has no 'clean' snapshot; 'restore clean' needs one on every node."
    echo "      Take a new set with: lab.sh snapshot clean2 $profile, and restore clean2."
  elif snapshot_exists "$cp" clean; then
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
  for node in $nodes; do
    snapshot_exists "$node" "$name" || {
      echo "error: no snapshot '$name' on $node. Every node needs it. See: lab.sh snapshots" >&2
      exit 1
    }
  done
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

# ---------------------------------------------------------------- simulator
# One question = one folder: sims/<set>/<NN>-<slug>/
#   task.txt            header lines (title:, domain:, minutes:, source:), '---', then the task
#   setup.sh            runs on the control plane before the task (optional)
#   setup-workers.sh    runs as root on every worker (optional)
#   check.sh            PASS/FAIL checks, same helpers as checks/
#   solution.sh         reference answer, shown on request
SIM_STATE="$HERE/.sim-current"

sim_dir() {
  local id="$1" set num
  case "$id" in cka-[0-9][0-9]|cks-[0-9][0-9]) ;; *) echo "error: bad question id '$id' (use cka-07 or cks-03)" >&2; exit 2 ;; esac
  set=${id%%-*}; num=${id#*-}
  local d
  for d in "$HERE/sims/$set/$num"-*; do
    [ -d "$d" ] && { echo "$d"; return; }
  done
  echo "error: no question '$id'" >&2
  exit 1
}

task_field() { awk -v k="$2:" '$1==k{sub(/^[^:]*: */,""); print; exit} /^---$/{exit}' "$1/task.txt"; }

task_body() { awk 'f{print} /^---$/{f=1}' "$1/task.txt"; }

sim_current() {
  [ -f "$SIM_STATE" ] || { echo "error: no question started. Run: lab.sh sim start <id>" >&2; exit 1; }
  cat "$SIM_STATE"
}

run_on_cp() {
  local profile="$1"; shift
  { cat "$HERE/checks/lib.sh"; cat "$@"; } | multipass exec "$(cp_of "$profile")" -- bash -s
}

cmd_sim() {
  local sub="${1:-list}"
  [ $# -gt 0 ] && shift
  case "$sub" in
    list) sim_list "${1:-}" ;;
    start) sim_start "$@" ;;
    check) sim_check "${1:-$(sim_current)}" ;;
    solution) cat "$(sim_dir "${1:-$(sim_current)}")/solution.sh" ;;
    *) echo "error: unknown 'sim $sub'. Use list, start, check or solution." >&2; exit 2 ;;
  esac
}

sim_list() {
  local set d n
  for set in ${1:-cka cks}; do
    echo "== $set (cluster profile: $set)"
    for d in "$HERE/sims/$set"/[0-9][0-9]-*; do
      [ -d "$d" ] || continue
      n=$(basename "$d"); n=${n%%-*}
      printf '  %s-%s  %3s min  %-21s %s\n' "$set" "$n" "$(task_field "$d" minutes)" \
        "$(task_field "$d" domain)" "$(task_field "$d" title)"
    done
  done
}

sim_start() {
  local id="${1:?usage: lab.sh sim start <id> [--fresh]}" fresh="${2:-}" d profile cp node
  d=$(sim_dir "$id")
  profile=${id%%-*}
  cp=$(cp_of "$profile")
  if ! exists "$cp"; then
    echo "error: the $profile cluster does not exist. Build it: lab.sh up $profile" >&2
    exit 1
  fi
  [ "$fresh" = --fresh ] && cmd_restore clean "$profile"
  [ "$(state_of "$cp")" = Running ] || multipass start $(profile_nodes "$profile")
  echo "==> Setting up $id: $(task_field "$d" title)"
  if [ -f "$d/setup-workers.sh" ]; then
    for node in $(profile_nodes "$profile"); do
      [ "$node" = "$cp" ] && continue
      multipass exec "$node" -- sudo bash -s <"$d/setup-workers.sh"
    done
  fi
  [ -f "$d/setup.sh" ] && run_on_cp "$profile" "$HERE/sims/setup-lib.sh" "$d/setup.sh"
  echo "$id" >"$SIM_STATE"
  echo
  echo "────────────────────────────────────────────────────────────"
  echo "$id · $(task_field "$d" title)   [$(task_field "$d" domain), ~$(task_field "$d" minutes) min]"
  echo "Cluster: $profile. Work on $cp (lab.sh shell $cp)."
  echo
  task_body "$d"
  echo "────────────────────────────────────────────────────────────"
  echo "When done: lab.sh sim check"
}

sim_check() {
  local id="$1" d profile tmp rc=0
  d=$(sim_dir "$id")
  profile=${id%%-*}
  tmp="${TMPDIR:-/tmp}/kube-lab-sim.$$"
  { echo "section '$id · $(task_field "$d" title)'"; cat "$d/check.sh"; echo summary; } >"$tmp"
  run_on_cp "$profile" "$tmp" || rc=$?
  rm -f "$tmp"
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
  case "$cmd ${1:-} ${2:-}" in
    "check "*" --local"|"sim list "*|"sim solution "*) ;;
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
    sim) cmd_sim "$@" ;;
    *) echo "error: unknown command '$cmd'. Run: lab.sh help" >&2; exit 2 ;;
  esac
}

main "$@"
