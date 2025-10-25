# Project Structure

```
hammerspoon/
├── init.lua                          # Main Hammerspoon config
├── server.lua                        # HTTP server module
├── README.md                         # Main documentation
├── .cursorrules                      # Project rules & architecture
│
├── modules/                          # Lua modules
│   ├── actions/                      # Action modules
│   │   ├── chrome.lua               # Chrome automation
│   │   ├── finder.lua               # Finder automation
│   │   └── windows.lua              # Window list generator
│   ├── constants.lua                 # Constants and enums
│   └── utils.lua                     # Utility functions
│
├── bin/                              # Executable scripts
│   ├── stream-deck/                  # Stream Deck management
│   │   ├── stream-deck-get.sh       # View button configuration
│   │   └── stream-deck-set.sh       # Add new buttons
│   └── actions/                      # Action wrapper scripts
│       ├── hammerspoon-call.sh       # Generic HTTP caller
│       ├── open-chrome.sh            # Chrome button script
│       ├── open-finder.sh            # Finder button script
│       └── open-windows.sh           # Windows button script
│
├── docs/                             # Documentation
│   └── LOGGING.md                    # Logging guide
│
└── backup/                           # Backup files
    └── init.lua                      # Original init.lua backup
```

## Symlinks (in ~/.hammerspoon/)

```
~/.hammerspoon/
├── init.lua -> /Users/georgefang/code/hammerspoon/init.lua
├── server.lua -> /Users/georgefang/code/hammerspoon/server.lua
└── modules/ -> /Users/georgefang/code/hammerspoon/modules/
```

## Benefits of This Structure

1. **Clear Organization**
   - Modules are grouped by type (actions, utilities, constants)
   - Scripts are separated by purpose (Stream Deck mgmt vs actions)
   - Documentation in dedicated folder

2. **Easy Navigation**
   - Want to add a new action? Look in `modules/actions/`
   - Need to configure Stream Deck? Scripts in `bin/stream-deck/`
   - Looking for docs? Check `docs/` folder

3. **Scalable**
   - Easy to add more modules without cluttering root
   - Can add subdirectories as project grows
   - Clear separation of concerns

4. **Professional**
   - Follows common project structure patterns
   - Makes it easy for others (or future you) to understand
   - Clean root directory

