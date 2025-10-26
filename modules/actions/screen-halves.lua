local M = {}

-- DELL U3225QE configuration
local SCREEN_NAME = "DELL U3225QE"
local SCREEN_WIDTH = 2160
local SCREEN_HEIGHT = 3815

local function getTargetScreen()
  for _, screen in ipairs(hs.screen.allScreens()) do
    if screen:name() == SCREEN_NAME then
      return screen
    end
  end
  return nil
end

local function moveToSection(y_ratio, h_ratio, section_name)
  local win = hs.window.focusedWindow()
  if not win then
    hs.alert.show("No window focused!")
    hs.logger.new('screen-halves', 'warn'):w('No window focused to move')
    return
  end

  local targetScreen = getTargetScreen()
  if not targetScreen then
    hs.alert.show(SCREEN_NAME .. " not found!")
    hs.logger.new('screen-halves', 'error'):e(SCREEN_NAME .. ' not found')
    return
  end

  local screenFrame = targetScreen:frame()
  local newFrame = {
    x = screenFrame.x,
    y = screenFrame.y + (SCREEN_HEIGHT * y_ratio),
    w = SCREEN_WIDTH,
    h = SCREEN_HEIGHT * h_ratio
  }

  win:setFrame(newFrame)
  win:focus()

  local appName = win:application():name()
  hs.alert.show(string.format("%s → %s", appName, section_name))
  hs.logger.new('screen-halves', 'info'):i(string.format('Moved %s to %s', appName, section_name))
end

-- Full screen (entire monitor)
function M.fullScreen()
  moveToSection(0, 1.0, "Full Screen")
end

-- Top half (50%)
function M.topHalf()
  moveToSection(0, 0.5, "Top Half")
end

-- Bottom half (50%)
function M.bottomHalf()
  moveToSection(0.5, 0.5, "Bottom Half")
end

-- Left half (50% width, full height)
function M.leftHalf()
  local win = hs.window.focusedWindow()
  if not win then
    hs.alert.show("No window focused!")
    hs.logger.new('screen-halves', 'warn'):w('No window focused to move')
    return
  end

  local targetScreen = getTargetScreen()
  if not targetScreen then
    hs.alert.show(SCREEN_NAME .. " not found!")
    hs.logger.new('screen-halves', 'error'):e(SCREEN_NAME .. ' not found')
    return
  end

  local screenFrame = targetScreen:frame()
  local newFrame = {
    x = screenFrame.x,
    y = screenFrame.y,
    w = SCREEN_WIDTH * 0.5,
    h = SCREEN_HEIGHT
  }

  win:setFrame(newFrame)
  win:focus()

  local appName = win:application():name()
  hs.alert.show(string.format("%s → Left Half", appName))
  hs.logger.new('screen-halves', 'info'):i(string.format('Moved %s to Left Half', appName))
end

-- Right half (50% width, full height)
function M.rightHalf()
  local win = hs.window.focusedWindow()
  if not win then
    hs.alert.show("No window focused!")
    hs.logger.new('screen-halves', 'warn'):w('No window focused to move')
    return
  end

  local targetScreen = getTargetScreen()
  if not targetScreen then
    hs.alert.show(SCREEN_NAME .. " not found!")
    hs.logger.new('screen-halves', 'error'):e(SCREEN_NAME .. ' not found')
    return
  end

  local screenFrame = targetScreen:frame()
  local newFrame = {
    x = screenFrame.x + (SCREEN_WIDTH * 0.5),
    y = screenFrame.y,
    w = SCREEN_WIDTH * 0.5,
    h = SCREEN_HEIGHT
  }

  win:setFrame(newFrame)
  win:focus()

  local appName = win:application():name()
  hs.alert.show(string.format("%s → Right Half", appName))
  hs.logger.new('screen-halves', 'info'):i(string.format('Moved %s to Right Half', appName))
end

return M

