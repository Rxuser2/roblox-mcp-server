#!/bin/bash

# Roblox MCP Server with Tunnel Access
# This script starts the server and provides tunnel access

set -e

echo "🚀 Starting Roblox MCP Server with Tunnel Access"
echo "=============================================="
echo ""

# Check if server is already running
if lsof -i :3001 > /dev/null 2>&1; then
    echo "✅ MCP Server already running on port 3001"
else
    echo "🔧 Starting MCP Server..."
    cd /workspace/roblox-final-package
    npm install > /dev/null 2>&1 || echo "⚠️  npm install skipped"
    node server.js &
    sleep 3
    echo "✅ MCP Server started"
fi

# Test server
echo "🧪 Testing server..."
if curl -s http://localhost:3001/health > /dev/null; then
    echo "✅ Server responding"
else
    echo "❌ Server not responding"
    exit 1
fi

echo ""
echo "🌐 Tunnel Solutions Available:"
echo "=============================="
echo ""
echo "1. 🏠 Local Access (Works immediately):"
echo "   Server URL: http://localhost:3001"
echo "   Roblox Plugin: http://localhost:3001/receiveScript"
echo ""
echo "2. 🌍 Public Access Options:"
echo ""
echo "   Option A - ngrok (if installed):"
echo "   Install: https://ngrok.com/download"
echo "   Command: ngrok http 3001"
echo "   Result:  https://random-id.ngrok.io"
echo ""
echo "   Option B - Cloudflare Tunnel:"
echo "   Install: https://developers.cloudflare.com/cloudflare-one/connections/connect-apps/install-and-setup/tunnel-guide/"
echo "   Command: cloudflared tunnel --url http://localhost:3001"
echo ""
echo "   Option C - Railway Deploy:"
echo "   Upload to GitHub, deploy to Railway.app"
echo "   Get: https://your-app.railway.app"
echo ""
echo "3. 🔧 Router Port Forwarding:"
echo "   - Forward port 3001 to your machine's IP"
echo "   - Use your public IP in Roblox plugin"
echo ""

# Try to start tunnel server
echo "🔧 Starting local tunnel server on port 3002..."
python3 /workspace/roblox-final-package/tunnel.py &
TUNNEL_PID=$!

sleep 2
echo "✅ Tunnel server started on port 3002"

echo ""
echo "🎮 Ready to Use!"
echo "==============="
echo ""
echo "📋 Quick Test:"
echo "curl http://localhost:3001/health"
echo ""
echo "🎯 Roblox Plugin Configuration:"
echo "local serverEndpoint = \"http://localhost:3001\""
echo ""
echo "🛑 To stop: kill $TUNNEL_PID"

# Start tunnel server in background
wait
