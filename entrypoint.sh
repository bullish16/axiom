#!/bin/bash
set -e

VNC_PASSWORD=${VNC_PASSWORD:-"axiom123"}
RESOLUTION=${RESOLUTION:-"1280x720x24"}

# Start virtual display
echo "[*] Starting Xvfb..."
Xvfb :99 -screen 0 $RESOLUTION &
sleep 2

# Start VNC server
echo "[*] Starting x11vnc..."
x11vnc -display :99 -forever -shared -rfbauth /tmp/.vncpass -rfbport 5900 &
x11vnc -storepasswd "$VNC_PASSWORD" /tmp/.vncpass 2>/dev/null || true
# Restart with password
killall x11vnc 2>/dev/null || true
sleep 1
x11vnc -display :99 -forever -shared -rfbauth /tmp/.vncpass -rfbport 5900 &
sleep 1

# Start noVNC (web-based VNC client)
echo "[*] Starting noVNC on port 6080..."
websockify --web /usr/share/novnc 6080 localhost:5900 &
sleep 1

# Build chromium flags
CHROME_FLAGS="--no-sandbox --disable-gpu --disable-dev-shm-usage --disable-software-rasterizer"
CHROME_FLAGS="$CHROME_FLAGS --window-size=1280,720 --start-maximized"
CHROME_FLAGS="$CHROME_FLAGS --user-data-dir=/app/data/chrome-profile"

# Load Phantom extension if exists
if [ -d "/app/extensions/phantom" ]; then
    CHROME_FLAGS="$CHROME_FLAGS --load-extension=/app/extensions/phantom"
    echo "[*] Phantom extension loaded"
elif [ -f "/app/extensions/phantom.crx" ]; then
    echo "[!] Found phantom.crx - extract it first (see README)"
fi

# Start Chromium with Axiom Oracle
echo "[*] Starting Chromium..."
chromium-browser $CHROME_FLAGS "https://axiomoracle.xyz/dashboard" &

echo "========================================="
echo "  Axiom Oracle VPS Node Running!"
echo "  VNC Web Access: http://localhost:6080"
echo "  VNC Password: $VNC_PASSWORD"
echo "========================================="

# Keep container alive
wait
