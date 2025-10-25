-- Hammerspoon Window List to File
-- Writes all open windows with positions to a temp file and opens in TextEdit

-- Polling utilities
local Wait = {
    appLaunched = function(appName, callback)
        hs.timer.waitUntil(
            function()
                return hs.application.get(appName) ~= nil
            end,
            callback,
            0.1
        )
    end
}

-- Helper function to open URL in browser
-- Parameters:
--   appName: Name of the browser (e.g., "Google Chrome", "Safari", "Firefox")
--   url: URL to open
local function openURL(appName, url)
    if appName == "Google Chrome" then
        os.execute(string.format([[osascript -e 'tell application "Google Chrome" to open location "%s"' 2>&1]], url))
    elseif appName == "Safari" then
        os.execute(string.format([[osascript -e 'tell application "Safari" to open location "%s"' 2>&1]], url))
    elseif appName == "Firefox" then
        os.execute(string.format([[open -a Firefox "%s"]], url))
    end
end

-- Window positioning utility
-- Opens app if needed, unminimizes if minimized, and positions window
-- Parameters:
--   appName: Name of the application (e.g., "Slack")
--   screenName: Name of the target screen (e.g., "Built-in Retina Display")
--   x, y: Position relative to the screen
--   w, h: Width and height of the window
--   callback: Optional function to call after positioning, receives (window, app) as parameters
local function positionWindow(appName, screenName, x, y, w, h, callback)
    local function doPosition()
        local app = hs.application.get(appName)
        if app then
            local window = nil

            -- For apps with multiple windows, find the one closest to target position
            local allWindows = app:allWindows()
            if #allWindows > 1 and (appName == "Google Chrome" or appName == "Chrome") then
                -- Find target screen and position
                local targetScreen = nil
                for _, screen in ipairs(hs.screen.allScreens()) do
                    if screen:name() == screenName then
                        targetScreen = screen
                        break
                    end
                end

                if targetScreen then
                    local targetScreenFrame = targetScreen:frame()
                    local targetX = targetScreenFrame.x + x
                    local targetY = targetScreenFrame.y + y

                    -- Find window closest to target position
                    local closestDistance = math.huge
                    for _, win in ipairs(allWindows) do
                        local frame = win:frame()
                        local distance = math.sqrt((frame.x - targetX)^2 + (frame.y - targetY)^2)
                        if distance < closestDistance then
                            closestDistance = distance
                            window = win
                        end
                    end
                end
            end

            -- Fallback to main window or first window
            if not window then
                window = app:mainWindow()
                if not window and #allWindows > 0 then
                    window = allWindows[1]
                end
            end

            if window then
                -- Always unminimize and focus
                window:unminimize()
                window:focus()

                -- Poll until window is ready (not minimized and focused)
                hs.timer.waitUntil(
                    function()
                        return not window:isMinimized() and window:application():isFrontmost()
                    end,
                    function()
                        for _, screen in ipairs(hs.screen.allScreens()) do
                            if screen:name() == screenName then
                                local screenFrame = screen:frame()
                                window:setFrame({
                                    x = screenFrame.x + x,
                                    y = screenFrame.y + y,
                                    w = w,
                                    h = h
                                })
                                -- Bring window to front after positioning
                                window:focus()
                                break
                            end
                        end
                        if callback then callback(window, app) end
                    end,
                    0.01
                )
            elseif callback then
                callback(nil, app)
            end
        elseif callback then
            callback(nil, nil)
        end
    end

    -- Check if app is running
    if not hs.application.get(appName) then
        -- Open the app and wait for it to launch
        os.execute("open -a " .. appName)
        Wait.appLaunched(appName, doPosition)
    else
        doPosition()
    end
end

