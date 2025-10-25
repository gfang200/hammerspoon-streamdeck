-- Module to open Finder
local M = {}

function M.open()
  hs.logger.new('finder', 'info'):i('Opening Finder...')
  
  -- os.execute returns: success (boolean), exit_type (string), exit_code (number)
  local success, exit_type, exit_code = os.execute("open -a 'Finder'")
  
  if success then
    hs.logger.new('finder', 'info'):i('Finder opened successfully')
  else
    hs.logger.new('finder', 'error'):e(string.format('Failed to open Finder (exit: %s, code: %d)', exit_type or 'unknown', exit_code or -1))
  end
end

return M

