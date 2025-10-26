local M = {}

local json = require("hs.json")

-- Paths
local CONFIG_PATH = hs.configdir .. "/streamdeck-config.json"
local PROFILE_BASE = os.getenv("HOME") .. "/Library/Application Support/com.elgato.StreamDeck/ProfilesV2"
local ACTIONS_DIR = hs.configdir .. "/bin/actions"

-- Load the configuration
function M.loadConfig()
  local file = io.open(CONFIG_PATH, "r")
  if not file then
    error("Could not open streamdeck-config.json")
  end
  
  local content = file:read("*all")
  file:close()
  
  local success, config = pcall(json.decode, content)
  if not success then
    error("Invalid JSON in streamdeck-config.json: " .. tostring(config))
  end
  
  return config
end

-- Generate shell scripts for all actions
function M.generateScripts(config)
  local generated = {}
  
  for pageName, page in pairs(config.pages) do
    if page.buttons then
      for _, button in ipairs(page.buttons) do
        if button.type == "action" and button.script and button.endpoint then
          local scriptPath = ACTIONS_DIR .. "/" .. button.script
          local scriptContent = string.format([[#!/bin/bash
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
"$SCRIPT_DIR/hammerspoon-call.sh" %s
]], button.endpoint)
          
          local file = io.open(scriptPath, "w")
          if file then
            file:write(scriptContent)
            file:close()
            os.execute("chmod +x " .. scriptPath)
            table.insert(generated, button.script)
          end
        end
      end
    end
  end
  
  return generated
end

-- Generate HTTP server routes
function M.generateRoutes(config)
  local routes = {}
  
  for pageName, page in pairs(config.pages) do
    if page.buttons then
      for _, button in ipairs(page.buttons) do
        if button.type == "action" and button.endpoint and button.action then
          -- Parse action like "screen.leftHalf" into module and function
          local parts = {}
          for part in string.gmatch(button.action, "[^.]+") do
            table.insert(parts, part)
          end
          
          if #parts == 2 then
            local moduleName = parts[1]
            local functionName = parts[2]
            
            if config.actions[moduleName] then
              routes[button.endpoint] = {
                module = config.actions[moduleName].module,
                submodule = config.actions[moduleName].functions[functionName].submodule,
                func = functionName,
                tracking_name = config.actions[moduleName].functions[functionName].tracking_name
              }
            end
          end
        end
      end
    end
  end
  
  return routes
end

-- Generate Stream Deck button configuration
function M.generateStreamDeckButton(button, config)
  local uuid = require("hs.host").uuid()
  
  if button.type == "back" then
    return {
      ActionID = uuid,
      LinkedTitle = true,
      Name = "Parent Folder",
      Plugin = {
        Name = "Open Parent Folder",
        UUID = "com.elgato.streamdeck.profile.backtoparent",
        Version = "1.0"
      },
      Settings = {},
      State = 0,
      States = {{}},
      UUID = "com.elgato.streamdeck.profile.backtoparent"
    }
  elseif button.type == "folder" then
    -- Find the folder's profile UUID (we need to look it up or generate)
    local folderPage = config.pages[button.folder]
    local folderProfileUUID = folderPage and folderPage.profile_uuid or uuid
    
    return {
      ActionID = uuid,
      LinkedTitle = true,
      Name = "Create Folder",
      Plugin = {
        Name = "Create Folder",
        UUID = "com.elgato.streamdeck.profile.openchild",
        Version = "1.0"
      },
      Settings = {
        ProfileUUID = folderProfileUUID
      },
      State = 0,
      States = {{
        FontFamily = "",
        FontSize = 14,
        FontStyle = "Bold",
        FontUnderline = false,
        Image = "",
        OutlineThickness = 2,
        ShowTitle = true,
        Title = button.title,
        TitleAlignment = "middle",
        TitleColor = "#ffffff"
      }},
      UUID = "com.elgato.streamdeck.profile.openchild"
    }
  elseif button.type == "action" then
    return {
      ActionID = uuid,
      LinkedTitle = true,
      Name = "Open",
      Plugin = {
        Name = "Open",
        UUID = "com.elgato.streamdeck.system.open",
        Version = "1.0"
      },
      Settings = {
        path = ACTIONS_DIR .. "/" .. button.script
      },
      State = 0,
      States = {{
        FontFamily = "",
        FontSize = 11,
        FontStyle = "",
        FontUnderline = false,
        OutlineThickness = 2,
        ShowTitle = true,
        Title = button.title,
        TitleAlignment = "middle",
        TitleColor = "#ffffff"
      }},
      UUID = "com.elgato.streamdeck.system.open"
    }
  end
  
  return nil
end

-- Sync to Stream Deck configuration files
function M.syncToStreamDeck(config)
  local profilePath = PROFILE_BASE .. "/" .. config.profile.uuid .. ".sdProfile"
  
  -- Sync each page
  for pageName, page in pairs(config.pages) do
    local pageManifest = profilePath .. "/Profiles/" .. page.id .. "/manifest.json"
    
    -- Build actions
    local actions = {}
    if page.buttons then
      for _, button in ipairs(page.buttons) do
        local sdButton = M.generateStreamDeckButton(button, config)
        if sdButton then
          actions[button.position] = sdButton
        end
      end
    end
    
    -- Create page manifest
    local pageData = {
      Controllers = {{
        Actions = actions,
        Type = "Keypad"
      }},
      Icon = "",
      Name = page.name or ""
    }
    
    -- Write to file
    local file = io.open(pageManifest, "w")
    if file then
      file:write(json.encode(pageData))
      file:close()
    end
  end
  
  return true
end

-- Full sync: scripts + routes + Stream Deck
function M.sync()
  hs.logger.new('streamdeck-sync', 'info'):i('Starting full sync...')
  
  local config = M.loadConfig()
  
  -- 1. Generate shell scripts
  local scripts = M.generateScripts(config)
  hs.logger.new('streamdeck-sync', 'info'):i(string.format('Generated %d scripts', #scripts))
  
  -- 2. Generate routes (return for server to use)
  local routes = M.generateRoutes(config)
  hs.logger.new('streamdeck-sync', 'info'):i(string.format('Generated %d routes', hs.fnutils.reduce(routes, function(count) return count + 1 end, 0)))
  
  -- 3. Sync to Stream Deck
  local success, err = pcall(function() M.syncToStreamDeck(config) end)
  if success then
    hs.logger.new('streamdeck-sync', 'info'):i('Synced to Stream Deck configuration')
  else
    hs.logger.new('streamdeck-sync', 'error'):e('Failed to sync to Stream Deck: ' .. tostring(err))
  end
  
  hs.logger.new('streamdeck-sync', 'info'):i('Sync complete!')
  
  return {
    config = config,
    routes = routes
  }
end

return M

