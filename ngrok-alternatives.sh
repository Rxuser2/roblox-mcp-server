#!/bin/bash

# ngrok Alternative Solutions for Roblox MCP Server
# This script provides multiple tunnel solutions

echo "🌐 NGROK ALTERNATIVES FOR ROBLOX MCP SERVER"
echo "=========================================="
echo ""

# Function to download ngrok
install_ngrok() {
    echo "📥 Installing ngrok..."
    
    # Try to download ngrok
    if command -v curl >/dev/null 2>&1; then
        cd /tmp
        curl -s https://bin.equinox.io/c/bNyj1mQVY4c/ngrok-v3-stable-linux-amd64.tgz -o ngrok.tgz
        if [ -f ngrok.tgz ]; then
            tar -xzf ngrok.tgz
            sudo mv ngrok /usr/local/bin/ 2>/dev/null || mv ngrok ~/ngrok
            chmod +x ~/ngrok
            echo "✅ ngrok installed successfully!"
            return 0
        fi
    fi
    
    echo "❌ Failed to download ngrok"
    return 1
}

# Function to start ngrok tunnel
start_ngrok() {
    echo "🚀 Starting ngrok tunnel for port 3001..."
    
    # Check if ngrok is available
    if [ -f ~/ngrok ]; then
        NGROK_CMD="~/ngrok"
    elif command -v ngrok >/dev/null 2>&1; then
        NGROK_CMD="ngrok"
    else
        echo "❌ ngrok not found. Installing..."
        if install_ngrok; then
            NGROK_CMD="~/ngrok"
        else
            return 1
        fi
    fi
    
    # Start ngrok in background
    $NGROK_CMD http 3001 &
    NGROK_PID=$!
    
    echo "⏳ Waiting for ngrok to start..."
    sleep 5
    
    # Get tunnel URL from ngrok
    if command -v curl >/dev/null 2>&1; then
        TUNNEL_URL=$(curl -s http://localhost:4040/api/tunnels 2>/dev/null | grep -o 'https://[^"]*\.ngrok\.io' | head -1)
        if [ -n "$TUNNEL_URL" ]; then
            echo "🎉 SUCCESS! Your public URL: $TUNNEL_URL"
            echo ""
            echo "📋 Roblox Plugin Configuration:"
            echo "local serverEndpoint = \"$TUNNEL_URL\""
            echo ""
            echo "🔗 Available Endpoints:"
            echo "Health: $TUNNEL_URL/health"
            echo "Scripts: $TUNNEL_URL/scripts"
            echo "Receive: $TUNNEL_URL/receiveScript"
            echo ""
            echo "🛑 To stop: kill $NGROK_PID"
        else
            echo "❌ Could not get tunnel URL. Check ngrok status"
        fi
    fi
}

# Function to start Cloudflare tunnel
start_cloudflare() {
    echo "🌩️  Starting Cloudflare Tunnel..."
    
    if command -v cloudflared >/dev/null 2>&1; then
        cloudflared tunnel --url http://localhost:3001 &
        echo "✅ Cloudflare Tunnel started"
        echo "📋 Check cloudflared output for public URL"
    else
        echo "❌ cloudflared not found"
        echo "📥 Install from: https://developers.cloudflare.com/cloudflare-one/connections/connect-apps/install-and-setup/tunnel-guide/"
    fi
}

# Function to create local tunnel server
start_local_tunnel() {
    echo "🔧 Starting local tunnel server on port 3002..."
    
    python3 /workspace/roblox-final-package/tunnel.py &
    TUNNEL_PID=$!
    
    sleep 2
    echo "✅ Local tunnel server started"
    echo ""
    echo "🌐 Local Tunnel:"
    echo "   URL: http://localhost:3002"
    echo "   Health: http://localhost:3002/health"
    echo "   Scripts: http://localhost:3002/scripts"
    echo "   Receive: http://localhost:3002/receiveScript"
    echo ""
    echo "🛑 To stop: kill $TUNNEL_PID"
    
    # Wait for user input
    read -p "Press Enter to stop the tunnel..."
    kill $TUNNEL_PID 2>/dev/null || true
}

# Function to provide router instructions
router_instructions() {
    echo "🏠 ROUTER PORT FORWARDING INSTRUCTIONS"
    echo "===================================="
    echo ""
    echo "To make your server accessible from outside:"
    echo ""
    echo "1. 📍 Find your local IP address:"
    if command -v hostname >/dev/null 2>&1; then
        echo "   hostname -I | awk '{print \$1}'"
        echo "   Your IP: $(hostname -I | awk '{print $1}')"
    fi
    echo ""
    echo "2. 🔧 Router Setup:"
    echo "   - Access router admin (usually 192.168.1.1 or 192.168.0.1)"
    echo "   - Find 'Port Forwarding' or 'Virtual Server'"
    echo "   - Add rule: External Port 3001 -> Internal IP:3001"
    echo "   - Protocol: TCP"
    echo ""
    echo "3. 🌍 Get your Public IP:"
    echo "   curl ifconfig.me"
    echo ""
    echo "4. 🎮 Roblox Plugin:"
    echo "   local serverEndpoint = \"http://YOUR_PUBLIC_IP:3001\""
    echo ""
    echo "⚠️  Security Note: This exposes your server to the internet!"
}

# Main menu
echo "Choose a tunnel solution:"
echo "1) ngrok (requires installation)"
echo "2) Cloudflare Tunnel"
echo "3) Local Tunnel Server (port 3002)"
echo "4) Router Port Forwarding Instructions"
echo "5) All options"
echo ""

read -p "Enter your choice (1-5): " choice

case $choice in
    1)
        start_ngrok
        ;;
    2)
        start_cloudflare
        ;;
    3)
        start_local_tunnel
        ;;
    4)
        router_instructions
        ;;
    5)
        echo "Running all solutions..."
        echo ""
        start_ngrok
        echo ""
        start_local_tunnel
        ;;
    *)
        echo "❌ Invalid choice"
        ;;
esac
