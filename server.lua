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

  -- Define routes
  local routes = {
    ["/hello"] = function()
      hs.alert.show("Hello World!")
      return "OK", 200, {}
    end,
    ["/chrome"] = function()
      chrome.open()
      return "OK", 200, {}
    end,
    ["/finder"] = function()
      finder.open()
      return "OK", 200, {}
    end,
    ["/windows"] = function()
      windows.generate()
      return "OK", 200, {}
    end,
    ["/move-window"] = function()
      moveWindow.moveToPosition()
      return "OK", 200, {}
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
