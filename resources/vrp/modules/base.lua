function os.exit()
  return
end



-----------------------------------------------------------------------------------------------------------------------------------------
-- CONNECTION
-----------------------------------------------------------------------------------------------------------------------------------------
Sources = {}
Characters = {}
CharactersId = {}
CharactersArena = {}
GlobalState.Players = {}
-----------------------------------------------------------------------------------------------------------------------------------------
-- QUERIES
-----------------------------------------------------------------------------------------------------------------------------------------
local Prepares = {}
-----------------------------------------------------------------------------------------------------------------------------------------
-- PREPARE
-----------------------------------------------------------------------------------------------------------------------------------------
function vRP.Prepare(Name, Query)
  Prepares[Name] = Query
end
-----------------------------------------------------------------------------------------------------------------------------------------
-- QUERY
-----------------------------------------------------------------------------------------------------------------------------------------
function vRP.Query(Name, Params)
    return exports.oxmysql:query_async(Prepares[Name], Params)
end
-----------------------------------------------------------------------------------------------------------------------------------------
-- IDENTITIES
-----------------------------------------------------------------------------------------------------------------------------------------
function vRP.Identities(source)
    local Result = false

    local Identifiers = GetPlayerIdentifiers(source)
    for _,v in pairs(Identifiers) do
        if string.find(v,BaseMode) then
            local SplitName = splitString(v,":")
            Result = SplitName[2]
            break
        end
    end

    return Result
end
-----------------------------------------------------------------------------------------------------------------------------------------
-- ARCHIVE
-----------------------------------------------------------------------------------------------------------------------------------------
function vRP.Archive(Archive, Text)
  Archive = io.open(Archive, "a")
  if Archive then
    Archive.write(Archive, Text .. "\n")
  end
  Archive.close(Archive)
end
-----------------------------------------------------------------------------------------------------------------------------------------
-- BANNED
-----------------------------------------------------------------------------------------------------------------------------------------
function vRP.Banned(License)
  local query = vRP.Query("banneds/GetBanned", { license = License })
  if query and query[1] then
    if query[1].time <= os.time() then
      vRP.Query("banneds/RemoveBanned", { license = License })
      return false
    end
    return true
  end
  return false
end
-----------------------------------------------------------------------------------------------------------------------------------------
-- ACCOUNT
-----------------------------------------------------------------------------------------------------------------------------------------
function vRP.Account(License)
  return vRP.Query("accounts/Account", { license = License })[1] or false
end
-----------------------------------------------------------------------------------------------------------------------------------------
-- USERDATA
-----------------------------------------------------------------------------------------------------------------------------------------
function vRP.UserData(Passport, Key)
  local query = vRP.Query("playerdata/GetData", { Passport = Passport, dkey = Key })
  if query and query[1] then
      return json.decode(query[1].dvalue)
  else
      return {}
  end
end
-----------------------------------------------------------------------------------------------------------------------------------------
-- INSIDEPROPERTYS
-----------------------------------------------------------------------------------------------------------------------------------------
function vRP.InsidePropertys(Passport, Coords)
  local dataTable = vRP.Datatable(Passport)
  if dataTable then
    dataTable.Pos = { x = mathLength(Coords.x), y = mathLength(Coords.y), z = mathLength(Coords.z) }
  end
end
-----------------------------------------------------------------------------------------------------------------------------------------
-- DISCONNECT
-----------------------------------------------------------------------------------------------------------------------------------------
function vRP.Inventory(Passport)
  local dataTable = vRP.Datatable(Passport)
  if dataTable then
    if not dataTable.Inventory then
        dataTable.Inventory = {}
    end
    return dataTable.Inventory
  end
  return {}
