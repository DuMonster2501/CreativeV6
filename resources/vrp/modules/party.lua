-----------------------------------------------------------------------------------------------------------------------------------------
-- VARIABLES
-----------------------------------------------------------------------------------------------------------------------------------------
local Groups = {}
Groups.Room = {}
Groups.Users = {}
-----------------------------------------------------------------------------------------------------------------------------------------
-- CREATE
-----------------------------------------------------------------------------------------------------------------------------------------
function vRP.Create(source, Passport, args)
  if args[2] and not Groups.Users[Passport] and not Groups.Room[args[2]] then
    Groups.Room[args[2]] = {}
    Groups.Users[Passport] = args[2]
    Groups.Room[args[2]][Passport] = source
    TriggerClientEvent("Notify", source, "verde", "Grupo <b>" .. args[2] .. "</b> criado.", 5000)
  end
end
-----------------------------------------------------------------------------------------------------------------------------------------
-- ADD
-----------------------------------------------------------------------------------------------------------------------------------------
function vRP.Add(source, Passport, args)
  local nsource = vRP.Source(parseInt(args[2]))
  if Groups.Users[Passport] and nsource and not Groups.Users[parseInt(args[2])] then
    Groups.Users[parseInt(args[2])] = Groups.Users[Passport]
    Groups.Room[Groups.Users[Passport]][parseInt(args[2])] = nsource
    TriggerClientEvent("Notify", source, "amarelo", "Passaporte <b>" .. parseInt(args[2]) .. "</b> adicionado.", 5000)
  end
end
-----------------------------------------------------------------------------------------------------------------------------------------
-- REM
-----------------------------------------------------------------------------------------------------------------------------------------
function vRP.Rem(source, Passport, args)
  if Groups.Users[Passport] and Groups.Users[parseInt(args[2])] and Groups.Users[parseInt(args[2])] == Groups.Users[Passport] then
    if Groups.Room[Groups.Users[Passport]] and Groups.Room[Groups.Users[Passport]][parseInt(args[2])] then
      Groups.Room[Groups.Users[Passport]][parseInt(args[2])] = nil
      TriggerClientEvent("Notify", source, "amarelo", "Passaporte <b>" .. parseInt(args[2]) .. "</b> removido.", 5000)
      if #Groups.Room[Groups.Users[Passport]] <= 0 then
        Groups.Room[Groups.Users[Passport]] = nil
      end
    end
    Groups.Users[parseInt(args[2])] = nil
  end
end
-----------------------------------------------------------------------------------------------------------------------------------------
-- LEAVE
-----------------------------------------------------------------------------------------------------------------------------------------
function vRP.Leave(source, Passport)
  if Groups.Users[Passport] then
    if Groups.Room[Groups.Users[Passport]] and Groups.Room[Groups.Users[Passport]][Passport] then
      Groups.Room[Groups.Users[Passport]][Passport] = nil
      TriggerClientEvent("Notify", source, "amarelo", "Passaporte <b>" .. Passport .. "</b> removido.", 5000)
      if #Groups.Room[Groups.Users[Passport]] <= 0 then
        Groups.Room[Groups.Users[Passport]] = nil
      end
    end
    Groups.Users[Passport] = nil
  end
end
-----------------------------------------------------------------------------------------------------------------------------------------
-- PARTY
-----------------------------------------------------------------------------------------------------------------------------------------
RegisterCommand("party", function(source, args)
  local Passport = vRP.Passport(source)
  if Passport then
    if Groups.Users[Passport] and Groups.Room[Groups.Users[Passport]] then
      for k, v in pairs(Groups.Room[Groups.Users[Passport]]) do
        TriggerClientEvent("Notify", source, "verde", "" .. vRP.Identity(k).name .. " " .. vRP.Identity(k).name2 .. "<br>", 5000)
      end
    end
  end
end)
-----------------------------------------------------------------------------------------------------------------------------------------
-- DISCONNECT
-----------------------------------------------------------------------------------------------------------------------------------------
AddEventHandler("Disconnect", function(Passport)
  if Groups.Users[Passport] then
    if Groups.Room[Groups.Users[Passport]] and Groups.Room[Groups.Users[Passport]][Passport] then
      Groups.Room[Groups.Users[Passport]][Passport] = nil
      if #Groups.Room[Groups.Users[Passport]] <= 0 then
        Groups.Room[Groups.Users[Passport]] = nil
      end
    end
    Groups.Users[Passport] = nil
  end
end)
-----------------------------------------------------------------------------------------------------------------------------------------
-- PARTY
-----------------------------------------------------------------------------------------------------------------------------------------
exports("Party", function(Passport, source, distance)
  local Party = {}
  if Groups.Users[Passport] and Groups.Room[Groups.Users[Passport]] then
    for k, v in pairs(Groups.Room[Groups.Users[Passport]]) do
      if distance >= #(GetEntityCoords(GetPlayerPed(source)) - GetEntityCoords(GetPlayerPed(v))) then
        Party.Passport = k
        Party.source = source
      end
    end
  end
  return Party
end)