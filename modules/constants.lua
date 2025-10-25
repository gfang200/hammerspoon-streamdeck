-- Constants and "enums" for Hammerspoon configuration
local M = {}

---@enum AppName
M.App = {
  CHROME = "Google Chrome",
  FIREFOX = "Firefox",
  SAFARI = "Safari",
  FINDER = "Finder",
  SLACK = "Slack",
  CURSOR = "Cursor",
  CHATGPT = "ChatGPT",
  TEXT_EDIT = "TextEdit",
  ITERM = "iTerm2",
  ELECTRON = "Electron"
}

---@enum ScreenName
M.Screen = {
  DELL_U3225QE = "DELL U3225QE",
  BUILT_IN_RETINA = "Built-in Retina Display",
  ODYSSEY_G70NC = "Odyssey G70NC"
}

---@enum HttpMethod
M.HttpMethod = {
  GET = "GET",
  POST = "POST",
  PUT = "PUT",
  DELETE = "DELETE"
}

---@enum LogLevel
M.LogLevel = {
  INFO = "info",
  WARNING = "warning",
  ERROR = "error",
  DEBUG = "debug"
}

-- Server configuration
M.Server = {
  PORT = 8080,
  HOST = "localhost",
  BASE_URL = "http://localhost:8080"
}

-- Window positions (for your specific setup)
M.WindowPositions = {
  CURSOR_MAIN = {
    screen = M.Screen.ODYSSEY_G70NC,
    x = 0,
    y = 0,
    w = 2336,
    h = 2135
  },
  CHROME_MAIN = {
    screen = M.Screen.ODYSSEY_G70NC,
    x = 2337,
    y = 0,
    w = 1503,
    h = 1250
  },
  TEXT_EDIT_WINDOWS = {
    screen = M.Screen.DELL_U3225QE,
    x = 1,
    y = 1000,
    w = 2160,
    h = 377
  }
}

-- File paths
M.Paths = {
  WINDOW_LIST = "/tmp/hammerspoon_windows.txt",
  LOG_DIR = os.getenv("HOME") .. "/Library/Logs/Hammerspoon"
}

return M