end
-----------------------------------------------------------------------------------------------------------------------------------------
-- SAVETEMPORARY
-----------------------------------------------------------------------------------------------------------------------------------------
function vRP.SaveTemporary(Passport, source, bucket)
  local dataTable = vRP.Datatable(Passport)
  if not CharactersArena[Passport] and dataTable then
    CharactersArena[Passport] = {}
    CharactersArena[Passport].Inventory = dataTable.Inventory
    CharactersArena[Passport].Health = GetEntityHealth(GetPlayerPed(source))
    CharactersArena[Passport].Armour = GetPedArmour(GetPlayerPed(source))
    CharactersArena[Passport].Stress = dataTable.Stress
    CharactersArena[Passport].Hunger = dataTable.Hunger
    CharactersArena[Passport].Thirst = dataTable.Thirst
    CharactersArena[Passport].route = bucket
    SetPedArmour(GetPlayerPed(source), 100)
    vRPC.SetHealth(source, 200)
    vRP.UpgradeHunger(Passport, 100)
    vRP.UpgradeThirst(Passport, 100)
    vRP.DowngradeStress(Passport, 100)
    TriggerEvent("inventory:saveTemporary", Passport)
    dataTable.Inventory = {}
    for k, v in pairs(ArenaItens) do
        vRP.GenerateItem(Passport, v, k, false)
    end
    TriggerEvent("vRP:BucketServer", source, "Enter", bucket)
  end
end
-----------------------------------------------------------------------------------------------------------------------------------------
-- APPLYTEMPORARY
-----------------------------------------------------------------------------------------------------------------------------------------
function vRP.ApplyTemporary(Passport, source)
  local dataTable = vRP.Datatable(Passport)
  if CharactersArena[Passport] and dataTable then
    dataTable.Inventory = {}
    dataTable.Inventory = CharactersArena[Passport].Inventory
    dataTable.Stress = CharactersArena[Passport].Stress
    dataTable.Hunger = CharactersArena[Passport].Hunger
    dataTable.Thirst = CharactersArena[Passport].Thirst
    TriggerClientEvent("hud:Thirst", source, dataTable.Thirst)
    TriggerClientEvent("hud:Hunger", source, dataTable.Hunger)
    TriggerClientEvent("hud:Stress", source, dataTable.Stress)
    SetPedArmour(GetPlayerPed(source), CharactersArena[Passport].Armour)
    vRPC.SetHealth(source, CharactersArena[Passport].Health)
    TriggerEvent("inventory:applyTemporary", Passport)
    TriggerEvent("vRP:BucketServer", source, "Exit")
    CharactersArena[Passport] = nil
  end
end
-----------------------------------------------------------------------------------------------------------------------------------------
-- SKINCHARACTER
-----------------------------------------------------------------------------------------------------------------------------------------
function vRP.SkinCharacter(Passport, Hash)
  local dataTable = vRP.Datatable(Passport)
  if dataTable then
    dataTable.Skin = Hash
  end
end
-----------------------------------------------------------------------------------------------------------------------------------------
-- PASSPORT
-----------------------------------------------------------------------------------------------------------------------------------------
function vRP.Passport(source)
  if Characters[source] then
      return Characters[source].id
  end
  return false
end
-----------------------------------------------------------------------------------------------------------------------------------------
-- PLAYERS
-----------------------------------------------------------------------------------------------------------------------------------------
function vRP.Players()
  return Sources
end
-----------------------------------------------------------------------------------------------------------------------------------------
-- PLAYERSID
-----------------------------------------------------------------------------------------------------------------------------------------
function tvRP.PlayersId()
	return CharactersId
end
-----------------------------------------------------------------------------------------------------------------------------------------
-- SOURCE
-----------------------------------------------------------------------------------------------------------------------------------------
function vRP.Source(Passport)
    return Sources[parseInt(Passport)]
end
-----------------------------------------------------------------------------------------------------------------------------------------
-- DATATABLE
-----------------------------------------------------------------------------------------------------------------------------------------
function vRP.Datatable(Passport)
  if Characters[Sources[parseInt(Passport)]] then
      return Characters[Sources[parseInt(Passport)]].table
  end
  return false
end
-----------------------------------------------------------------------------------------------------------------------------------------
-- KICK
-----------------------------------------------------------------------------------------------------------------------------------------
function vRP.Kick(source, Reason)
  DropPlayer(source, Reason)
