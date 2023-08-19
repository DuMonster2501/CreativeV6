
-----------------------------------------------------------------------------------------------------------------------------------------
-- GROUPS
-----------------------------------------------------------------------------------------------------------------------------------------
function vRP.Groups()
  return Groups
end
-----------------------------------------------------------------------------------------------------------------------------------------
-- DATAGROUPS
-----------------------------------------------------------------------------------------------------------------------------------------
function vRP.DataGroups(Permission)
  return vRP.GetSrvData("Permissions:" .. Permission)
end
-----------------------------------------------------------------------------------------------------------------------------------------
-- VARIABLES
-----------------------------------------------------------------------------------------------------------------------------------------
function vRP.GetUserType(Passport, Type)
  for k, v in pairs(Groups) do
    local data = vRP.GetSrvData("Permissions:" .. k)
    if Groups[k].Type and Groups[k].Type == Type and data[tostring(Passport)] then
      return k
    end
  end
  return
end
-----------------------------------------------------------------------------------------------------------------------------------------
-- HIERARCHY
-----------------------------------------------------------------------------------------------------------------------------------------
function vRP.Hierarchy(Permission)
  if Groups[Permission] and Groups[Permission].Hierarchy then
    return Groups[Permission].Hierarchy
  end
  return false
end
-----------------------------------------------------------------------------------------------------------------------------------------
-- NUMPERMISSION
-----------------------------------------------------------------------------------------------------------------------------------------
function vRP.NumPermission(Permission)
  local variavel = {}
  if Groups[Permission] and Groups[Permission].Parent then
    for k, v in pairs(Groups[Permission].Parent) do
      if Groups[k] and Groups[k].Service then
        for i, groups in pairs(Groups[k].Service) do
          if groups and Characters[groups] and not variavel[i] then
            variavel[i] = groups
          end
        end
      end
    end
  end
  return variavel
end
-----------------------------------------------------------------------------------------------------------------------------------------
-- SERVICETOGGLE
-----------------------------------------------------------------------------------------------------------------------------------------
function vRP.ServiceToggle(Source, Passport, Permission, Silenced)
  local Perm = splitString(Permission, "-")
  if Characters[Source] and Groups[Perm[1]] then
    if Groups[Perm[1]].Service[tostring(Passport)] then
      vRP.ServiceLeave(Source, Passport, Perm[1], Silenced)
      return
    elseif vRP.HasPermission(Passport, Perm[1]) then
      vRP.ServiceEnter(Source, Passport, Perm[1], Silenced)
      return
    end
  end
end
-----------------------------------------------------------------------------------------------------------------------------------------
-- SERVICEENTER
-----------------------------------------------------------------------------------------------------------------------------------------
function vRP.ServiceEnter(Source, Passport, Permission, Silenced)

  if Characters[Source] then
    Player(Source).state[Permission] = true
    TriggerClientEvent("service:Label", Source, Permission, "Sair de Serviço")
    if GroupBlips[Permission] then
      TriggerEvent("blipsystem:Enter", Source, Permission, true)
    end
    if Groups[Permission] and Groups[Permission].Salary then
      TriggerEvent("Salary:Add", tostring(Passport), Permission)
    end
    Groups[Permission].Service[tostring(Passport)] = true
    if not Silenced then
      TriggerClientEvent("Notify", Source, "verde", "Entrou em serviço.", 5000)
    end
  end
end
-----------------------------------------------------------------------------------------------------------------------------------------
-- SERVICELEAVE
-----------------------------------------------------------------------------------------------------------------------------------------
function vRP.ServiceLeave(Source, Passport, Permission, Silenced)
  if Characters[Source] then
    Player(Source).state[Permission] = false
    TriggerClientEvent("service:Label", Source, Permission, "Entrar em Serviço")
    if GroupBlips[Permission] then
      TriggerEvent("blipsystem:Exit", Source)
      TriggerClientEvent("radio:RadioClean", Source)
    end
    if Groups[Permission] and Groups[Permission].Salary then
      TriggerEvent("Salary:Remove", tostring(Passport), Permission)
    end
    Groups[Permission].Service[tostring(Passport)] = false
    if not Silenced then
      TriggerClientEvent("Notify", Source, "verde", "Saiu de serviço.", 5000)
    end
  end
