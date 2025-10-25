-- Utility functions for window management
local M = {}

-- Helper function to open URL in browser
function M.openURL(appName, url)
    if appName == "Google Chrome" then
        os.execute(string.format([[osascript -e 'tell application "Google Chrome" to open location "%s"' 2>&1]], url))
    elseif appName == "Safari" then
        os.execute(string.format([[osascript -e 'tell application "Safari" to open location "%s"' 2>&1]], url))
    elseif appName == "Firefox" then
        os.execute(string.format([[open -a Firefox "%s"]], url))
    end
end

-- Wait for app to launch
function M.waitForAppLaunch(appName, callback)
    hs.timer.waitUntil(
        function()
            return hs.application.get(appName) ~= nil
        end,
        callback,
        0.1
    )
end

-- Position window on specific screen
function M.positionWindow(appName, screenName, x, y, w, h)
    local app = hs.application.get(appName)
    if app then
        local window = app:mainWindow()
        if window then
            for _, screen in ipairs(hs.screen.allScreens()) do
                if screen:name() == screenName then
                    local screenFrame = screen:frame()
                    window:setFrame({
                        x = screenFrame.x + x,
                        y = screenFrame.y + y,
                        w = w,
                        h = h
                    })
                    break
                end
            end
        end
    end
end

return M