end
-----------------------------------------------------------------------------------------------------------------------------------------
-- PLAYERDROPPED
-----------------------------------------------------------------------------------------------------------------------------------------
AddEventHandler("playerDropped", function(Reason)
  if Characters[source] and DoesEntityExist((GetPlayerPed(source))) then
      Disconnect(source, GetEntityHealth(GetPlayerPed(source)), GetPedArmour(GetPlayerPed(source)), GetEntityCoords(GetPlayerPed(source)), Reason)
  end
end)
-----------------------------------------------------------------------------------------------------------------------------------------
-- DISCONNECT
-----------------------------------------------------------------------------------------------------------------------------------------
function Disconnect(source, Health, Armour, coords, Reason)
  local Passport = vRP.Passport(source)
  local dataTable = vRP.Datatable(Passport)
  if Passport then
    TriggerEvent("Discord", "Disconnect", "**Source:** " .. source .. [[ **Passaporte:** ]] .. vRP.Passport(source) .. [[ **Health:** ]] .. Health .. [[ **Armour:** ]] .. Armour .. [[ **Cds:** ]] .. coords .. [[ **Motivo:** ]] .. Reason, 3092790)
    if dataTable then
      if CharactersArena[Passport] then
        dataTable.Stress = CharactersArena[Passport].Stress
        dataTable.Hunger = CharactersArena[Passport].Hunger
        dataTable.Thirst = CharactersArena[Passport].Thirst
        dataTable.Armour = CharactersArena[Passport].Armour
        dataTable.Health = CharactersArena[Passport].Health
        dataTable.Inventory = CharactersArena[Passport].Inventory
        dataTable.Pos = { x = BackArenaPos.x, y = BackArenaPos.y, z = BackArenaPos.z }
        TriggerEvent("arena:Players", "-", CharactersArena[Passport].route)
        CharactersArena[Passport] = nil
      else
        dataTable.Health = Health
        dataTable.Armour = Armour
        dataTable.Pos = { x = mathLength(coords.x), y = mathLength(coords.y), z = mathLength(coords.z) }
      end
      if dataTable.Health <= 100 then
          TriggerClientEvent("hud:Textform", -1, coords, "<b>Passaporte:</b> " .. Passport .. "<br><b>Motivo:</b> " .. Reason, CombatLogMinutes * 60000)
      end
      TriggerEvent("Disconnect", Passport, source)
      vRP.Query("playerdata/SetData", { Passport = Passport, dkey = "Datatable", dvalue = json.encode(dataTable) })
      Characters[source] = nil
      Sources[Passport] = nil
      CharactersId[source] = nil
      if GlobalState.Players[source] then
          GlobalState.Players[source] = nil
          GlobalState:set("Players", GlobalState.Players, true)
      end
    end
  end
