#!/bin/bash

# Hammerspoon Button Usage Stats Viewer

echo "=================================="
echo "BUTTON USAGE STATISTICS"
echo "=================================="
echo ""

# Check if usage stats file exists
STATS_FILE="$HOME/.hammerspoon/usage-stats.json"

if [ ! -f "$STATS_FILE" ]; then
    echo "No usage data found yet."
    echo ""
    echo "Start using your Stream Deck buttons and come back to see statistics!"
    exit 0
fi

# Option 1: View in browser (formatted HTML report)
if command -v python3 &> /dev/null; then
    echo "Fetching usage report from Hammerspoon server..."
    echo ""
    
    # Get the report from Hammerspoon
    REPORT=$(curl -s http://localhost:8080/usage/stats)
    
    if [ $? -eq 0 ] && [ -n "$REPORT" ]; then
        echo "$REPORT"
        echo ""
        echo "=================================="
        echo ""
        echo "💡 TIP: Your top 3-5 most used buttons should be on the home screen!"
        echo ""
        echo "Available commands:"
        echo "  curl http://localhost:8080/usage/stats  - View full report"
        echo "  curl http://localhost:8080/usage/top    - Get top 5 as JSON"
        echo "  curl http://localhost:8080/usage/reset  - Reset all statistics"
    else
        echo "⚠ Could not fetch report. Is Hammerspoon running?"
        echo ""
        echo "Raw stats file contents:"
        cat "$STATS_FILE"
    fi
else
    echo "Python3 not found. Showing raw JSON:"
    cat "$STATS_FILE"
fi

