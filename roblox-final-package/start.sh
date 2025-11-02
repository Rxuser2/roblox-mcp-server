#!/bin/bash

# Roblox MCP Server - Production Startup Script

echo "🚀 Roblox MCP Server - Production Deployment"
echo "============================================"

# Check Node.js
if ! command -v node &> /dev/null; then
    echo "❌ Node.js is not installed. Please install Node.js 16+ first."
    exit 1
fi

echo "✅ Node.js version: $(node -v)"

# Check npm
if ! command -v npm &> /dev/null; then
    echo "❌ npm is not installed. Please install npm first."
    exit 1
fi

echo "✅ npm version: $(npm -v)"

# Install dependencies if needed
if [ ! -d "node_modules" ]; then
    echo "📦 Installing dependencies..."
    npm install
    echo "✅ Dependencies installed"
else
    echo "✅ Dependencies already installed"
fi

# Set environment
export PORT=${PORT:-3000}
export NODE_ENV=production

echo "🔧 Configuration:"
echo "   Port: $PORT"
echo "   Environment: $NODE_ENV"
echo ""

# Create necessary directories
mkdir -p public/scripts
mkdir -p logs

echo "🚀 Starting Roblox MCP Server..."
echo "====================================="
echo ""

# Start the server
node server.js