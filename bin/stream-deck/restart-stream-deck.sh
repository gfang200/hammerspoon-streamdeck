#!/bin/bash

# Stream Deck Restart Script
# Use this after modifying folder configurations

echo "Restarting Stream Deck..."
echo ""
echo "Method 1: Graceful quit (preferred)"

# Try graceful quit via AppleScript (simulates Cmd+Q)
osascript -e 'tell application "Elgato Stream Deck" to quit' 2>/dev/null && echo "✓ Graceful quit initiated" || echo "⚠ Graceful quit failed"

# Wait for it to actually quit
echo "Waiting for Stream Deck to exit..."
for i in {1..10}; do
    if ! pgrep -f "Elgato Stream Deck.app" > /dev/null; then
        echo "✓ Stream Deck exited cleanly"
        break
    fi
    sleep 1
    echo "  ...waiting ($i/10)"
done

# If still running after 10 seconds, force kill
if pgrep -f "Elgato Stream Deck.app" > /dev/null; then
    echo "⚠ Stream Deck didn't exit gracefully, force killing..."
    pkill -9 "Elgato Stream Deck"
    sleep 2
fi

# Wait a bit before restarting
sleep 2

# Restart Stream Deck
echo "Starting Stream Deck..."
open -a "Elgato Stream Deck"

# Wait for it to start
sleep 3

if pgrep -f "Elgato Stream Deck.app" > /dev/null; then
    echo "✓ Stream Deck restarted successfully"
    echo ""
    echo "Your configuration changes should now be visible!"
else
    echo "⚠ Stream Deck may not have started. Please open it manually."
fi
