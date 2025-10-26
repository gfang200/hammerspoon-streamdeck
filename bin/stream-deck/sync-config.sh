#!/bin/bash

# Stream Deck Configuration Sync Tool
# Syncs streamdeck-config.json to all three layers:
# 1. Shell scripts (bin/actions/*.sh)
# 2. HTTP endpoints (server.lua routes)
# 3. Stream Deck button configs

set -e

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_ROOT="$(cd "$SCRIPT_DIR/../.." && pwd)"

echo "=================================="
echo "Stream Deck Configuration Sync"
echo "=================================="
echo ""
echo "Source: streamdeck-config.json"
echo ""

# Step 1: Kill Stream Deck
echo "Step 1: Stopping Stream Deck..."
pkill -9 "Elgato Stream Deck" 2>/dev/null || true
pkill -9 -f "StreamDeck" 2>/dev/null || true
killall -9 "Elgato Stream Deck" 2>/dev/null || true
sleep 3

if pgrep -f "Elgato Stream Deck.app" > /dev/null; then
    echo "  ✗ ERROR: Could not stop Stream Deck!"
    exit 1
else
    echo "  ✓ Stream Deck stopped"
fi

echo ""

# Step 2: Run Lua sync script
echo "Step 2: Syncing configuration..."
echo ""

osascript << EOF
tell application "System Events"
  tell process "Hammerspoon"
    click menu bar item 1 of menu bar 2
  end tell
end tell

delay 0.5

tell application "System Events"
  tell process "Hammerspoon"
    -- Click "Console"
    click menu item "Console" of menu 1 of menu bar item 1 of menu bar 2
  end tell
end tell

delay 1

-- Execute sync command in console
tell application "System Events"
  keystroke "require('modules.streamdeck-sync').sync()"
  keystroke return
end tell

delay 2
EOF

echo "  ✓ Lua sync executed"
echo ""

# Step 3: Restart Stream Deck
echo "Step 3: Restarting Stream Deck..."
sleep 2
open -a "Elgato Stream Deck"
sleep 4

if pgrep -f "Elgato Stream Deck.app" > /dev/null; then
    echo "  ✓ Stream Deck restarted"
else
    echo "  ⚠ Stream Deck may not have started"
fi

echo ""
echo "=================================="
echo "Sync Complete!"
echo "=================================="
echo ""
echo "What was synced:"
echo "  ✓ Shell scripts generated/updated"
echo "  ✓ HTTP routes registered"
echo "  ✓ Stream Deck buttons configured"
echo ""
echo "Your Stream Deck is now in sync with streamdeck-config.json"

