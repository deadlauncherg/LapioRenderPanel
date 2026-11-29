#!/usr/bin/env bash
set -e

if [ -z "$SESSION_SECRET" ]; then
  echo "ERROR: SESSION_SECRET is missing."
  exit 1
fi

if [ -z "$ADMIN_PASSWORD" ]; then
  echo "ERROR: ADMIN_PASSWORD is missing."
  exit 1
fi

if [ -z "$JUPYTER_TOKEN" ]; then
  echo "ERROR: JUPYTER_TOKEN is missing."
  exit 1
fi

mkdir -p "$WORKSPACE"

echo "Starting LapioRenderPanel..."
echo "Starting JupyterLab..."

jupyter lab \
  --ServerApp.ip=127.0.0.1 \
  --ServerApp.port=8888 \
  --ServerApp.base_url=/jupyter/ \
  --ServerApp.root_dir="$WORKSPACE" \
  --ServerApp.open_browser=False \
  --ServerApp.allow_remote_access=True \
  --ServerApp.token="$JUPYTER_TOKEN" \
  --ServerApp.password='' \
  --ServerApp.allow_origin='*' \
  > /tmp/jupyter.log 2>&1 &

JUPYTER_PID=$!

cleanup() {
  kill "$JUPYTER_PID" 2>/dev/null || true
}

trap cleanup EXIT

for i in $(seq 1 60); do
  if ! kill -0 "$JUPYTER_PID" 2>/dev/null; then
    echo "JupyterLab failed to start:"
    cat /tmp/jupyter.log
    exit 1
  fi

  if curl -fsS \
    http://127.0.0.1:8888/jupyter/api \
    -o /dev/null; then
    break
  fi

  sleep 2
done

if ! curl -fsS \
  http://127.0.0.1:8888/jupyter/api \
  -o /dev/null; then
  echo "JupyterLab did not become ready."
  cat /tmp/jupyter.log
  exit 1
fi

echo "JupyterLab is ready."

exec node /app/dashboard/server.js
