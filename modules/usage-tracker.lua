local M = {}

-- Usage tracking configuration
local USAGE_LOG_PATH = os.getenv("HOME") .. "/.hammerspoon/usage-stats.json"

-- Load existing stats or create new
local function loadStats()
  local file = io.open(USAGE_LOG_PATH, "r")
  if file then
    local content = file:read("*all")
    file:close()
    local success, stats = pcall(function() return hs.json.decode(content) end)
    if success and stats then
      return stats
    end
  end
  return {
    buttons = {},
    sessions = {}
  }
end

-- Save stats to file
local function saveStats(stats)
  local file = io.open(USAGE_LOG_PATH, "w")
  if file then
    file:write(hs.json.encode(stats))
    file:close()
  end
end

-- Track a button press
function M.track(buttonName, action)
  local stats = loadStats()
  
  -- Initialize button stats if needed
  if not stats.buttons[buttonName] then
    stats.buttons[buttonName] = {
      count = 0,
      first_used = os.time(),
      last_used = os.time(),
      action = action or "unknown"
    }
  end
  
  -- Update stats
  stats.buttons[buttonName].count = stats.buttons[buttonName].count + 1
  stats.buttons[buttonName].last_used = os.time()
  
  -- Save
  saveStats(stats)
  
  hs.logger.new('usage-tracker', 'debug'):d(string.format('Tracked: %s (count: %d)', buttonName, stats.buttons[buttonName].count))
end

-- Get all stats
function M.getStats()
  return loadStats()
end

-- Get top N most used buttons
function M.getTopButtons(n)
  local stats = loadStats()
  local buttons = {}
  
  for name, data in pairs(stats.buttons) do
    table.insert(buttons, {
      name = name,
      count = data.count,
      action = data.action,
      first_used = data.first_used,
      last_used = data.last_used
    })
  end
  
  -- Sort by count (descending)
  table.sort(buttons, function(a, b) return a.count > b.count end)
  
  -- Return top N
  local result = {}
  for i = 1, math.min(n or #buttons, #buttons) do
    table.insert(result, buttons[i])
  end
  
  return result
end

-- Generate a report
function M.generateReport()
  local stats = loadStats()
  local report = "HAMMERSPOON BUTTON USAGE REPORT\n"
  report = report .. "================================\n\n"
  
  local totalPresses = 0
  for _, data in pairs(stats.buttons) do
    totalPresses = totalPresses + data.count
  end
  
  report = report .. string.format("Total button presses: %d\n", totalPresses)
  report = report .. string.format("Unique buttons used: %d\n\n", hs.fnutils.reduce(stats.buttons, function(count) return count + 1 end, 0))
  
  report = report .. "TOP 10 MOST USED BUTTONS:\n"
  report = report .. "------------------------\n"
  
  local topButtons = M.getTopButtons(10)
  for i, btn in ipairs(topButtons) do
    local percentage = (btn.count / totalPresses) * 100
    report = report .. string.format("%2d. %-25s %4d uses (%.1f%%)\n", i, btn.name, btn.count, percentage)
    report = report .. string.format("    Action: %s\n", btn.action)
    report = report .. string.format("    Last used: %s\n\n", os.date("%Y-%m-%d %H:%M:%S", btn.last_used))
  end
  
  return report
end

-- Reset stats (optional)
function M.resetStats()
  saveStats({
    buttons = {},
    sessions = {},
    reset_at = os.time()
  })
  hs.logger.new('usage-tracker', 'info'):i('Usage stats reset')
end

return M

