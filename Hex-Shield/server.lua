local active, last, serial = {}, {}, 0
local function clear(id)
 active[id] = nil
 local p = Player(id)
 if p then p.state:set('hexShield', false, true) end
end
RegisterNetEvent('hex-shield:toggle', function(color)
 local id = source
 if type(color) ~= 'number' or (color ~= 0 and not Config.Colors[color]) then return end
 local now = GetGameTimer()
 if last[id] and now-last[id] < 150 then return end -- network spam protection
 last[id] = now
 if color == 0 or (active[id] and active[id].color == color) then clear(id); return end
 serial = serial + 1
 local token = serial
 active[id] = {color=color, token=token}
 Player(id).state:set('hexShield', color, true)
 if Config.Duration > 0 then
  SetTimeout(Config.Duration, function()
   if active[id] and active[id].token == token then clear(id) end
  end)
 end
end)
AddEventHandler('playerDropped', function() active[source]=nil; last[source]=nil end)
AddEventHandler('onResourceStop', function(name)
 if name ~= GetCurrentResourceName() then return end
 for id in pairs(active) do clear(id) end
end)
