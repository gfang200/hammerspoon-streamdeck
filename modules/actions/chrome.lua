-- Module to open Google Chrome
local M = {}

function M.open()
  hs.logger.new('chrome', 'info'):i('Opening Chrome...')
  
  -- os.execute returns: success (boolean), exit_type (string), exit_code (number)
  local success, exit_type, exit_code = os.execute("open -a 'Google Chrome'")
  
  if success then
    hs.logger.new('chrome', 'info'):i('Chrome opened successfully')
  else
    hs.logger.new('chrome', 'error'):e(string.format('Failed to open Chrome (exit: %s, code: %d)', exit_type or 'unknown', exit_code or -1))
  end
end

return M

