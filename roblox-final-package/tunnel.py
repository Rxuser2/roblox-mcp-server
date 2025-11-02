#!/usr/bin/env python3
"""
Local Tunnel Server for Roblox MCP
Creates a simple HTTP tunnel service that can be accessed via port forwarding or reverse proxy
"""

import http.server
import socketserver
import threading
import time
import sys
import os
import json
from urllib.parse import urlparse, parse_qs
import urllib.request
import urllib.error

class TunnelHandler(http.server.SimpleHTTPRequestHandler):
    def __init__(self, *args, **kwargs):
        self.target_server = "http://localhost:3001"
        super().__init__(*args, **kwargs)
    
    def do_GET(self):
        if self.path == '/tunnel':
            self.send_tunnel_info()
            return
        
        # Proxy to target server
        target_url = self.target_server + self.path
        try:
            with urllib.request.urlopen(target_url) as response:
                content = response.read()
                self.send_response(response.status)
                for header, value in response.headers.items():
                    if header.lower() not in ['transfer-encoding', 'connection']:
                        self.send_header(header, value)
                self.end_headers()
                self.wfile.write(content)
        except Exception as e:
            self.send_error(500, f"Tunnel error: {str(e)}")
    
    def do_POST(self):
        if self.path.startswith('/tunnel'):
            if self.path == '/tunnel/test':
                self.test_connection()
                return
            elif self.path == '/tunnel/status':
                self.tunnel_status()
                return
        
        # Proxy POST requests
        content_length = int(self.headers.get('Content-Length', 0))
        post_data = self.rfile.read(content_length)
        
        target_url = self.target_server + self.path
        try:
            req = urllib.request.Request(target_url, data=post_data, headers=self.headers)
            req.get_method = lambda: 'POST'
            
            with urllib.request.urlopen(req) as response:
                content = response.read()
                self.send_response(response.status)
                for header, value in response.headers.items():
                    if header.lower() not in ['transfer-encoding', 'connection']:
                        self.send_header(header, value)
                self.end_headers()
                self.wfile.write(content)
        except Exception as e:
            self.send_error(500, f"Tunnel error: {str(e)}")
    
    def send_tunnel_info(self):
        info = {
            "status": "tunnel_active",
            "mcp_server": "http://localhost:3001",
            "public_endpoints": [
                "GET /health",
                "POST /receiveScript", 
                "GET /scripts",
                "GET /scripts/:id"
            ],
            "instructions": {
                "roblox_plugin": {
                    "server_url": "http://localhost:3001/receiveScript",
                    "instructions": "Use localhost if running locally, or configure port forwarding"
                },
                "external_access": "Configure router port forwarding to this machine's IP on port 3001"
            }
        }
        
        self.send_response(200)
        self.send_header('Content-Type', 'application/json')
        self.end_headers()
        self.wfile.write(json.dumps(info, indent=2).encode())
    
    def test_connection(self):
        try:
            with urllib.request.urlopen("http://localhost:3001/health") as response:
                data = json.loads(response.read().decode())
                self.send_response(200)
                self.send_header('Content-Type', 'application/json')
                self.end_headers()
                self.wfile.write(json.dumps({"status": "success", "server_response": data}).encode())
        except Exception as e:
            self.send_response(500)
            self.send_header('Content-Type', 'application/json')
            self.end_headers()
            self.wfile.write(json.dumps({"status": "error", "error": str(e)}).encode())
    
    def tunnel_status(self):
        self.send_tunnel_info()
    
    def log_message(self, format, *args):
        print(f"[Tunnel] {format % args}")

def start_tunnel_server(port=3002):
    """Start the tunnel server"""
    try:
        with socketserver.ThreadingTCPServer(("", port), TunnelHandler) as httpd:
            print(f"🌐 Tunnel server started on port {port}")
            print(f"📡 Tunnel URL: http://localhost:{port}/tunnel")
            print(f"🎮 MCP Server: http://localhost:3001")
            print("\n🔗 Available endpoints:")
            print(f"   Health: http://localhost:{port}/health")
            print(f"   Scripts: http://localhost:{port}/scripts")
            print(f"   Receive Script: http://localhost:{port}/receiveScript")
            print("\n📋 For Roblox plugin, use: http://localhost:3001/receiveScript")
            print("\n⚠️  For external access:")
            print("   1. Configure router port forwarding (3001 -> your-machine-ip:3001)")
            print("   2. Use the public IP in your Roblox plugin")
            print("\nPress Ctrl+C to stop the tunnel")
            
            httpd.serve_forever()
    except KeyboardInterrupt:
        print("\n🛑 Tunnel server stopped")
    except Exception as e:
        print(f"❌ Tunnel server error: {e}")

if __name__ == "__main__":
    port = int(os.environ.get('TUNNEL_PORT', 3002))
    start_tunnel_server(port)
