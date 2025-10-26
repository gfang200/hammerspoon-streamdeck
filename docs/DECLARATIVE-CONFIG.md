# Stream Deck Declarative Configuration

This system allows you to manage your entire Stream Deck setup through a single JSON file: `streamdeck-config.json`.

## Architecture

The configuration is the **single source of truth** that syncs to three layers:

1. **Shell Scripts** (`bin/actions/*.sh`) - Executable scripts that trigger HTTP calls
2. **HTTP Endpoints** (`server.lua` routes) - Server routes that call Lua functions  
3. **Stream Deck Buttons** (Stream Deck config files) - Physical button configurations

```
streamdeck-config.json (Source of Truth)
         ↓
    sync-config.sh
         ↓
    ┌────┴────┬──────────────┬─────────────────┐
    ↓         ↓              ↓                 ↓
Scripts   Endpoints   Stream Deck       Lua Actions
(.sh)     (HTTP)      (JSON)            (modules)
```

## Configuration Structure

### Top Level
```json
{
  "version": "1.0",
  "profile": {
    "name": "Lua Server",
    "uuid": "...",
    "main_page_id": "..."
  },
  "pages": { ... },
  "actions": { ... }
}
```

### Pages
Define your Stream Deck pages and folders:

```json
"pages": {
  "home": {
    "id": "AFM1Q61NQ942J6CF4K7KVC58G8Z",
    "name": "Home",
    "buttons": [ ... ]
  },
  "monitor_folder": {
    "id": "GN2OT7RLW52IW0P0VHATG2CGM4Z",
    "name": "Monitor Controls",
    "buttons": [ ... ]
  }
}
```

### Buttons
Three types of buttons:

**1. Back Button (for folders)**
```json
{
  "position": "0,0",
  "type": "back",
  "title": "Back"
}
```

**2. Folder Button**
```json
{
  "position": "0,0",
  "type": "folder",
  "title": "🖥\nMonitor",
  "folder": "monitor_folder"
}
```

**3. Action Button**
```json
{
  "position": "1,0",
  "type": "action",
  "title": "⬆\nTop\nThird",
  "action": "vertical.top",
  "endpoint": "/vertical/top",
  "script": "vertical-top.sh",
  "description": "Move window to top third"
}
```

### Actions
Map action IDs to Lua modules:

```json
"actions": {
  "screen": {
    "module": "modules.actions.screen-halves",
    "functions": {
      "fullScreen": {
        "name": "Full Screen",
        "tracking_name": "Full Screen"
      }
    }
  }
}
```

## Usage

### 1. Edit Configuration
Edit `streamdeck-config.json` to add/remove/modify buttons:

```bash
vim streamdeck-config.json
```

### 2. Sync Everything
Run the sync script to update all three layers:

```bash
./bin/stream-deck/sync-config.sh
```

This will:
1. Stop Stream Deck
2. Generate shell scripts
3. Update HTTP routes
4. Write Stream Deck configuration
5. Restart Stream Deck

### 3. Manual Sync (from Lua)
You can also sync from the Hammerspoon console:

```lua
require('modules.streamdeck-sync').sync()
```

## Adding a New Button

1. **Add to configuration:**
```json
{
  "position": "4,2",
  "type": "action",
  "title": "New\nButton",
  "action": "mymodule.myFunction",
  "endpoint": "/my/endpoint",
  "script": "my-script.sh",
  "description": "My new action"
}
```

2. **Define the action mapping:**
```json
"actions": {
  "mymodule": {
    "module": "modules.actions.my-module",
    "functions": {
      "myFunction": {
        "name": "My Function",
        "tracking_name": "My Function"
      }
    }
  }
}
```

3. **Create the Lua module** (if it doesn't exist):
```lua
-- modules/actions/my-module.lua
local M = {}

function M.myFunction()
  -- Your code here
  hs.alert.show("My Function!")
end

return M
```

4. **Run sync:**
```bash
./bin/stream-deck/sync-config.sh
```

Done! The script, endpoint, and button are all created automatically.

## Adding a New Folder

1. **Add the folder page:**
```json
"my_tools_folder": {
  "id": "NEWTOOLSPAGE123456789ABC",
  "name": "My Tools",
  "buttons": [
    {
      "position": "0,0",
      "type": "back",
      "title": "Back"
    },
    {
      "position": "1,0",
      "type": "action",
      "title": "Tool 1",
      "action": "tools.tool1",
      "endpoint": "/tools/tool1",
      "script": "tool1.sh"
    }
  ]
}
```

2. **Add folder button to home page:**
```json
{
  "position": "0,1",
  "type": "folder",
  "title": "🔧\nTools",
  "folder": "my_tools_folder"
}
```

3. **Run sync**

## Benefits

✅ **Single source of truth** - One JSON file defines everything
✅ **No manual coordination** - Scripts, endpoints, and buttons stay in sync
✅ **Easy to reorganize** - Just change positions in JSON
✅ **Version control friendly** - JSON is easy to diff and merge
✅ **Declarative** - Define what you want, not how to create it
✅ **Portable** - Backup/share your entire setup as one file

## File Locations

- **Configuration**: `streamdeck-config.json`
- **Sync Module**: `modules/streamdeck-sync.lua`
- **Sync Script**: `bin/stream-deck/sync-config.sh`
- **Generated Scripts**: `bin/actions/*.sh`
- **Stream Deck Config**: `~/Library/Application Support/com.elgato.StreamDeck/...`

## Tips

- Always edit `streamdeck-config.json`, never edit generated files
- Run sync after any configuration changes
- Backup your config file regularly
- Use descriptive action names for better tracking stats
- Position format is "column,row" (e.g., "0,0" = top-left)

