#!/bin/bash

# Stream Deck Configuration Reader
# Reads and displays the current Stream Deck button configuration

PROFILE_BASE="$HOME/Library/Application Support/com.elgato.StreamDeck/ProfilesV2/2EB4D3AC-B30B-4172-9B9A-43A7AEF1E751.sdProfile"

echo "Stream Deck Configuration Reader"
echo "================================="
echo ""

# Check if profile base exists
if [ ! -d "$PROFILE_BASE" ]; then
    echo "Error: Stream Deck profile directory not found"
    echo "Expected location: $PROFILE_BASE"
    exit 1
fi

# Get list of all profile directories
PROFILE_DIRS=$(ls "$PROFILE_BASE/Profiles/")

echo "Profiles found in $PROFILE_BASE/Profiles/:"
echo ""

# Display each profile
for profile_dir in $PROFILE_DIRS; do
    manifest_path="$PROFILE_BASE/Profiles/$profile_dir/manifest.json"
    
    if [ -f "$manifest_path" ]; then
        echo "=== Profile: $profile_dir ==="
        echo ""
        
        # Pretty print the JSON using python (available on macOS)
        if command -v python3 &> /dev/null; then
            python3 -c "
import json
import sys

try:
    with open('$manifest_path', 'r') as f:
        data = json.load(f)
    
    if 'Controllers' in data and data['Controllers'] and 'Actions' in data['Controllers'][0]:
        actions = data['Controllers'][0]['Actions']
        positions = sorted(actions.keys(), key=lambda x: (int(x.split(',')[0]), int(x.split(',')[1])))
        
        for pos in positions:
            action = actions[pos]
            name = action.get('Name', 'Unknown')
            uuid = action.get('UUID', 'Unknown')
            
            print(f'  [{pos}] {name}')
            
            if 'States' in action and action['States'] and 'Title' in action['States'][0]:
                title = action['States'][0]['Title']
                if title and title != name:
                    print(f'      Title: {title}')
            
            if 'Settings' in action and 'path' in action['Settings']:
                url = action['Settings']['path']
                print(f'      URL: {url}')
            
            # Simplify UUID display
            if 'streamdeck' in uuid:
                action_type = uuid.split('.')[-1]
                print(f'      Type: {action_type}')
            else:
                print(f'      Type: {uuid}')
            print()
    else:
        print('  No actions found in this profile')
        
except Exception as e:
    print(f'  Error parsing profile: {e}')
" 2>/dev/null
        else
            echo "  (Install python3 to see formatted output)"
            echo "  Raw JSON file: $manifest_path"
        fi
        
        echo ""
    fi
done

echo "================================="
echo "To add a new button, use: ./stream-deck-set.sh"

