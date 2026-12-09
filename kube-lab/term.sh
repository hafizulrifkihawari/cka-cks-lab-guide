#!/usr/bin/env bash
# Entry point for the browser terminal. ttyd runs: term.sh <target>
# The page picks <target> with ?arg=<target>, so every value is untrusted.
#   cp | w1 | cks-cp | cks-w1 | single  -> a shell on that VM
#   host                                -> a menu of lab.sh commands only
set -euo pipefail
HERE="$(cd "$(dirname "$0")" && pwd)"
TARGET="${1:-cp}"

host_menu() {
  local line cmd arg1 arg2 arg3
  echo "kube-lab control. Commands run on the Mac through lab.sh."
  echo "Type: up [cka|cks|single] | status | snapshots | snapshot <name>"
  echo "      restore [name] | check <lab-id> | help | exit"
  echo "      sim list | sim start <id> [--fresh] | sim check | sim solution"
  while true; do
    printf '\nlab> '
    IFS= read -r line || exit 0
    read -r cmd arg1 arg2 arg3 _ <<<"$line"
    for a in "${arg1:-}" "${arg2:-}" "${arg3:-}"; do
      case "$a" in *[!A-Za-z0-9_-]*) echo "only letters, digits, - and _ are allowed"; continue 2 ;; esac
    done
    case "${cmd:-}" in
      "") ;;
      exit|quit) exit 0 ;;
      up|status|snapshots|snapshot|restore|check|help|sim)
        bash "$HERE/lab.sh" "$cmd" ${arg1:+"$arg1"} ${arg2:+"$arg2"} ${arg3:+"$arg3"} || true ;;
      *) echo "unknown command '$cmd'. 'down' is not allowed here; run it in your own terminal." ;;
    esac
  done
}

case "$TARGET" in
  cp|w1|w2|cks-cp|cks-w1|single)
    if ! multipass info "$TARGET" >/dev/null 2>&1; then
      echo "VM '$TARGET' does not exist yet. Open the 'host' tab and type: up"
      exec bash -c 'read -r -p "Press Enter to close." _'
    fi
    exec multipass shell "$TARGET" ;;
  host) host_menu ;;
  *) echo "unknown target '$TARGET'"; exit 2 ;;
esac
