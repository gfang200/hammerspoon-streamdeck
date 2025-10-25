-- Module to move focused window to specific position
local M = {}

function M.moveToPosition()
  hs.logger.new('move-window', 'info'):i('Moving focused window...')
  
  -- Get the currently focused window
  local win = hs.window.focusedWindow()
  
  if not win then
    hs.logger.new('move-window', 'error'):e('No focused window found')
    hs.alert.show("No focused window")
    return
  end
  
  -- Find the DELL U3225QE screen
  local targetScreen = nil
  for _, screen in ipairs(hs.screen.allScreens()) do
    if screen:name() == "DELL U3225QE" then
      targetScreen = screen
      break
    end
  end
  
  if not targetScreen then
    hs.logger.new('move-window', 'error'):e('DELL U3225QE screen not found')
    hs.alert.show("DELL U3225QE not found")
    return
  end
  
  local screenFrame = targetScreen:frame()
  
  -- Target position and size
  local targetX = 0
  local targetY = 1378
  local targetWidth = 664
  local targetHeight = 850
  
  -- Set window frame (absolute position)
  win:setFrame({
    x = screenFrame.x + targetX,
    y = screenFrame.y + targetY,
    w = targetWidth,
    h = targetHeight
  })
  
  local appName = win:application():name()
  hs.logger.new('move-window', 'info'):i(string.format('Moved %s to DELL U3225QE at (%d,%d) size %dx%d', 
    appName, targetX, targetY, targetWidth, targetHeight))
  
  hs.alert.show(string.format("Moved %s", appName))
end

return M

