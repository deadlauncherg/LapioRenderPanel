#!/usr/bin/env bash
set -e

: "${SESSION_SECRET:?SESSION_SECRET is missing}"
: "${ADMIN_PASSWORD:?ADMIN_PASSWORD is missing}"
: "${JUPYTER_TOKEN:?JUPYTER_TOKEN is missing}"

mkdir -p "$WORKSPACE"

echo "Starting JupyterLab..."

jupyter lab \
  --ServerApp.ip=127.0.0.1 \
  --ServerApp.port=8888 \
  --ServerApp.base_url=/jupyter/ \
  --ServerApp.root_dir="$WORKSPACE" \
  --ServerApp.open_browser=False \
  --ServerApp.allow_remote_access=True \
  --ServerApp.token="$JUPYTER_TOKEN" \
  > /tmp/jupyter.log 2>&1 &

JUPYTER_PID=$!

cleanup() {
  kill "$JUPYTER_PID" 2>/dev/null || true
}

trap cleanup EXIT

READY=0

for i in $(seq 1 60); do
  if ! kill -0 "$JUPYTER_PID" 2>/dev/null; then
    cat /tmp/jupyter.log
    exit 1
  fi

  if curl -fsS \
    "http://127.0.0.1:8888/jupyter/api?token=${JUPYTER_TOKEN}" \
    -o /dev/null; then
    READY=1
    break
  fi

  sleep 2
done

if [ "$READY" -ne 1 ]; then
  echo "JupyterLab failed to become ready."
  cat /tmp/jupyter.log
  exit 1
fi

echo "JupyterLab ready."
exec node /app/dashboard/server.js
