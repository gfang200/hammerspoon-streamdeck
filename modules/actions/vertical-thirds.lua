local M = {}

-- DELL U3225QE configuration
local SCREEN_NAME = "DELL U3225QE"
local SCREEN_WIDTH = 2160
local SCREEN_HEIGHT = 3815

-- Divide screen into 3 vertical sections (full width)
local SECTION_HEIGHT = SCREEN_HEIGHT / 3  -- ~1271px per section

local function getTargetScreen()
  for _, screen in ipairs(hs.screen.allScreens()) do
    if screen:name() == SCREEN_NAME then
      return screen
    end
  end
  return nil
end

local function moveToVerticalSection(section_num, section_name)
  local win = hs.window.focusedWindow()
  if not win then
    hs.alert.show("No window focused!")
    hs.logger.new('vertical-thirds', 'warn'):w('No window focused to move')
    return
  end

  local targetScreen = getTargetScreen()
  if not targetScreen then
    hs.alert.show(SCREEN_NAME .. " not found!")
    hs.logger.new('vertical-thirds', 'error'):e(SCREEN_NAME .. ' not found')
    return
  end

  local screenFrame = targetScreen:frame()
  local newFrame = {
    x = screenFrame.x,
    y = screenFrame.y + (SECTION_HEIGHT * section_num),
    w = SCREEN_WIDTH,
    h = SECTION_HEIGHT
  }

  win:setFrame(newFrame)
  win:focus()

  local appName = win:application():name()
  hs.alert.show(string.format("%s → %s", appName, section_name))
  hs.logger.new('vertical-thirds', 'info'):i(string.format('Moved %s to %s (full width)', appName, section_name))
end

-- Public functions for each vertical section
function M.top()
  moveToVerticalSection(0, "Top Third")
end

function M.middle()
  moveToVerticalSection(1, "Middle Third")
end

function M.bottom()
  moveToVerticalSection(2, "Bottom Third")
end

return M

