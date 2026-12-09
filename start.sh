#!/usr/bin/env bash
# Serve the guides and the browser terminal on localhost only.
#   http://127.0.0.1:8000  study guides and lab tutorials
#   http://127.0.0.1:7681  ttyd terminal, embedded in the lab pages
# Usage: ./start.sh [page]   (default: cka-lab-tutorial.html)
cd "$(dirname "$0")" || exit 1
PAGE="${1:-cka-lab-tutorial.html}"
SERVER_PID=""
TTYD_PID=""

cleanup() {
  echo
  echo "Stopping..."
  [ -n "$TTYD_PID" ] && kill "$TTYD_PID" 2>/dev/null
  [ -n "$SERVER_PID" ] && kill "$SERVER_PID" 2>/dev/null
  wait 2>/dev/null
  echo "Stopped."
}
trap cleanup EXIT INT TERM

python3 -m http.server 8000 --bind 127.0.0.1 >/dev/null 2>&1 &
SERVER_PID=$!

if command -v ttyd >/dev/null 2>&1; then
  # -i lo0: loopback only. -O: refuse WebSocket from other origins.
  # -a: the page passes the target VM as ?arg=. term.sh checks it.
  ttyd -i lo0 -p 7681 -W -O -a -t fontSize=14 -t disableLeaveAlert=true \
    bash kube-lab/term.sh >/dev/null 2>&1 &
  TTYD_PID=$!
  echo "Terminal:  http://127.0.0.1:7681  (PID $TTYD_PID)"
else
  echo "ttyd is not installed, so the in-page terminal is off. Install it: brew install ttyd"
fi

sleep 1
URL="http://127.0.0.1:8000/$PAGE"
open -a "Brave Browser" "$URL" 2>/dev/null || open "$URL"
echo "Guides:    $URL  (PID $SERVER_PID)"
echo
echo "Keep this terminal open. Press Ctrl+C to stop."
wait
