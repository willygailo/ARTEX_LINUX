#!/bin/sh
# ARTEX launcher wrapper: loads .env, sets PATH, guards against duplicate instances,
# and delegates to start.sh supervisor.
#
# Usage:
#   ./run-artex.sh                # Start ARTEX (or notify if already running)
#   ./run-artex.sh --restart      # Gracefully stop any running ARTEX and start fresh
#   ./run-artex.sh --stop         # Stop any running ARTEX instance
#   ./run-artex.sh -addr :9000    # Pass custom flags directly to artex
set -eu

DIR="$(cd "$(dirname "$0")" && pwd)"
cd "$DIR"
export PATH="$HOME/go/bin:$HOME/.local/bin:$HOME/google-cloud-sdk/bin:/usr/local/bin:/usr/sbin:$PATH"

if [ -f ./.env ]; then
  set -a
  . ./.env
  set +a
fi

stop_existing() {
  # Stop start.sh supervisors first so they don't relaunch ./artex
  pids="$(ps -eo pid=,args= | awk -v dir="$DIR" '
    $0 ~ /start\.sh/ && ($0 ~ dir || $0 ~ /\.\/start\.sh/) { print $1 }
  ')"
  if [ -n "$pids" ]; then
    # shellcheck disable=SC2086
    kill -TERM $pids 2>/dev/null || true
  fi

  apids="$(pgrep -x artex 2>/dev/null || true)"
  if [ -n "$apids" ]; then
    # shellcheck disable=SC2086
    kill -TERM $apids 2>/dev/null || true
  fi

  # Wait up to 8s for graceful shutdown
  i=0
  while [ "$i" -lt 16 ]; do
    if ! pgrep -x artex >/dev/null 2>&1; then
      return 0
    fi
    sleep 0.5
    i=$((i + 1))
  done

  apids="$(pgrep -x artex 2>/dev/null || true)"
  if [ -n "$apids" ]; then
    # shellcheck disable=SC2086
    kill -KILL $apids 2>/dev/null || true
    sleep 0.5
  fi
}

case "${1:-}" in
  --stop)
    if pgrep -x artex >/dev/null 2>&1 || pgrep -f './start\.sh' >/dev/null 2>&1; then
      echo "[run-artex] Stopping existing ARTEX instance..."
      stop_existing
      echo "[run-artex] ARTEX stopped."
    else
      echo "[run-artex] No running ARTEX instance found."
    fi
    exit 0
    ;;
  --restart)
    shift
    echo "[run-artex] Restarting ARTEX..."
    stop_existing
    ;;
  *)
    # Determine target HTTP port (default 8787, or -addr argument if provided)
    target_port="8787"
    prev=""
    for arg in "$@"; do
      if [ "$prev" = "-addr" ]; then
        target_port="${arg##*:}"
        prev=""
      elif [ "$arg" = "-addr" ]; then
        prev="-addr"
      else
        case "$arg" in
          -addr=*) target_port="${arg##*:}" ;;
        esac
      fi
    done

    if ss -tln 2>/dev/null | grep -qE ":${target_port}[[:space:]]"; then
      existing_pid="$(pgrep -x artex | head -n 1 || true)"
      echo "[run-artex] Port :${target_port} is already in use${existing_pid:+ (artex PID ${existing_pid})}."
      echo "[run-artex] ARTEX is already running -> http://localhost:${target_port}"
      echo "[run-artex] Use './run-artex.sh --restart' to restart cleanly, or './run-artex.sh --stop' to stop it."
      exit 0
    fi
    ;;
esac

exec ./start.sh "$@"
