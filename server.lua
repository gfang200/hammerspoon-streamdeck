-- HTTP Server for Stream Deck Integration
local M = {}

-- Keep server reference to prevent garbage collection
M.server = nil

function M.start()
  -- Stop existing server if running
  if M.server then
    M.server:stop()
  end

  -- Create new server
  M.server = hs.httpserver.new()

-- Load modules
local chrome = require("modules.actions.chrome")
local finder = require("modules.actions.finder")
local windows = require("modules.actions.windows")
local moveWindow = require("modules.actions.move-window")
local gridMove = require("modules.actions.grid-move")
local verticalThirds = require("modules.actions.vertical-thirds")
local screenHalves = require("modules.actions.screen-halves")
local usageTracker = require("modules.usage-tracker")
local streamdeckRestart = require("modules.actions.streamdeck-restart")

  -- Define routes
  local routes = {
    ["/hello"] = function()
      hs.alert.show("Hello World!")
      return "OK", 200, {}
    end,
    ["/chrome"] = function()
      usageTracker.track("Chrome", "open-chrome")
      chrome.open()
      return "OK", 200, {}
    end,
    ["/finder"] = function()
      usageTracker.track("Finder", "open-finder")
      finder.open()
      return "OK", 200, {}
    end,
    ["/windows"] = function()
      usageTracker.track("Windows List", "windows-list")
      windows.generate()
      return "OK", 200, {}
    end,
    ["/move-window"] = function()
      usageTracker.track("Move Window", "move-window")
      moveWindow.moveToPosition()
      return "OK", 200, {}
    end,
    -- Vertical thirds (full width sections)
    ["/vertical/top"] = function()
      usageTracker.track("Vertical Top Third", "vertical-top")
      verticalThirds.top()
      return "OK", 200, {}
    end,
    ["/vertical/middle"] = function()
      usageTracker.track("Vertical Middle Third", "vertical-middle")
      verticalThirds.middle()
      return "OK", 200, {}
    end,
    ["/vertical/bottom"] = function()
      usageTracker.track("Vertical Bottom Third", "vertical-bottom")
      verticalThirds.bottom()
      return "OK", 200, {}
    end,
    -- Screen halves and full
    ["/screen/full"] = function()
      usageTracker.track("Full Screen", "screen-full")
      screenHalves.fullScreen()
      return "OK", 200, {}
    end,
    ["/screen/top-half"] = function()
      usageTracker.track("Top Half", "screen-top-half")
      screenHalves.topHalf()
      return "OK", 200, {}
    end,
    ["/screen/bottom-half"] = function()
      usageTracker.track("Bottom Half", "screen-bottom-half")
      screenHalves.bottomHalf()
      return "OK", 200, {}
    end,
    ["/screen/left-half"] = function()
      usageTracker.track("Left Half", "screen-left-half")
      screenHalves.leftHalf()
      return "OK", 200, {}
    end,
    ["/screen/right-half"] = function()
      usageTracker.track("Right Half", "screen-right-half")
      screenHalves.rightHalf()
      return "OK", 200, {}
    end,
    -- Grid positions (2 columns × 3 rows)
    ["/grid/top-left"] = function()
      usageTracker.track("Grid Top-Left", "grid-top-left")
      gridMove.topLeft()
      return "OK", 200, {}
    end,
    ["/grid/top-right"] = function()
      usageTracker.track("Grid Top-Right", "grid-top-right")
      gridMove.topRight()
      return "OK", 200, {}
    end,
    ["/grid/middle-left"] = function()
      usageTracker.track("Grid Middle-Left", "grid-middle-left")
      gridMove.middleLeft()
      return "OK", 200, {}
    end,
    ["/grid/middle-right"] = function()
      usageTracker.track("Grid Middle-Right", "grid-middle-right")
      gridMove.middleRight()
      return "OK", 200, {}
    end,
    ["/grid/bottom-left"] = function()
      usageTracker.track("Grid Bottom-Left", "grid-bottom-left")
      gridMove.bottomLeft()
      return "OK", 200, {}
    end,
    ["/grid/bottom-right"] = function()
      usageTracker.track("Grid Bottom-Right", "grid-bottom-right")
      gridMove.bottomRight()
      return "OK", 200, {}
    end,
    -- Usage statistics
    ["/usage/stats"] = function()
      local report = usageTracker.generateReport()
      return report, 200, {["Content-Type"] = "text/plain"}
    end,
    ["/usage/top"] = function()
      local topButtons = usageTracker.getTopButtons(5)
      return hs.json.encode(topButtons), 200, {["Content-Type"] = "application/json"}
    end,
    ["/usage/reset"] = function()
      usageTracker.resetStats()
      return "Stats reset", 200, {}
    end,
    -- Stream Deck restart
    ["/streamdeck/restart"] = function()
      usageTracker.track("Stream Deck Restart", "streamdeck-restart")
      streamdeckRestart.restart()
      return "Restarting Stream Deck", 200, {}
    end,
  }

  -- Handle incoming requests
  M.server:setCallback(function(method, path, headers, body)
    print(string.format("[Server] %s %s", method, path))
    if routes[path] then
      local response, status, headers = routes[path]()
      print(string.format("[Server] Response: %s %d", path, status))
      return response, status, headers or {}
    end
    print(string.format("[Server] Not Found: %s", path))
    return "Not Found", 404, {}
  end)

  -- Start server on port 8080
  M.server:setPort(8080)
  M.server:start()

  print("=== Hammerspoon HTTP Server Started ===")
  print("Server running on http://localhost:8080")
  print("Available routes:")
  for path, _ in pairs(routes) do
    print("  - " .. path)
  end
  print("=======================================")
  
  hs.alert.show("Hammerspoon server running on :8080")
end

return M
