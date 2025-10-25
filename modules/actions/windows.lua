-- Module to generate and open window list
local M = {}

-- Function to get iTerm2 running process
local function getITermRunningProcess(windowTitle)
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
function M.generate()
    hs.logger.new('windows', 'info'):i('Generating window list...')
    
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
        
        hs.logger.new('windows', 'info'):i(string.format('Window list saved to %s', tmpFile))

        -- Close any existing hammerspoon_windows.txt windows in TextEdit
        local textEditApp = hs.application.get("TextEdit")
        if textEditApp then
            for _, win in ipairs(textEditApp:allWindows()) do
                if win:title():match("hammerspoon_windows") then
                    win:close()
                    hs.logger.new('windows', 'info'):i('Closed existing hammerspoon_windows.txt window')
                end
            end
        end

        -- Open in TextEdit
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
                                hs.logger.new('windows', 'info'):i('Positioned TextEdit window on DELL U3225QE')
                                break
                            end
                        end
                    end
                end
                hs.logger.new('windows', 'info'):i('Opened in TextEdit')
            end,
            0.01
        )
    else
        hs.logger.new('windows', 'error'):e('Failed to write window list file')
    end
end

return M