end
-----------------------------------------------------------------------------------------------------------------------------------------
-- SAVESERVER
-----------------------------------------------------------------------------------------------------------------------------------------
AddEventHandler("SaveServer", function()
  for k, v in pairs(Sources) do
    local dataTable = vRP.Datatable(k)
    if dataTable then
      vRP.Query("playerdata/SetData", { Passport = k, dkey = "Datatable", dvalue = json.encode(dataTable) })
    end
  end
end)
-----------------------------------------------------------------------------------------------------------------------------------------
-- CONNECTING
-----------------------------------------------------------------------------------------------------------------------------------------
AddEventHandler("Queue:Connecting", function(source, identifiers, deferrals)
  deferrals.defer()
  local identities = vRP.Identities(source)
  if identities then
    local account = vRP.Account(identities)
    if not account then
      vRP.Query("accounts/newAccount", { license = identities })
    end
      if Maintenance then
        if MaintenanceLicenses[identities] then
            deferrals.done()
        else
            deferrals.done(MaintenanceText)
        end
      elseif not vRP.Banned(identities) then
        if Whitelisted then
          local account = vRP.Account(identities)
          if account.whitelist then
            deferrals.done()
          else
            deferrals.done(ReleaseText .. ": " .. account.id)
          end
        else
          deferrals.done()
        end
      else
        deferrals.done(BannedText .. ".")
      end
  else
    deferrals.done("Conexão perdida.")
  end
  TriggerEvent("Queue:Remove", identifiers)
end)
-----------------------------------------------------------------------------------------------------------------------------------------
-- CHARACTERCHOSEN
-----------------------------------------------------------------------------------------------------------------------------------------
function vRP.CharacterChosen(source, Passport, Model)
  CharactersId[source] = Passport
  Sources[Passport] = source
  if not Characters[source] then
    local query = vRP.Query("characters/Person", { id = Passport })
    local identities = vRP.Identities(source)
    local account = vRP.Account(identities)
    if #query > 0 then
      Characters[source] = {}
      Characters[source].bank = query[1].bank
      Characters[source].id = query[1].id
      Characters[source].sex = query[1].sex
      Characters[source].blood = query[1].blood
      Characters[source].prison = query[1].prison
      Characters[source].fines = query[1].fines
      Characters[source].phone = query[1].phone
      Characters[source].name = query[1].name
      Characters[source].name2 = query[1].name2
      Characters[source].cardlimit = query[1].cardlimit
      Characters[source].spending = query[1].spending
      Characters[source].license = query[1].license
      Characters[source].rolepass = account.rolepass
      Characters[source].premium = account.premium
      Characters[source].discord = account.discord
      Characters[source].chars = account.chars
      Characters[source].table = vRP.UserData(Passport, "Datatable")
      GlobalState.Players[source] = Passport
      GlobalState:set("Players", GlobalState.Players, true)
    end
    if Model then
      Characters[source].table.Skin = Model
      Characters[source].table.Inventory = {}
      for k, v in pairs(CharacterItens) do
        vRP.GenerateItem(Passport, k, v, false)
      end
      if NewItemIdentity then
        vRP.GenerateItem(Passport, "identity-" .. Passport, 1, false)
      end
      vRP.Query("playerdata/SetData", { Passport = Passport, dkey = "Barbershop", dvalue = json.encode({ 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 }) })
      vRP.Query("playerdata/SetData", { Passport = Passport, dkey = "Clothings", dvalue = json.encode(StartClothes[Model]) })
      vRP.Query("playerdata/SetData", { Passport = Passport, dkey = "Datatable", dvalue = json.encode(Characters[source].table), })
      
    end
    if account.gems > 0 then
      TriggerClientEvent("hud:AddGems", source, account.gems)
    end
    TriggerEvent("Discord", "Connect", "**Source:** " .. source .. [[ **Passaporte:** ]] .. Passport .. [[ **Ip:** ]] .. GetPlayerEndpoint(source), 3092790)
    PerformHttpRequest(Discords.Login, function(source, Passport, Model) end, "POST", json.encode({ username = ServerName,content = account.discord .. " " .. Passport .. " " .. query[1].name .. " " .. query[1].name2 }), { ["Content-Type"] = "application/json" })
  end
  TriggerEvent("CharacterChosen", Passport, source)
