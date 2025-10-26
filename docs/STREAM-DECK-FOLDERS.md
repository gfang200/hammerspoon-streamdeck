# Stream Deck Folders - What We Learned

## How Stream Deck Folders Work

### Folder Structure
A folder consists of two parts:
1. **Folder button** on the main page (or any page)
2. **Folder page** - a separate page directory with its own `manifest.json`

### Folder Button Format
```json
{
  "UUID": "com.elgato.streamdeck.profile.openchild",
  "Settings": {
    "ProfileUUID": "some-uuid-here"
  },
  "Plugin": {
    "Name": "Create Folder",
    "UUID": "com.elgato.streamdeck.profile.openchild",
    "Version": "1.0"
  }
}
```

### Folder Page Structure
The folder page must have a **back button** at position `[0,0]`:
```json
{
  "UUID": "com.elgato.streamdeck.profile.backtoparent",
  "Plugin": {
    "Name": "Open Parent Folder",
    "UUID": "com.elgato.streamdeck.profile.backtoparent",
    "Version": "1.0"
  }
}
```

## The ProfileUUID Mystery

**Key Discovery:** The `ProfileUUID` in the folder button does NOT directly map to the folder page directory name!

- Folder button has: `ProfileUUID: 85c58e9f-75f9-452f-8320-f455d80990b1`
- Folder page directory: `GN2OT7RLW52IW0P0VHATG2CGM4Z`
- These don't match!

**Implication:** Stream Deck maintains an internal mapping (likely in memory or a binary cache) between ProfileUUIDs and page directories. This mapping is created when you use the Stream Deck UI to create a folder.

## How to Programmatically Update Folders

### ✅ What Works: Modifying Existing Folders

**Steps:**
1. Locate the folder page directory (e.g., `Profiles/GN2OT7RLW52IW0P0VHATG2CGM4Z/`)
2. **While Stream Deck is RUNNING**, modify its `manifest.json` to add/remove/change buttons
3. **Manually quit Stream Deck** (⌘Q or File → Quit) - CRITICAL!
4. Reopen Stream Deck
5. Changes will appear ✅

**Why manual quit is required:**
- Programmatic kill (`pkill -9`) forces immediate termination
- Stream Deck doesn't save state properly when force-killed
- Manual quit triggers proper shutdown sequence

### ❌ What Doesn't Work: Creating New Folders

We **cannot reliably create new folders programmatically** because:
1. We can create the folder page directory and manifest
2. We can create the folder button with a ProfileUUID
3. BUT Stream Deck doesn't know how to map that ProfileUUID to our page directory
4. The folder button appears but doesn't work (or doesn't appear at all)

**Workaround:** Create a folder through the Stream Deck UI, then programmatically add buttons to it.

## Best Practices

### For Simple Changes (Adding Buttons to Main Page)
Use `stream-deck-set.sh` - it automatically restarts Stream Deck.

### For Folder Changes
1. **Modify the JSON** while Stream Deck is running
2. **Manually quit** Stream Deck (⌘Q)
3. **Reopen** Stream Deck
4. Verify changes

### Script for Better Restarts
Use `bin/stream-deck/restart-stream-deck.sh` which:
- Tries graceful quit first (like ⌘Q)
- Waits for clean exit
- Only force-kills if needed
- Waits appropriate time before restart

## Example: Adding Buttons to a Folder

```python
import json

folder_path = "Profiles/YOUR_FOLDER_ID/manifest.json"

with open(folder_path, 'r') as f:
    data = json.load(f)

# Add a button at position [1,0]
data['Controllers'][0]['Actions']['1,0'] = {
    "ActionID": "unique-id",
    "LinkedTitle": True,
    "Name": "Open",
    "Plugin": {
        "Name": "Open",
        "UUID": "com.elgato.streamdeck.system.open",
        "Version": "1.0"
    },
    "Settings": {
        "path": "/path/to/your/script.sh"
    },
    "State": 0,
    "States": [{
        "FontFamily": "",
        "FontSize": 11,
        "FontStyle": "",
        "FontUnderline": False,
        "OutlineThickness": 2,
        "ShowTitle": True,
        "Title": "Button\nText",
        "TitleAlignment": "middle",
        "TitleColor": "#ffffff"
    }],
    "UUID": "com.elgato.streamdeck.system.open"
}

with open(folder_path, 'w') as f:
    json.dump(data, f, separators=(',', ':'))

# Now manually quit and reopen Stream Deck!
```

## Current Project Setup

**Monitor Folder:**
- Main page has "🖥 Monitor" folder button at `[3,0]`
- Folder page: `GN2OT7RLW52IW0P0VHATG2CGM4Z`
- Contains:
  - Back button at `[0,0]`
  - 9 monitor control buttons in a 3×3 grid

**To update the Monitor folder:**
```bash
# 1. Edit the manifest.json while Stream Deck runs
vim "/Users/georgefang/Library/Application Support/com.elgato.StreamDeck/ProfilesV2/2EB4D3AC-B30B-4172-9B9A-43A7AEF1E751.sdProfile/Profiles/GN2OT7RLW52IW0P0VHATG2CGM4Z/manifest.json"

# 2. Manually quit Stream Deck (⌘Q)

# 3. Reopen Stream Deck
open -a "Elgato Stream Deck"
```

