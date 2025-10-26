#!/bin/bash

# Stream Deck Configuration Updater
# This script ensures Stream Deck is completely stopped before making changes,
# then starts it fresh with the new configuration.

set -e  # Exit on error

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

echo "=================================="
echo "Stream Deck Safe Configuration Update"
echo "=================================="
echo ""

# Step 1: Kill Stream Deck completely
echo "Step 1: Stopping Stream Deck..."
pkill -9 "Elgato Stream Deck" 2>/dev/null && echo "  ✓ Killed Stream Deck process" || echo "  ℹ Stream Deck was not running"

# Also kill any related processes
pkill -9 -f "StreamDeck" 2>/dev/null && echo "  ✓ Killed related processes" || true

# Wait for processes to fully terminate
sleep 2

# Verify it's dead
if pgrep -f "Elgato Stream Deck.app" > /dev/null; then
    echo "  ⚠ Stream Deck still running, trying harder..."
    killall -9 "Elgato Stream Deck" 2>/dev/null || true
    sleep 2
fi

if pgrep -f "Elgato Stream Deck.app" > /dev/null; then
    echo "  ✗ ERROR: Could not kill Stream Deck!"
    exit 1
else
    echo "  ✓ Stream Deck is completely stopped"
fi

echo ""

# Step 2: Wait a moment for file system to settle
echo "Step 2: Waiting for file system to settle..."
sleep 1
echo "  ✓ Ready to modify configuration"
echo ""

# Step 3: Run the configuration change (passed as argument or from stdin)
if [ $# -eq 0 ]; then
    echo "Step 3: Ready for configuration changes"
    echo ""
    echo "Stream Deck is stopped. You can now:"
    echo "  1. Modify configuration files"
    echo "  2. Press Enter when done to restart Stream Deck"
    read -p ""
else
    echo "Step 3: Executing configuration script..."
    "$@"
    echo "  ✓ Configuration updated"
    echo ""
fi

# Step 4: Restart Stream Deck
echo "Step 4: Starting Stream Deck..."
open -a "Elgato Stream Deck"

# Wait for it to start
sleep 3

# Verify it started
for i in {1..5}; do
    if pgrep -f "Elgato Stream Deck.app" > /dev/null; then
        echo "  ✓ Stream Deck started successfully!"
        echo ""
        echo "=================================="
        echo "Configuration update complete!"
        echo "=================================="
        exit 0
    fi
    sleep 1
done

echo "  ⚠ Stream Deck may not have started. Please open it manually."
echo ""

