# Hammerspoon Logging Guide

## Where to See Logs

### 1. Hammerspoon Console (Real-Time, Best Option)
- Click Hammerspoon menu bar icon → **Console...**
- Or run: `osascript -e 'tell application "System Events" to tell process "Hammerspoon" to click menu bar item 1 of menu bar 2' -e 'tell application "System Events" to tell process "Hammerspoon" to click menu item "Console..." of menu 1 of menu bar item 1 of menu bar 2'`

### 2. Terminal - Live Logs
```bash
tail -f ~/Library/Logs/Hammerspoon/console.log
```

### 3. Recent Logs
```bash
# Last 50 lines
tail -50 ~/Library/Logs/Hammerspoon/console.log

# Search for server activity
grep "Server" ~/Library/Logs/Hammerspoon/console.log
```

## What Logs You'll See

### Server Startup
```
=== Hammerspoon HTTP Server Started ===
Server running on http://localhost:8080
Available routes:
  - /hello
  - /chrome
  - /finder
=======================================
```

### When Stream Deck Button is Pressed
```
[Server] GET /chrome
chrome: Opening Chrome...
chrome: Chrome opened successfully
[Server] Response: /chrome 200
```

## Current Button Configuration

Your Stream Deck buttons now:
- ✅ Call Hammerspoon HTTP server (via shell script)
- ✅ Generate logs in Hammerspoon Console
- ✅ Do NOT open browser windows

### How It Works:
1. Stream Deck button pressed
2. Calls shell script: `/Users/georgefang/code/hammerspoon/open-chrome.sh`
3. Shell script makes silent HTTP request: `curl -s http://localhost:8080/chrome > /dev/null 2>&1`
4. Hammerspoon server receives request and logs it
5. Chrome opens

## Testing

### Test from Terminal:
```bash
# This should open Chrome AND show logs
curl http://localhost:8080/chrome

# Check if server is running
curl http://localhost:8080/hello
```

### Test Stream Deck Button:
1. Open Hammerspoon Console
2. Press Chrome button on Stream Deck
3. You should see logs appear immediately

## Troubleshooting

### No Logs Appearing?
1. Check Hammerspoon Console is open
2. Verify server is running: `curl http://localhost:8080/hello`
3. Reload Hammerspoon: Click menu bar icon → Reload Config

### Server Not Running?
```bash
# Check if port 8080 is in use
lsof -i :8080

# Restart Hammerspoon
osascript -e 'tell application "Hammerspoon" to reload config'
```

### Stream Deck Button Not Working?
1. Verify shell script exists: `ls -la /Users/georgefang/code/hammerspoon/open-chrome.sh`
2. Test script directly: `/Users/georgefang/code/hammerspoon/open-chrome.sh`
3. Check Stream Deck configuration: `./stream-deck-get.sh`

## Log Levels

Current logging includes:
- **Server requests**: Every HTTP request to the server
- **Action execution**: When Chrome/Finder opens
- **Success/Error**: Whether the action succeeded
- **Server startup**: When Hammerspoon loads

## Adding More Logging

To add logging to a new action module:
```lua
local M = {}

function M.myAction()
  hs.logger.new('mymodule', 'info'):i('Starting myAction...')
  
  -- Your action code here
  
  hs.logger.new('mymodule', 'info'):i('myAction completed')
end

return M
```

