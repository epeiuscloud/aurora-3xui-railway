#!/bin/bash
set -e

echo "🚀 Launching panel with reverse proxy..."

export GATEWAY_PORT="${PORT:-80}"

cd /usr/local/x-ui

echo "⚙️  Configuring panel access path..."
./x-ui setting -port 2053 -webBasePath /managepanel/ || true

echo "⚙️  Generating nginx configuration for port: $GATEWAY_PORT"
envsubst '${GATEWAY_PORT}' < /etc/nginx/nginx.conf.template > /etc/nginx/nginx.conf

echo "▶️  Launching x-ui service in background..."
./x-ui &
PANEL_PID=$!
sleep 2

echo "▶️  Launching gateway on port $GATEWAY_PORT..."
nginx -t
exec nginx -g "daemon off;"