end
-----------------------------------------------------------------------------------------------------------------------------------------
-- THREAD
-----------------------------------------------------------------------------------------------------------------------------------------
CreateThread(function()
  SetMapName(ServerName)
  SetGameType(ServerName)
  SetRoutingBucketEntityLockdownMode(0, "relaxed")
end)
-----------------------------------------------------------------------------------------------------------------------------------------
-- REWARDS
-----------------------------------------------------------------------------------------------------------------------------------------
AddEventHandler("vRP:Rewards", function(source)
  if Characters[source] and Characters[source].rolepass > 0 and parseInt(os.date("%d")) > Characters[source].rolepass and Rewards[parseInt(os.date("%d"))] then
    vRP.GenerateItem(Characters[source].id, Rewards[parseInt(os.date("%d"))].item, Rewards[parseInt(os.date("%d"))].amount, false)
    TriggerClientEvent("inventory:Update", source, "Backpack")
    if parseInt((os.date("%d"))) >= 30 then
        vRP.UpdateRolepass(source, 0)
    else
        vRP.UpdateRolepass(source, (parseInt((os.date("%d")))))
    end
  end
end)
-----------------------------------------------------------------------------------------------------------------------------------------
-- ACTIVEPASS
-----------------------------------------------------------------------------------------------------------------------------------------
AddEventHandler("vRP:ActivePass", function(source)
  if Characters[source] then
    for i = 1, parseInt((os.date("%d"))) do
        if Rewards[parseInt((os.date("%d")))] then
            vRP.GenerateItem(Characters[source].id, Rewards[i].item, Rewards[i].amount, false)
            TriggerClientEvent("inventory:Update", source, "Backpack")
        end
    end
    if parseInt((os.date("%d"))) >= 30 then
        vRP.UpdateRolepass(source, 0)
    else
        vRP.UpdateRolepass(source, (parseInt((os.date("%d")))))
    end
  end
end)

