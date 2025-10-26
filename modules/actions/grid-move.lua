-- Module to move focused window to grid positions on DELL U3225QE
local M = {}

-- DELL U3225QE configuration
local SCREEN_NAME = "DELL U3225QE"
local SCREEN_WIDTH = 2160
local SCREEN_HEIGHT = 3815

-- Grid configuration: 2 columns × 3 rows
local COLS = 2
local ROWS = 3

-- Calculate section dimensions
local SECTION_WIDTH = SCREEN_WIDTH / COLS  -- 1080
local SECTION_HEIGHT = SCREEN_HEIGHT / ROWS  -- ~1271

-- Move window to specific grid position
-- @param row number Row position (0-2)
-- @param col number Column position (0-1)
function M.moveToGrid(row, col)
  hs.logger.new('grid-move', 'info'):i(string.format('Moving to grid position [%d,%d]', row, col))
  
  -- Get the currently focused window
  local win = hs.window.focusedWindow()
  
  if not win then
    hs.logger.new('grid-move', 'error'):e('No focused window found')
    hs.alert.show("No focused window")
    return
  end
  
  -- Find the DELL U3225QE screen
  local targetScreen = nil
  for _, screen in ipairs(hs.screen.allScreens()) do
    if screen:name() == SCREEN_NAME then
      targetScreen = screen
      break
    end
  end
  
  if not targetScreen then
    hs.logger.new('grid-move', 'error'):e('DELL U3225QE screen not found')
    hs.alert.show("DELL U3225QE not found")
    return
  end
  
  -- Calculate position for this grid cell
  local screenFrame = targetScreen:frame()
  local x = col * SECTION_WIDTH
  local y = row * SECTION_HEIGHT
  
  -- Set window frame (absolute position)
  win:setFrame({
    x = screenFrame.x + x,
    y = screenFrame.y + y,
    w = SECTION_WIDTH,
    h = SECTION_HEIGHT
  })
  
  local appName = win:application():name()
  local position = string.format("Row %d, Col %d", row + 1, col + 1)
  hs.logger.new('grid-move', 'info'):i(string.format('Moved %s to %s', appName, position))
  
  hs.alert.show(string.format("%s → %s", appName, position))
end

-- Convenience functions for each grid position (2 cols × 3 rows)
-- Top row (row 0)
function M.topLeft() M.moveToGrid(0, 0) end
function M.topRight() M.moveToGrid(0, 1) end

-- Middle row (row 1)
function M.middleLeft() M.moveToGrid(1, 0) end
function M.middleRight() M.moveToGrid(1, 1) end

-- Bottom row (row 2)
function M.bottomLeft() M.moveToGrid(2, 0) end
function M.bottomRight() M.moveToGrid(2, 1) end

return M

