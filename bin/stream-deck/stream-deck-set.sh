#!/bin/bash

# Stream Deck Configuration Writer
# Adds buttons to Stream Deck and restarts the application

PROFILE_BASE="$HOME/Library/Application Support/com.elgato.StreamDeck/ProfilesV2/2EB4D3AC-B30B-4172-9B9A-43A7AEF1E751.sdProfile"
MAIN_PROFILE="$PROFILE_BASE/Profiles/AFM1Q61NQ942J6CF4K7KVC58G8Z/manifest.json"

# Default values
POSITION=""
TITLE="Button"
URL="http://localhost:8080/"
PROFILE="$MAIN_PROFILE"

# Parse command line arguments
while [[ $# -gt 0 ]]; do
    case $1 in
        -p|--position)
            POSITION="$2"
            shift 2
            ;;
        -t|--title)
            TITLE="$2"
            shift 2
            ;;
        -u|--url)
            URL="$2"
            shift 2
            ;;
        --profile)
            PROFILE="$2"
            shift 2
            ;;
        -h|--help)
            cat << EOF
Stream Deck Button Setter

Usage: ./stream-deck-set.sh [options]

Options:
  -p, --position    Button position in format "col,row" (e.g., "0,2")
                    IMPORTANT: First number = column (0-4), Second = row (0-2)
                    Example: "0,0" = top-left, "1,2" = column 2, row 3
  -t, --title       Button title to display
  -u, --url         URL to call when button is pressed
  --profile         Path to profile manifest.json (defaults to main profile)
  -h, --help        Show this help message

Stream Deck Coordinate System:
  [0,0] [1,0] [2,0] [3,0] [4,0]  ← Row 0 (top)
  [0,1] [1,1] [2,1] [3,1] [4,1]  ← Row 1 (middle)
  [0,2] [1,2] [2,2] [3,2] [4,2]  ← Row 2 (bottom)

Examples:
  ./stream-deck-set.sh -p 0,2 -t "Chrome" -u "http://localhost:8080/chrome"
  ./stream-deck-set.sh -p 1,2 -t "Slack" -u "http://localhost:8080/slack"
EOF
            exit 0
            ;;
        *)
            echo "Unknown argument: $1"
            echo "Use --help for usage information"
            exit 1
            ;;
    esac
done

echo "Stream Deck Button Setter"
echo "========================="
echo ""

# Validate required arguments
if [ -z "$POSITION" ]; then
    echo "Error: --position is required"
    echo "Use --help for usage information"
    exit 1
fi

# Validate position format
if ! [[ "$POSITION" =~ ^[0-9]+,[0-9]+$ ]]; then
    echo "Error: Position must be in format 'col,row' (e.g., '0,2')"
    echo "Note: First number = column (0-4), Second = row (0-2)"
    exit 1
fi

echo "Configuration:"
echo "  Position: $POSITION"
echo "  Title: $TITLE"
echo "  URL: $URL"
echo "  Profile: $PROFILE"
echo ""

# Check if profile exists
if [ ! -f "$PROFILE" ]; then
    echo "Error: Profile not found at $PROFILE"
    exit 1
fi

# Create backup
BACKUP_PATH="${PROFILE}.backup.$(date +%Y%m%d_%H%M%S)"
cp "$PROFILE" "$BACKUP_PATH"
echo "✓ Created backup: $BACKUP_PATH"

# Check if position already exists
if grep -q "\"$POSITION\":" "$PROFILE"; then
    echo "Warning: Position $POSITION already has a button"
    echo "This will NOT replace it (to avoid conflicts)"
    echo "Please choose a different position or manually remove the existing button"
    exit 1
fi

# Generate unique action ID
ACTION_ID="button-$(date +%s)-$(openssl rand -hex 4)"

# Create button JSON using Python for proper JSON handling
python3 << EOF
import json
import sys

try:
    # Read current configuration
    with open('$PROFILE', 'r') as f:
        data = json.load(f)
    
    # Create new button
    new_button = {
        "ActionID": "$ACTION_ID",
        "LinkedTitle": True,
        "Name": "Website",
        "Settings": {
            "openInBrowser": True,
            "path": "$URL"
        },
        "State": 0,
        "States": [{
            "FontFamily": "",
            "FontSize": 12,
            "FontStyle": "",
            "FontUnderline": False,
            "OutlineThickness": 2,
            "ShowTitle": True,
            "Title": "$TITLE",
            "TitleAlignment": "bottom",
            "TitleColor": "#ffffff"
        }],
        "UUID": "com.elgato.streamdeck.system.website"
    }
    
    # Add button to actions
    if 'Controllers' in data and data['Controllers'] and 'Actions' in data['Controllers'][0]:
        data['Controllers'][0]['Actions']['$POSITION'] = new_button
    else:
        print("Error: Invalid profile structure", file=sys.stderr)
        sys.exit(1)
    
    # Write back
    with open('$PROFILE', 'w') as f:
        json.dump(data, f, separators=(',', ':'))
    
    print("✓ Button added successfully!", file=sys.stderr)
    
except Exception as e:
    print(f"Error: {e}", file=sys.stderr)
    sys.exit(1)
EOF

if [ $? -ne 0 ]; then
    echo "Error: Failed to add button"
    echo "Restoring backup..."
    mv "$BACKUP_PATH" "$PROFILE"
    exit 1
fi

# Restart Stream Deck
echo ""
echo "Restarting Stream Deck application..."
echo "NOTE: For folder changes, manual restart may be more reliable."
echo ""

# Try graceful quit first (like Cmd+Q)
osascript -e 'tell application "Elgato Stream Deck" to quit' 2>/dev/null && echo "✓ Graceful quit sent" || echo "⚠ Graceful quit failed"

# Wait for clean exit
echo "Waiting for Stream Deck to exit..."
for i in {1..10}; do
    if ! pgrep -f "Elgato Stream Deck.app" > /dev/null; then
        echo "✓ Stream Deck exited cleanly"
        break
    fi
    sleep 1
done

# Force kill if still running
if pgrep -f "Elgato Stream Deck.app" > /dev/null; then
    echo "⚠ Force killing Stream Deck..."
    pkill -9 -f "Stream Deck" 2>/dev/null || true
    sleep 2
fi

# Wait before restart
sleep 2

# Start Stream Deck
open -a "Elgato Stream Deck"
sleep 3

# Verify it's running
if ps aux | grep "Elgato Stream Deck.app" | grep -v grep > /dev/null; then
    echo "✓ Stream Deck restarted successfully"
else
    echo "⚠ Stream Deck may not have restarted. Please open it manually from Applications."
fi

echo ""
echo "========================="
echo "Done! Your new button should appear on the Stream Deck."