-- Function to get iTerm2 running process
function getITermRunningProcess(windowTitle)
    -- Escape quotes properly for AppleScript
    local escapedTitle = windowTitle:gsub('"', '\\"'):gsub('\\', '\\\\')
    local script = string.format([[
        tell application "iTerm"
            repeat with theWindow in windows
                repeat with theTab in tabs of theWindow
                    repeat with theSession in sessions of theTab
                        if name of theSession contains "%s" then
                            try
                                set ttyDevice to (tty of theSession)
                                return ttyDevice
                            on error
                                return ""
                            end try
                        end if
                    end repeat
                end repeat
            end repeat
            return ""
        end tell
    ]], escapedTitle)

    local ok, tty = hs.osascript.applescript(script)
    if ok and tty and tty ~= "" then
        local handle = io.popen(string.format("ps -t %s -o pid,comm | tail -n +2", tty))
        local result = handle:read("*a")
        handle:close()

        if result and result ~= "" then
            local processes = {}
            for line in result:gmatch("[^\r\n]+") do
                local pid, comm = line:match("^%s*(%d+)%s+(.+)$")
                if pid and comm then
                    table.insert(processes, {pid = pid, comm = comm})
                end
            end

            if #processes > 0 then
                local lastProcess = processes[#processes]
                return string.format("%s (PID: %s)", lastProcess.comm, lastProcess.pid)
            end
        end
    end

    return "No active process"
end

-- Function to generate and save window list
function generateWindowList()
    local windows = hs.window.allWindows()
    local message = "Currently Open Windows:\n"
    message = message .. string.rep("=", 80) .. "\n\n"

    if #windows == 0 then
        message = message .. "No windows found\n"
    else
        for i, win in ipairs(windows) do
            local app = win:application()
            local appName = app:name() or "Unknown"
            local winTitle = win:title() or "Untitled"
            local frame = win:frame()
            local screen = win:screen()

            local screenName = screen:name() or "Unknown Monitor"
            local screenFrame = screen:frame()

            local relativeX = frame.x - screenFrame.x
            local relativeY = frame.y - screenFrame.y

            message = message .. string.format("%d. %s - %s\n", i, appName, winTitle)
            message = message .. string.format("   Monitor: %s\n", screenName)
            message = message .. string.format("   Monitor Resolution: %dx%d\n", screenFrame.w, screenFrame.h)
            message = message .. string.format("   Position (relative to monitor): x=%d, y=%d\n", relativeX, relativeY)
            message = message .. string.format("   Window Size: width=%d, height=%d\n", frame.w, frame.h)

            if appName == "iTerm2" or appName == "iTerm" then
                local runningProcess = getITermRunningProcess(winTitle)
                message = message .. string.format("   Running Process: %s\n", runningProcess)
            end

            message = message .. "\n"
        end
    end

    local tmpFile = "/tmp/hammerspoon_windows.txt"
    local file = io.open(tmpFile, "w")
    if file then
        file:write(message)
        file:close()

        os.execute("open -a TextEdit " .. tmpFile)

        -- Poll until TextEdit window is ready
        hs.timer.waitUntil(
            function()
                local textEditApp = hs.application.get("TextEdit")
                return textEditApp and textEditApp:mainWindow() ~= nil
            end,
            function()
                local textEditApp = hs.application.get("TextEdit")
                if textEditApp then
                    local textEditWindow = textEditApp:mainWindow()
                    if textEditWindow then
                        for _, screen in ipairs(hs.screen.allScreens()) do
                            if screen:name() == "DELL U3225QE" then
                                local screenFrame = screen:frame()
                                textEditWindow:setFrame({
                                    x = screenFrame.x + 1,
                                    y = screenFrame.y + 1000,
                                    w = 2160,
                                    h = 377
                                })
                                break
                            end
                        end
                    end
                end
            end,
            0.01
        )
    end
end

-- Bind hotkey: Cmd+Shift+E to write window list to file
hs.hotkey.bind({"cmd", "shift"}, "E", function()
    -- Close any existing hammerspoon_windows.txt windows
    local textEditApp = hs.application.get("TextEdit")
    if textEditApp then
        for _, win in ipairs(textEditApp:allWindows()) do
            if win:title():match("hammerspoon_windows") then
                win:close()
            end
        end
    end

    -- Close Finder windows using AppleScript
    os.execute([[osascript -e 'tell application "Finder" to close every window' 2>&1]])

    -- Position Cursor window first
    positionWindow("Cursor", "Odyssey G70NC", 0, 0, 2336, 2135, function()
        -- Then position Google Chrome window
        positionWindow("Google Chrome", "Odyssey G70NC", 2337, 0, 1503, 1250, function(firstChromeWindow, chromeApp)
            -- Then position ChatGPT window
            positionWindow("ChatGPT", "Odyssey G70NC", 2338, 1251, 1502, 883, function(chatWindow, chatApp)
                -- Position a second Chrome window for full height on Built-in Display
                local chromeApp = hs.application.get("Google Chrome")
                if chromeApp then
                    local allWindows = chromeApp:allWindows()
                    local secondWindow = nil

                    -- Check if we have at least 2 windows
                    if #allWindows >= 2 then
                        -- Find the Built-in Retina Display screen to get target position
                        local targetScreen = nil
                        for _, screen in ipairs(hs.screen.allScreens()) do
                            if screen:name() == "Built-in Retina Display" then
                                targetScreen = screen
                                break
                            end
                        end

                        if targetScreen then
                            local targetScreenFrame = targetScreen:frame()
                            local targetX = targetScreenFrame.x + 1
                            local targetY = targetScreenFrame.y + 0

                            -- Find the window closest to target position (excluding first window)
                            local closestDistance = math.huge
                            for _, win in ipairs(allWindows) do
                                if win:id() ~= firstChromeWindow:id() then
                                    local frame = win:frame()
                                    local distance = math.sqrt((frame.x - targetX)^2 + (frame.y - targetY)^2)
                                    if distance < closestDistance then
                                        closestDistance = distance
                                        secondWindow = win
                                    end
                                end
                            end
                        else
                            -- Fallback: just pick first non-matching window
                            for _, win in ipairs(allWindows) do
                                if win:id() ~= firstChromeWindow:id() then
                                    secondWindow = win
                                    break
                                end
                            end
                        end

                        -- Position it immediately
                        if secondWindow then
                            secondWindow:unminimize()
                            secondWindow:focus()
                        end

                        hs.timer.waitUntil(
                            function()
                                return not secondWindow:isMinimized() and secondWindow:application():isFrontmost()
                            end,
                            function()
                                for _, screen in ipairs(hs.screen.allScreens()) do
                                    if screen:name() == "Built-in Retina Display" then
                                        local screenFrame = screen:frame()
                                        secondWindow:setFrame({
                                            x = screenFrame.x + 1,
                                            y = screenFrame.y + 0,
                                            w = 923,
                                            h = 1079
                                        })
                                        secondWindow:focus()
                                        break
                                    end
                                end

                                -- Then position Slack window
                                positionWindow("Slack", "Built-in Retina Display", 925, 0, 749, 1079, function()
                                    -- Position Electron windows if they exist
                                    local function positionElectronWindows()
                                        local electronApp = hs.application.get("Electron")
                                        if electronApp then
                                            local allElectronWindows = electronApp:allWindows()
                                            print("Found " .. #allElectronWindows .. " Electron windows")

                                            -- Find the DELL U3225QE screen first
                                            local dellScreen = nil
                                            for _, screen in ipairs(hs.screen.allScreens()) do
                                                print("Screen: " .. screen:name())
                                                if screen:name() == "DELL U3225QE" then
                                                    dellScreen = screen
                                                    print("Found DELL U3225QE screen")
                                                    break
                                                end
                                            end

                                            if dellScreen then
                                                local screenFrame = dellScreen:frame()
                                                print("DELL screen frame: x=" .. screenFrame.x .. " y=" .. screenFrame.y)

                                                -- Find and position the Meridian window
                                                for _, win in ipairs(allElectronWindows) do
                                                    local title = win:title()
                                                    print("Electron window title: " .. title)
                                                    if title:match("Meridian") then
                                                        print("Positioning Meridian window")
                                                        local newFrame = {
                                                            x = screenFrame.x + (-6),
                                                            y = screenFrame.y + 2045,
                                                            w = 2161,
                                                            h = 1265
                                                        }
                                                        print("New frame: x=" .. newFrame.x .. " y=" .. newFrame.y)
                                                        win:setFrame(newFrame)
                                                        win:focus()
                                                        break
                                                    end
                                                end

                                                -- Find and position the Developer Tools window
                                                for _, win in ipairs(allElectronWindows) do
                                                    local title = win:title()
                                                    if title:match("Developer Tools") then
                                                        print("Positioning Developer Tools window")
                                                        local newFrame = {
                                                            x = screenFrame.x + 0,
                                                            y = screenFrame.y + 3311,
                                                            w = 2160,
                                                            h = 504
                                                        }
                                                        print("New frame: x=" .. newFrame.x .. " y=" .. newFrame.y)
                                                        win:setFrame(newFrame)
                                                        win:focus()
                                                        break
                                                    end
                                                end
                                            else
                                                print("DELL U3225QE screen not found!")
                                            end
                                        else
                                            print("Electron app not found!")
                                        end

                                        -- Generate window list after all positioning is complete
                                        generateWindowList()
                                    end

                                    -- Wait a bit for Slack to settle, then position Electron windows
                                    hs.timer.doAfter(0.2, positionElectronWindows)
                                end)
                            end,
                            0.01
                        )
                    else
                        -- Only 1 window exists, create a new one
                        local beforeCount = #allWindows

                        -- Open new Chrome window via AppleScript
                        os.execute([[osascript -e 'tell application "Google Chrome" to make new window' 2>&1]])

                        -- Poll until new window appears
                        hs.timer.waitUntil(
                            function()
                                local currentWindows = chromeApp:allWindows()
                                return #currentWindows > beforeCount
                            end,
                            function()
                                -- Get the newest window (last in the list)
                                local updatedWindows = chromeApp:allWindows()
                                secondWindow = updatedWindows[#updatedWindows]

                                if secondWindow then
                                    secondWindow:unminimize()
                                    secondWindow:focus()

                                    hs.timer.waitUntil(
                                        function()
                                            return not secondWindow:isMinimized() and secondWindow:application():isFrontmost()
                                        end,
                                        function()
                                            for _, screen in ipairs(hs.screen.allScreens()) do
                                                if screen:name() == "Built-in Retina Display" then
                                                    local screenFrame = screen:frame()
                                                    secondWindow:setFrame({
                                                        x = screenFrame.x + 1,
                                                        y = screenFrame.y + 0,
                                                        w = 923,
                                                        h = 1079
                                                    })
                                                    secondWindow:focus()
                                                    break
                                                end
                                            end

                                            -- Then position Slack window
                                            positionWindow("Slack", "Built-in Retina Display", 925, 0, 749, 1079, function()
                                                -- Position Electron windows if they exist
                                                local function positionElectronWindows()
                                                    local electronApp = hs.application.get("Electron")
                                                    if electronApp then
                                                        local allElectronWindows = electronApp:allWindows()
                                                        print("Found " .. #allElectronWindows .. " Electron windows")

                                                        -- Find the DELL U3225QE screen first
                                                        local dellScreen = nil
                                                        for _, screen in ipairs(hs.screen.allScreens()) do
                                                            print("Screen: " .. screen:name())
                                                            if screen:name() == "DELL U3225QE" then
                                                                dellScreen = screen
                                                                print("Found DELL U3225QE screen")
                                                                break
                                                            end
                                                        end

                                                        if dellScreen then
                                                            local screenFrame = dellScreen:frame()
                                                            print("DELL screen frame: x=" .. screenFrame.x .. " y=" .. screenFrame.y)

                                                            -- Find and position the Meridian window
                                                            for _, win in ipairs(allElectronWindows) do
                                                                local title = win:title()
                                                                print("Electron window title: " .. title)
                                                                if title:match("Meridian") then
                                                                    print("Positioning Meridian window")
                                                                    local newFrame = {
                                                                        x = screenFrame.x + (-6),
                                                                        y = screenFrame.y + 2045,
                                                                        w = 2161,
                                                                        h = 1265
                                                                    }
                                                                    print("New frame: x=" .. newFrame.x .. " y=" .. newFrame.y)
                                                                    win:setFrame(newFrame)
                                                                    win:focus()
                                                                    break
                                                                end
                                                            end

                                                            -- Find and position the Developer Tools window
                                                            for _, win in ipairs(allElectronWindows) do
                                                                local title = win:title()
                                                                if title:match("Developer Tools") then
                                                                    print("Positioning Developer Tools window")
                                                                    local newFrame = {
                                                                        x = screenFrame.x + 0,
                                                                        y = screenFrame.y + 3311,
                                                                        w = 2160,
                                                                        h = 504
                                                                    }
                                                                    print("New frame: x=" .. newFrame.x .. " y=" .. newFrame.y)
                                                                    win:setFrame(newFrame)
                                                                    win:focus()
                                                                    break
                                                                end
                                                            end
                                                        else
                                                            print("DELL U3225QE screen not found!")
                                                        end
                                                    else
                                                        print("Electron app not found!")
                                                    end

                                                    -- Generate window list after all positioning is complete
                                                    generateWindowList()
                                                end

                                                -- Wait a bit for Slack to settle, then position Electron windows
                                                hs.timer.doAfter(0.2, positionElectronWindows)
                                            end)
                                        end,
                                        0.01
                                    )
                                end
                            end,
                            0.01
                        )
                    end
                end
            end)
        end)
    end)
end)

-- Load and start HTTP server (keep as global to prevent garbage collection)
streamDeckServer = require("server")
streamDeckServer.start()
