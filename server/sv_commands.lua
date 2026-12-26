local RESOURCE_NAME <const> = GetCurrentResourceName()
local modules = {
  ['entities'] = 'entities',
  ['explosion'] = 'explosion',
  ['chat'] = 'chat',
  ['ptfx'] = 'ptfx'
} 

RegisterCommand('reload', function(source, args)
  local module = modules[args[1]] or 'all'
  local conf = string.format('exec @%s/sneakyac.cfg', RESOURCE_NAME)
  local perm = string.format('exec @%s/sneakyac_permissions.cfg', RESOURCE_NAME)

  ExecuteCommand(perm)
  ExecuteCommand(conf)

  TriggerEvent('__sneakyac_internel:intalizeServer', module)

  log.info(string.format('Successfully reloaded module %s and permissions', module))
end, true)

RegisterCommand('unban', function(source, args)
  local data = GetResourceKvpString(string.format('sneakyac_ban_%s', args[1]))
  local reason = 'No reason specified'

  if (data) then

    if (args[2]) then
      table.remove(args, 1)
      reason = table.concat(args, " ")
    end

    DeleteResourceKvp(string.format('sneakyac_ban_%s', args[1]))

    log.info(string.format('Sucsesfully deleted Ban Id: %s with Reason: %s', args[1], reason))
  else
    log.warn(string.format('Unable to find Ban Id: %s are you sure this is a valid ban?', args[1]))
  end

  TriggerEvent('__sneakyac_internal:playerUnbanned')
end, true)
