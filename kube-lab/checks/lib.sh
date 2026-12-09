# Helpers for lab checks. lab.sh joins this file, one or more check files, and a
# final 'summary' call, then runs the result on the control plane with 'bash -s'.
# A check file only calls the helpers below. It never calls 'summary' or 'exit'.
set -u
PASSED=0
FAILED=0

pass() { printf '  \033[32mPASS\033[0m %s\n' "$1"; PASSED=$((PASSED + 1)); }

fail() { printf '  \033[31mFAIL\033[0m %s\n' "$1"; FAILED=$((FAILED + 1)); }

# expect "<description>" <command...> — pass when the command succeeds.
expect() {
  local desc="$1"; shift
  if "$@" >/dev/null 2>&1; then pass "$desc"; else fail "$desc"; fi
}

# expect_eq "<description>" "<wanted>" <command...> — compare command output.
expect_eq() {
  local desc="$1" want="$2" got; shift 2
  got=$("$@" 2>/dev/null || true)
  if [ "$got" = "$want" ]; then pass "$desc"; else fail "$desc (want '$want', got '$got')"; fi
}

# expect_absent "<description>" <must-exist-cmd> -- <must-fail-cmd...>
# Pass only when the first command succeeds and the second fails, so an empty
# cluster does not pass a "was refused" check by accident.
expect_absent() {
  local desc="$1" pre="$2"; shift 3
  if ! sh -c "$pre" >/dev/null 2>&1; then fail "$desc (do the task first)"
  elif "$@" >/dev/null 2>&1; then fail "$desc"
  else pass "$desc"; fi
}

# Every node is listed and Ready. An empty or unreachable cluster fails.
all_nodes_ready() {
  local out
  out=$(kubectl get nodes --no-headers 2>/dev/null) || return 1
  [ -n "$out" ] && ! awk '$2!="Ready"' <<<"$out" | grep -q .
}

section() { printf '\n\033[1m%s\033[0m\n' "$1"; }

# Short names for the checks
ns_get() { kubectl -n "$1" get "${@:2}" 2>/dev/null; }
jp() { local ns="$1" obj="$2" path="$3"; kubectl -n "$ns" get "$obj" -o jsonpath="$path" 2>/dev/null; }

summary() {
  echo
  if [ "$FAILED" -eq 0 ]; then
    printf '\033[32mAll %d checks passed.\033[0m\n' "$PASSED"
  else
    printf '\033[31m%d of %d checks failed.\033[0m\n' "$FAILED" $((PASSED + FAILED))
    exit 1
  fi
}