end
-----------------------------------------------------------------------------------------------------------------------------------------
-- SETPERMISSION
-----------------------------------------------------------------------------------------------------------------------------------------
function vRP.SetPermission(Passport, Permission, Level, Mode)
  local data = vRP.GetSrvData("Permissions:" .. Permission)
  if Groups[Permission] then
    if Mode then
      if "Demote" == Mode then
              
        data[tostring(Passport)] = data[tostring(Passport)] + 1
        if data[tostring(Passport)] > #Groups[Permission].Hierarchy then
          data[tostring(Passport)] = #Groups[Permission].Hierarchy
        end
      else
        data = data[tostring(Passport)] - 1
        if data[tostring(Passport)] < 1 then
          data[tostring(Passport)] = 1
        end
      end
    else

      if Level then
        Level = parseInt(Level)
        if #Groups[Permission].Hierarchy < Level then
          Level = #Groups[Permission].Hierarchy
        end
        data[tostring(Passport)] = Level
      end

      if not Level then
        data[tostring(Passport)] = 1--  #Groups[Permission].Hierarchy -- seta no cargo mais alto

      end
    end
    vRP.ServiceEnter(vRP.Source(Passport), tostring(Passport), Permission, true)
    vRP.Query("entitydata/SetData", { dkey = "Permissions:" .. Permission, dvalue = json.encode(data) })
  end
end
-----------------------------------------------------------------------------------------------------------------------------------------
-- REMOVEPERMISSION
-----------------------------------------------------------------------------------------------------------------------------------------
function vRP.RemovePermission(Passport, Permission)
  local data = vRP.GetSrvData("Permissions:" .. Permission)
  if Groups[Permission] then
    if Groups[Permission].Service and Groups[Permission].Service[tostring(Passport)] then
      Groups[Permission].Service[tostring(Passport)] = nil
    end
    if data[tostring(Passport)] then
      data[tostring(Passport)] = nil
      vRP.ServiceLeave(vRP.Source(tostring(Passport)), tostring(Passport), Permission, true)
      vRP.Query("entitydata/SetData", { dkey = "Permissions:" .. Permission, dvalue = json.encode(data) })
    end
  end
end
-----------------------------------------------------------------------------------------------------------------------------------------
-- HASPERMISSION
-----------------------------------------------------------------------------------------------------------------------------------------
function vRP.HasPermission(Passport, Permission, Level)
  local data = vRP.GetSrvData("Permissions:" .. Permission)
  if data[tostring(Passport)] then
    if not Level or not (data[tostring(Passport)] > Level) then
      return data[tostring(Passport)]
    end
  end
  return false
end
-----------------------------------------------------------------------------------------------------------------------------------------
-- HASGROUP
-----------------------------------------------------------------------------------------------------------------------------------------
function vRP.HasGroup(Passport, Permission, Level)
  if Groups[Permission] then
    for k, v in pairs(Groups[Permission].Parent) do
      local data = vRP.GetSrvData("Permissions:" .. k)
      if data[tostring(Passport)] then
        if not Level or not (data[tostring(Passport)] > Level) then
          return true
        end
      end
    end
  end
  return false
end
-----------------------------------------------------------------------------------------------------------------------------------------
-- HASSERVICE
-----------------------------------------------------------------------------------------------------------------------------------------
function vRP.HasService(Passport, Permission)
  if Groups[Permission] then
    for k, v in pairs(Groups[Permission].Parent) do
      if Groups[k].Service[tostring(Passport)] then
        return true
      end
    end
  end
  return false
end
-----------------------------------------------------------------------------------------------------------------------------------------
-- VARIABLES
-----------------------------------------------------------------------------------------------------------------------------------------
AddEventHandler("Connect", function(Passport, Source, _ARG_2_)
  for k, v in pairs(Groups) do
    if vRP.HasPermission(tostring(Passport), k) then
      vRP.ServiceEnter(Source, tostring(Passport), k, true)
    end
  end
end)
-----------------------------------------------------------------------------------------------------------------------------------------
-- VARIABLES
-----------------------------------------------------------------------------------------------------------------------------------------
AddEventHandler("Disconnect", function(Passport, Source)
  for k, v in pairs(Groups) do
    if Groups[k].Service[tostring(Passport)] then
        if GroupBlips[k] then
          TriggerEvent("blipsystem:Exit", Source)
        end
        Groups[k].Service[tostring(Passport)] = false
    end
    if Groups[k] and Groups[k].Salary then
      TriggerEvent("Salary:Remove", tostring(Passport), k)
    end
  end
end)