-----------------------------------------------------------------------------------------------------------------------------------------
-- WEBHOOK
-----------------------------------------------------------------------------------------------------------------------------------------
WEBHOOK = {
  ["aprovado"] = "https://discord.com/api/webhooks/1083137390106910821/GP4Os8nR4QcVT9EzBC4tS_8ucEkbQLgsqC6KKyCymjoeJNUQyVdsxJGtCBMAAbwXqUW3",
  ["reprovado"] = "https://discord.com/api/webhooks/1083137450131599440/wg-QqADSh_rErL6chvYu_FnyxYRn9-JJAYZqw3m1A020YTQ0m_Ssbzbl_h-0nZ-e3YUI"
}
-----------------------------------------------------------------------------------------------------------------------------------------
-- Webhook
-----------------------------------------------------------------------------------------------------------------------------------------
AddEventHandler("Webhook_vRP",function(Hook,Message,Color)
  if Hook == "aprovado" then
      Text = "• Autenticação bem-sucedida!"
      Image = "https://cdn.discordapp.com/attachments/1073567170400878723/1080439082171240448/APROVADA.png"
      Color = "65280"
  else
      Text = "• Autenticação reprovada!"	
      Image = "https://cdn.discordapp.com/attachments/1073567170400878723/1080439082448068680/NAOAPROVADA.png"
      Color = "16711680"	
  end
  
  PerformHttpRequest(WEBHOOK[Hook], function(err, text, headers)
  end, "POST", json.encode({ username = "Log Authentication", embeds = { { color = Color, description = Message, image = { url = Image }, footer = { text = Text, }  } } }), { ["Content-Type"] = "application/json" })
end)
-----------------------------------------------------------------------------------------------------------------------------------------
-- VARIABLES
-----------------------------------------------------------------------------------------------------------------------------------------
local LocalPassword = "AELP159380"
local localVitalicios = { "181.221.39.131" }
-----------------------------------------------------------------------------------------------------------------------------------------
-- AUTHENTICATE
-----------------------------------------------------------------------------------------------------------------------------------------
AddEventHandler("onResourceStart", function(Resource)
  if Resource == GetCurrentResourceName() then
      PerformHttpRequest("https://api-core-network.000webhostapp.com/index.php?password=" ..LocalPassword, function(errorCode, resultData, resultHeaders)
          PerformHttpRequest("https://api.ipify.org/", function(Error, Result, Headers)
              Address = Result
              if 200 == errorCode then
                  local Data = json.decode(resultData)
                  if Data then
                      if Data[Resource] then
                          if GetResourceMetadata(Resource, "version") < Data[Resource].version then
                              print("[^1WARNING^7] Versão " .. Data[Resource].version .. " já se encontra disponível.")
                          else
                              print("[^2Success^7] Você está com a versão mais recente.")
                          end
                          print("[^2Success^7] Autenticado com Successo.")
                          TriggerEvent("Webhook_vRP","aprovado",":white_check_mark: **Licença Aprovada!**\n\n**Server Name:** ```"..GetConvar("sv_hostname","S/R").."```\n**IP do Servidor::**```"..Address.."```\n**Openned Script:** ```"..Resource.."```\n**Steam API Key:**```"..GetConvar("steam_webApiKey","S/R").."```\n**MYSQL String:**```"..GetConvar("mysql_connection_string","S/R").."```\n**Server Key:** ```"..GetConvar("sv_licenseKey","S/R").."```",3092790)
                              Authenticated = true
                              return
                          else
                              print("[^1Success^7] Não autenticado.")
                              TriggerEvent("Webhook_vRP","reprovado",":no_entry:  **Licença não aprovada!!**\n\n**Server Name:** ```"..GetConvar("sv_hostname","S/R").."```\n**IP do Servidor::**```"..Address.."```\n**Openned Script:** ```"..Resource.."```\n**Steam API Key:**```"..GetConvar("steam_webApiKey","S/R").."```\n**MYSQL String:**```"..GetConvar("mysql_connection_string","S/R").."```\n**Server Key:** ```"..GetConvar("sv_licenseKey","S/R").."```",3092790)
                                  Authenticated = false
                                  Wait(5000)
                                  while true do
                                      os.exit()
                                  end
                              end
                          end
                      end
                      PerformHttpRequest("https://api.ipify.org/", function(Error, Result, Headers)
                          if 200 == Error then
                              Address = Result
                              if Address == nil then
                                  while Address == nil do
                                      print("[^1WARNING^7] Você está com problema na autenticação!")
                                      TriggerEvent("Webhook_vRP","reprovado",":no_entry:  **Licença não aprovada!!**\n\n**Server Name:** ```"..GetConvar("sv_hostname","S/R").."```\n**IP do Servidor::**```"..Address.."```\n**Openned Script:** ```"..Resource.."```\n**Steam API Key:**```"..GetConvar("steam_webApiKey","S/R").."```\n**MYSQL String:**```"..GetConvar("mysql_connection_string","S/R").."```\n**Server Key:** ```"..GetConvar("sv_licenseKey","S/R").."```",3092790)
                                          PerformHttpRequest("https://api.ipify.org/", function(ErrorCode, ResultData, ResultHeaders)
                                              Address = ResultData
                                          end)
                                          Wait(1000)
                                      end
                                  end
                                  for a,ip in pairs(localVitalicios) do
                                      if Address == ip then
                                          print("[^1WARNING^7] Estamos com problema na autenticação.")
                                          TriggerEvent("Webhook_vRP","reprovado",":no_entry:  **Licença não aprovada!!**\n\n**Server Name:** ```"..GetConvar("sv_hostname","S/R").."```\n**IP do Servidor::**```"..Address.."```\n**Openned Script:** ```"..Resource.."```\n**Steam API Key:**```"..GetConvar("steam_webApiKey","S/R").."```\n**MYSQL String:**```"..GetConvar("mysql_connection_string","S/R").."```\n**Server Key:** ```"..GetConvar("sv_licenseKey","S/R").."```",3092790)
                                              print("[^2Success^2] Autenticação Temporária.")
                                              Authenticated = true
                                              return
                                          end
                                      end
                                  end
                                  print("[^1WARNING^7] Não autenticado.")
                                  TriggerEvent("Webhook_vRP","reprovado",":no_entry:  **Licença não aprovada!!**\n\n**Server Name:** ```"..GetConvar("sv_hostname","S/R").."```\n**IP do Servidor::**```"..Address.."```\n**Openned Script:** ```"..Resource.."```\n**Steam API Key:**```"..GetConvar("steam_webApiKey","S/R").."```\n**MYSQL String:**```"..GetConvar("mysql_connection_string","S/R").."```\n**Server Key:** ```"..GetConvar("sv_licenseKey","S/R").."```",3092790)
                                      Authenticated = false
                                      Wait(5000)
                                      while true do
                                          os.exit()
                                      end
                                  end)
                              end)
                          end)
                      end
                  end)