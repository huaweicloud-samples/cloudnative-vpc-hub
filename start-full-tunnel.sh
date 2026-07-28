#!/usr/bin/env bash
set -euo pipefail

WORKSPACE="${1:-/mnt/e/code/Coding-Tools-MCP}"
PORT="${CODING_TOOLS_MCP_PORT:-8765}"
TUNNEL_PROVIDER="${CODING_TOOLS_MCP_TUNNEL_PROVIDER:-devtunnel}"

export PATH="$HOME/.local/bin:$PATH"
export CODING_TOOLS_MCP_AUTH_MODE=oauth
export CODING_TOOLS_MCP_OAUTH_PASSWORD="${CODING_TOOLS_MCP_OAUTH_PASSWORD:-$(python3 -c 'import secrets; print(secrets.token_urlsafe(32))')}"
export CODING_TOOLS_MCP_SERVER_URL="${CODING_TOOLS_MCP_SERVER_URL:-https://14kzntl6-8765.jpe1.devtunnels.ms}"

echo "Workspace: $WORKSPACE"
echo "Local MCP: http://127.0.0.1:$PORT/mcp"
echo "OAuth password: $CODING_TOOLS_MCP_OAUTH_PASSWORD"

coding-tools-mcp \
  --workspace "$WORKSPACE" \
  --host 127.0.0.1 \
  --port "$PORT" \
  --permission-mode trusted \
  --oauth-mode &
SERVER_PID=$!
RENEW_PID=""

cleanup() {
  if [[ -n "$RENEW_PID" ]]; then
    kill "$RENEW_PID" 2>/dev/null || true
  fi
  kill "$SERVER_PID" 2>/dev/null || true
}
trap cleanup EXIT INT TERM

sleep 2
if ! kill -0 "$SERVER_PID" 2>/dev/null; then
  echo "coding-tools-mcp exited before the tunnel started" >&2
  exit 1
fi

case "$TUNNEL_PROVIDER" in
  cloudflared)
    cloudflared tunnel --protocol http2 --edge-ip-version 4 --url "http://127.0.0.1:$PORT"
    ;;
  localhost-run)
    ssh -T \
      -o ExitOnForwardFailure=yes \
      -o ServerAliveInterval=30 \
      -o ServerAliveCountMax=3 \
      -o StrictHostKeyChecking=accept-new \
      -R "80:127.0.0.1:$PORT" \
      nokey@localhost.run
    ;;
  devtunnel)
    DEVTUNNEL_BIN="${CODING_TOOLS_MCP_DEVTUNNEL_BIN:-$HOME/bin/devtunnel}"
    DEVTUNNEL_ID="${CODING_TOOLS_MCP_DEVTUNNEL_ID:-coding-tools-mcp-wl765.jpe1}"
    if [[ ! -x "$DEVTUNNEL_BIN" ]]; then
      echo "devtunnel executable not found: $DEVTUNNEL_BIN" >&2
      exit 1
    fi
    "$DEVTUNNEL_BIN" update "$DEVTUNNEL_ID" --expiration 30d >/dev/null
    (
      while sleep "${CODING_TOOLS_MCP_DEVTUNNEL_RENEW_INTERVAL:-604800}"; do
        "$DEVTUNNEL_BIN" update "$DEVTUNNEL_ID" --expiration 30d >/dev/null || \
          echo "WARNING: failed to renew Dev Tunnel expiration" >&2
      done
    ) &
    RENEW_PID=$!
    "$DEVTUNNEL_BIN" host "$DEVTUNNEL_ID"
    ;;
  *)
    echo "Unsupported tunnel provider: $TUNNEL_PROVIDER" >&2
    exit 2
    ;;
esac
