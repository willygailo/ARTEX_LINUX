#!/bin/sh
# ARTEX launcher wrapper: loads .env then delegates to start.sh supervisor
set -eu

cd "$(dirname "$0")"
export PATH="$HOME/go/bin:$HOME/.local/bin:/usr/local/bin:$PATH"
if [ -f ./.env ]; then
  set -a
  . ./.env
  set +a
fi

exec ./start.sh "$@"
