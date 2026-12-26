local allowedFx = {}

AddEventHandler('ptFxEvent', function(sender, data)
  if (not allowedFx[data.effectHash]) then
    CancelEvent()
  end
end)

AddEventHandler('__sneakyac_internel:intalizeServer', function(module)
  if (module == 'ptfx' or 'all') then
    allowedFx = json.decode(GetConvar('set sneakyac::ptfx:allowedFx', '[]'))
  end
end)
