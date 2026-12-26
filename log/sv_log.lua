local RESOURCE_NAME <const> = GetCurrentResourceName()
local RESOURCE_PATH <const> = GetResourcePath(RESOURCE_NAME)

log = {}

log.level = 1
log.webhook = GetConvar('sneakyac:internel:discoWebhook', '')
log.out = RESOURCE_PATH..'/log/log.txt'

log.discord = function(msg)
  PerformHttpRequest(log.webhook, function(code)
    if (code == 200) then
      log.trace('successfully sent message to discord')
    elseif (code == 403) then
      log.error('invalid webhook token provided')
    elseif (code == 429) then
      log.error('failed to send message to discord, too many requests (rate limited)')
    end
  end, 'POST', json.encode({username = name, content = msg}))
end

local levels = {
  'INFO',
  'TRACE',
  'WARN',
  'ERROR'
}

for idx, lvl in pairs(levels) do
  log[lvl:lower()] = function(...)

    if (idx > log.level) then
      return
    end

    local msg = string.format('%s | %s | %s', lvl, os.date('%c'), ...)

    if (log.webhook) then
      log.discord(msg)
    end

    local f = io.open(log.out, 'r+')

    if (f) then
      print(msg)

      f:write(msg..'\n')
      f:close()
    else
      f = io.open(log.out, 'w')

      if (not f) then
        error('Unable to create log file, check that FXServer has the proper permissions set')
        return
      end

      f:write(msg..'\n')
      f:close()
    end
  end
end

AddEventHandler('__sneakyac_internel:initalizeServer', function(module)
  if (module ~= 'log' and module ~= 'all') then
    return
  end

  local new_log_level = GetConvarInt('sneakyac:internal:logLevel', 1)

  if (new_log_level < 1) then
    log.level = new_log_level

    log.info('sneakyac:internal:logLevel is set lower than allowed, defaulting Log Level to one')
    return
  end

  log.level = new_log_level
end)
