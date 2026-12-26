local filterAllowedModels = {}

AddEventHandler('entityCreating', function(entity)
  if (filterIsActive and not filterAllowedModels[tonumber(GetEntityModel(entity))]) then
    CancelEvent()
  end
end)

AddEventHandler('__sneakyac_internel:intalizeServer', function(module)
  if (module == 'entities' or 'all') then
    if (GetConvar('sv_entityLockdown', 'inactive') == 'inactive') then
      log.warn('client side spawning of entities is discouraged; see README.md, Q. What is Entity Lockdown')

      for hash in pairs(filterAllowedModels) do
        filterAllowedModels[hash] = nil
      end

      local filterModels = json.decode(GetConvar('sneakyac:entity:allowedEntities', '[]'))

      if (filterModels ~= nil) then
        for i = 1, #filterModels do
          local hash = tonumber(GetHashKey(filterModels[i]))

          filterAllowedModels[hash] = true
        end
      else
        log.error('unable to parse convar `sneakyac:entity:allowedEntities`, ensure the table is proper formatted')
        return
      end
    end
  end
end)
