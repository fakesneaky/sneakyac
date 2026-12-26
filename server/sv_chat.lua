local filterIsActive = true
local filterShouldCancel = false
local filterText = {}

local throttleIsOpen = false
local throttleReset = 30

local throttleBody = {}

exports.chat:registerMessageHook(function(source, out, hook)
  local source = source

  if (filterIsActive) then
    local old = out.args[2]:lower()
    local new = out.args[2]

    if (#filterText == 0) then
      log.error('The chat filter is enabled but no entries could be loaded, check sneakyac:chat:filterText for proper formatting.')
      return
    end

    for _, v in pairs(filterText) do
      local b, e = old:find(v:lower())
      local s = b ~= nil and old:sub(b, e)

      if (s and filterShouldCancel) then
        hook.cancel()
        break
      end

      if (s) then
        new = new:sub(1, b - 1) ..('#'):rep(s:len()) .. new:sub(e + 1)
      end
    end

    if (old ~= new:lower()) then
      hook.updateMessage({args = {out.args[1], new}})
    end
  end

  if (throttleIsOpen) then
    if (throttleBody[source]) then
      local wasSent = true
      local content = out.args[2]

      for _, v in pairs(throttleBody[source].msgs) do
        if (v.content == content and v.time > os.time()) then
          wasSent = false
          hook.cancel()
          break
        end
      end

      table.insert(throttleBody[source].msgs, 1, {content = content, time = os.time() + throttleReset})

      if wasSent == false then
        TriggerClientEvent('chat:addMessage', source, {args = {'Server', 'You\'ve sent the same message too many times, please wait sometime before sending it again.'}})
      end

      if (#throttleBody[source].msgs > 10) then
        table.remove(throttleBody[source].msgs)
      end
    end
  end
end)

AddEventHandler('__sneakyac_internel:intalizeServer', function(module)
  if (module ~= 'chat' and module ~= 'all') then
    return
  end

  filterIsActive = GetConvar('sneakyac:chat:filterMessages', 'false') == 'true' and true or false

  if (filterIsActive) then
    local text = json.decode(GetConvar('sneakyac:chat:filterText', '[]'))

    table.wipe(filterText)

    if (text ~= '[]' and text ~= nil) then
      for _, v in pairs(text) do
        table.insert(filterText, v)
      end
    end
  end

  throttleIsOpen = GetConvar('sneakyac:chat:rlChat', 'false') == 'true' and true or false

  if (throttleIsOpen) then
    throttleReset = GetConvarInt('sneakyac:chat:rlReset', 30)

    table.wipe(throttleBody)

    local players = GetPlayers()

    if (players ~= '{}') then
      for _, v in pairs(players) do
        throttleBody[tonumber(v)] = {msgs = {}}
      end
    end
  end
end)

AddEventHandler('playerJoining', function()
  throttleBody[source] = {msgs = {}}
end)

AddEventHandler('playerDropped', function()
  throttleBody[source] = nil
end)
