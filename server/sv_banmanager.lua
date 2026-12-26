local _CACHE = {
  identifiers = {},
  bans = {}
}
local is_cacheUpdated = false

local function fetchBans()
  if (not is_cacheUpdated) then
    local handle = StartFindKvp('sneakyac_ban_')
    local bans = {}
    local key

    repeat
      key = FindKvp(handle)

      if (key) then
        bans[key] = json.decode(GetResourceKvpString(key))
      end
    until not key
    EndFindKvp(handle)

    _CACHE.bans = bans
    is_cacheUpdated = true
  end
  return _CACHE.bans
end

local function uuid()
  local template ='xxxxxxxx-xxxx-4xxx-yxxx-xxxxxxxxxxxx'
  return string.gsub(template, '[xy]', function(c)
    local v = (c == 'x') and math.random(0, 0xf) or math.random(8, 0xb)
    return string.format('%x', v)
  end)
end

local function getIdentifiers(netId, temp)
  local t = {}

  if (tonumber(netId) >= 1 and not _CACHE.identifiers[netId]) then
    for _, v in pairs(GetPlayerIdentifiers(netId)) do
      local idx, value = v:match("^([^:]+):(.+)$")

      if (idx ~= 'ip') then
        t[idx] = value
      end
    end

    for _, v in pairs(GetPlayerTokens(netId)) do
      local idx, value = v:match("^([^:]+):(.+)$")

      if (idx ~= '0' and idx ~= '1') then
        t[idx] = value
      end
    end

    if (not temp) then
      _CACHE.identifiers[netId] = t
    end

    return t
  end

  return (_CACHE.identifiers[netId] and _CACHE.identifiers[netId] or {})
end

function BanPlayer(netId, duration, reason)
  if (GetPlayerEndpoint(netId)) then
    local uuid = uuid()
    local ban = {
      id = uuid,

      duration = (duration and duration + os.time() or 31536000 + os.time()),
      identifiers = getIdentifiers(netId, false),
      reason = reason or 'No reason specified'
    }

    SetResourceKvp(string.format('sneakyac_ban_%s', uuid), json.encode(ban))

    if (not GetResourceKvpString(string.format('sneakyac_ban_%s', uuid))) then
      log.info('Unable to ban ' ..GetPlayerName(netId).. ' this is a fatal error, please report this to the developers.')
      log.info(json.encode(ban))
      log.info('Dropping player with no reason specified')

      DropPlayer(netId, 'No reason specified')
      return
    end

    log.info('Banned ' ..GetPlayerName(netId).. ' for ' ..ban.reason)
    DropPlayer(netId, string.format('You have been banned\nBan Id:%s\nExpires: %s\nReason: %s', uuid, os.date('%c', ban.duration), ban.reason))

    is_cacheUpdated = false
  end
end

local filter_username = false
local filter_text = {}

local function onPlayerConnecting(name, skr, d)
  local source = source

  if (filter_username and #filter_text ~= 0) then
    local name = name:lower()
    local hits = {}

    for i = 1, #filter_text do
      if (name:find(filter_text[i]:lower())) then
        hits[i] = filter_text[i]
      end
    end

    if (#hits ~= 0) then

      skr(('Your username contains blocked text:  \n' ..json.encode(hits).. '\nremove these items then reconnect'))
    end
  end

  d.defer()

  Wait(0)

  d.update('Fetching ban data')

  local banlist = fetchBans()
  local identifiers = getIdentifiers(source, true)

  d.update('Got ban data, checking if you are banned')

  Wait(0)

  for banId, data in pairs(banlist) do

    if (data.duration - os.time() <= 0) then
      DeleteResourceKvp(banId)
      goto continue
    end

    for _, id in pairs(data.identifiers) do
      if (json.encode(identifiers):find(id)) then
        log.info(GetPlayerName(source).. ' attempted to connect but was banned')
        d.done(string.format('You have been banned\nBan Id:%s\nExpires: %s\nReason: %s', data.id, os.date('%c', data.duration), data.reason))
        break
      end
    end

    ::continue::
  end

  d.done()
end
AddEventHandler('playerConnecting', onPlayerConnecting)

AddEventHandler('__sneakyac_internal:playerUnbanned', function()
  is_cacheUpdated = false
end)
