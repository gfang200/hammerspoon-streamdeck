# Hammerspoon Stream Deck Integration

Control your Mac with Stream Deck buttons that trigger Hammerspoon Lua scripts via HTTP.

## Quick Start

### 1. View Current Stream Deck Configuration
```bash
./stream-deck-get.sh
```

This will show all your current Stream Deck buttons, their positions, and what they do.

### 2. Add a New Button

**Option A: Direct App Launch (No Browser, Simplest)**
- Use Stream Deck's "Open" action to directly launch applications
- No HTTP server needed, no browser windows
- Best for simple app launching

**Option B: Via Hammerspoon HTTP Server (More Flexible)**
Add a button that calls Hammerspoon:
```bash
./stream-deck-set.sh -p 0,2 -t "Chrome" -u "http://localhost:8080/chrome"
```

Or use a shell script wrapper to avoid browser windows:
- Point Stream Deck to `/Users/georgefang/code/hammerspoon/open-chrome.sh`
- The script will make a silent HTTP request to Hammerspoon

Options:
- `-p, --position`: Button position as "row,col" (e.g., "0,2" = 1st row, 3rd column)
- `-t, --title`: Text displayed on the button
- `-u, --url`: URL that the button calls (should point to your Hammerspoon server)

### 3. Create the Lua Action Handler

Create a file like `chrome.lua`:
```lua
local M = {}

function M.open()
  os.execute("open -a 'Google Chrome'")
end

return M
```

### 4. Add Route to Server

Edit `server.lua` to add the route:
```lua
local chrome = require("chrome")

["/chrome"] = function()
  chrome.open()
  return "OK", 200, {}
end,
```

### 5. Reload Hammerspoon

Press `Cmd+Shift+R` in Hammerspoon or restart it to load your changes.

## Examples

### Open an Application

**Method 1: Direct (No Browser)**
Configure Stream Deck button as "Open" action pointing to:
- `/Applications/Google Chrome.app`
- `/Applications/Slack.app`
- etc.

**Method 2: Via Hammerspoon with Shell Script (Silent)**
```bash
# Create the shell script
cat > open-slack.sh << 'EOF'
#!/bin/bash
curl -s "http://localhost:8080/slack" > /dev/null 2>&1
EOF
chmod +x open-slack.sh

# Point Stream Deck button to this script using "Open" action
```

**Method 3: Via HTTP (Shows Browser)**
```bash
./stream-deck-set.sh -p 0,2 -t "Slack" -u "http://localhost:8080/slack"
```

Then create `slack.lua`:
```lua
local M = {}
function M.open()
  os.execute("open -a 'Slack'")
end
return M
```

### Run a Shell Script
```bash
./stream-deck-set.sh -p 4,0 -t "Screenshot" -u "http://localhost:8080/screenshot"
```

Then in `server.lua`:
```lua
["/screenshot"] = function()
  os.execute("screencapture -i ~/Desktop/screenshot.png")
  return "OK", 200, {}
end,
```

## Button Position Grid

Stream Deck layout (standard 15-key model):
```
[0,0] [0,1] [0,2]
[1,0] [1,1] [1,2]
[2,0] [2,1] [2,2]
[3,0] [3,1] [3,2]
[4,0] [4,1] [4,2]
```

## Troubleshooting

- **Button not appearing?** Run `./stream-deck-get.sh` to verify it was added
- **Button not working?** Check Hammerspoon console for errors
- **Server not responding?** Make sure Hammerspoon is running and server is started
- **Need to undo?** Backups are created automatically at: `manifest.json.backup.TIMESTAMP`

## Files

- `init.lua` - Main Hammerspoon config
- `server.lua` - HTTP server (port 8080)
- `chrome.lua` - Example action module
- `stream-deck-get.sh` - View button configuration
- `stream-deck-set.sh` - Add buttons
- `.cursorrules` - Complete documentation

## Notes

- Server runs on `http://localhost:8080`
- The scripts automatically restart Stream Deck after adding buttons
- Backups are created before any modifications
- Main profile used: `C8QRKLNO311LP09CKG02NV0ENKZ`

