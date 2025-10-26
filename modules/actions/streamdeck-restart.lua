local M = {}

function M.restart()
  hs.logger.new('streamdeck-restart', 'info'):i('Restarting Stream Deck...')
  
  -- Close Stream Deck gracefully
  local success = os.execute([[
    osascript -e 'tell application "Elgato Stream Deck" to quit' 2>/dev/null
    sleep 2
    pkill -9 "Elgato Stream Deck" 2>/dev/null
    killall -9 "Elgato Stream Deck" 2>/dev/null
    sleep 2
    open -a "Elgato Stream Deck"
  ]])
  
  if success then
    hs.alert.show("Stream Deck Restarting...")
    hs.logger.new('streamdeck-restart', 'info'):i('Stream Deck restart command executed')
  else
    hs.alert.show("Failed to restart Stream Deck")
    hs.logger.new('streamdeck-restart', 'error'):e('Failed to execute restart command')
  end
end

return M

