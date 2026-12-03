RegisterCommand('shield', function(_, args)
 local arg = args[1] and args[1]:lower()
 local color = arg == 'off' and 0 or (not arg and Config.DefaultColor or tonumber(arg))
 if color == nil or (color ~= 0 and not Config.Colors[color]) then
  TriggerEvent('chat:addMessage', {args={'Shield', 'Usage: /shield [1-9|off]'}})
  return
 end
 TriggerServerEvent('hex-shield:toggle', color)
end, false)
local nearby = {}
CreateThread(function()
 while true do
  local origin = GetEntityCoords(PlayerPedId())
  local found = {}
  for _, player in ipairs(GetActivePlayers()) do
   local color = Player(GetPlayerServerId(player)).state.hexShield
   local ped = GetPlayerPed(player)
   if Config.Colors[color] and DoesEntityExist(ped) and not IsEntityDead(ped) and #(GetEntityCoords(ped)-origin) <= Config.DrawDistance then
    found[#found+1] = {player=player, color=color}
   end
  end
  nearby = found
  Wait(200)
 end
end)
CreateThread(function()
 while true do
  if #nearby == 0 then Wait(200) else
   for _, entry in ipairs(nearby) do
    local ped = GetPlayerPed(entry.player)
    if NetworkIsPlayerActive(entry.player) and DoesEntityExist(ped) and not IsEntityDead(ped) then
     local color = Player(GetPlayerServerId(entry.player)).state.hexShield
     local rgb = Config.Colors[color]
     if rgb then
      local pos = GetEntityCoords(ped)
      DrawMarker(28, pos.x,pos.y,pos.z+Config.Height, 0.0,0.0,0.0, 0.0,0.0,0.0, Config.Size,Config.Size,Config.Size, rgb[1],rgb[2],rgb[3],Config.Alpha, false,false,2,false,nil,nil,false)
     end
    end
   end
   Wait(0)
  end
 end
end)
