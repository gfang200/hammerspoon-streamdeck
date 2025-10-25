# Stream Deck Restart Issues

## Problem
The `killall` command doesn't always fully stop Stream Deck, causing configuration changes not to appear.

## Solution
**Manual restart is most reliable:**

1. **Quit Stream Deck completely:**
   - Click the Stream Deck icon in the menu bar
   - Select "Quit Elgato Stream Deck"
   - OR press Cmd+Q while Stream Deck app is focused

2. **Wait 3-5 seconds** for processes to fully terminate

3. **Reopen Stream Deck:**
   - Open from Applications folder
   - OR Spotlight search: "Stream Deck"

## Why This Happens
- Stream Deck runs multiple background processes
- `killall` may not stop all of them
- The app caches button configurations
- Only a full restart forces it to reload from disk

## After Adding Buttons
Always manually quit and restart Stream Deck for best results, even if the script says it restarted successfully.

