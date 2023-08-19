local Global = {}

-----------------------------------------------------------------------------------------------------------------------------------------
-- CHARACTERCHOSEN
-----------------------------------------------------------------------------------------------------------------------------------------
AddEventHandler("CharacterChosen", function(Passport, source)
    local dataTable = vRP.Datatable(Passport)
    local identity = vRP.Identity(Passport)
    if dataTable and identity then
        if dataTable.Pos then
            if not (dataTable.Pos.x and dataTable.Pos.y and dataTable.Pos.z) then
                dataTable.Pos = { x = SpawnCoords.x, y = SpawnCoords.y, z = SpawnCoords.z }
            end
        else
            dataTable.Pos = { x = SpawnCoords.x, y = SpawnCoords.y,  z = SpawnCoords.z }
        end
        if not dataTable.Skin then
            dataTable.Skin = "mp_m_freemode_01"
        end
        if not dataTable.Inventory then
            dataTable.Inventory = {}
        end
        if not dataTable.Health then
            dataTable.Health = 200
        end
        if not dataTable.Armour then
            dataTable.Armour = 0
        end
        if not dataTable.Stress then
            dataTable.Stress = 0
        end
        if not dataTable.Hunger then
            dataTable.Hunger = 100
        end
        if not dataTable.Thirst then
            dataTable.Thirst = 100
        end
        if not dataTable.Weight then
            dataTable.Weight = BackpackWeightDefault
        end
        vRPC.Skin(source, dataTable.Skin)
        vRP.SetArmour(source, dataTable.Armour)
        vRPC.SetHealth(source, dataTable.Health)
        vRP.Teleport(source, dataTable.Pos.x, dataTable.Pos.y, dataTable.Pos.z)
        TriggerClientEvent("barbershop:Apply", source, vRP.UserData(Passport, "Barbershop"))
        TriggerClientEvent("skinshop:Apply", source, vRP.UserData(Passport, "Clothings"))
        TriggerClientEvent("tattoos:Apply", source, vRP.UserData(Passport, "Tatuagens"))
        TriggerClientEvent("hud:Thirst", source, dataTable.Thirst)
        TriggerClientEvent("hud:Hunger", source, dataTable.Hunger)
        TriggerClientEvent("hud:Stress", source, dataTable.Stress)
        TriggerClientEvent("vRP:Active", source, Passport, identity.name .. " " .. identity.name2)
        if GetResourceMetadata("vrp", "creator") == "yes" then
            if vRP.UserData(Passport, "Creator") == 1 then
                if Global[Passport] then
                    TriggerClientEvent("spawn:justSpawn", source, false, false)
                else
                    TriggerClientEvent("spawn:justSpawn", source, true, vec3(dataTable.Pos.x, dataTable.Pos.y, dataTable.Pos.z))
                end
            else
                vRP.Query("playerdata/SetData", { Passport = Passport, dkey = "Creator", dvalue = json.encode(1) })
                TriggerClientEvent("spawn:justSpawn", source, false, true)
            end
        elseif Global[Passport] then
            TriggerClientEvent("spawn:justSpawn", source, false, false)
        else
            TriggerClientEvent("spawn:justSpawn", source, true, vec3(dataTable.Pos.x, dataTable.Pos.y, dataTable.Pos.z))
        end
        TriggerEvent("Connect", Passport, source, Global[Passport] == nil)
        Global[Passport] = true
    end
end)
-----------------------------------------------------------------------------------------------------------------------------------------
-- JUSTOBJECTS
-----------------------------------------------------------------------------------------------------------------------------------------
RegisterServerEvent("vRP:justObjects")
AddEventHandler("vRP:justObjects", function()
    local source = source
    local user_id = vRP.Passport(source)
    if user_id then
        for i = 1, 5 do
            if vRP.Inventory(user_id)[tostring(i)] and "Armamento" == itemType(vRP.Inventory(user_id)[tostring(i)].item) then
                TriggerClientEvent("inventory:CreateWeapon", source, vRP.Inventory(user_id)[tostring(i)].item)
            end
        end
    end
end)
-----------------------------------------------------------------------------------------------------------------------------------------
-- BACKPACKWEIGHT
-----------------------------------------------------------------------------------------------------------------------------------------
RegisterServerEvent("vRP:BackpackWeight")
AddEventHandler("vRP:BackpackWeight", function(value)
    local source = source
    local user_id = vRP.Passport(source) 
    if user_id then
        if value then
            if not Global[user_id] then
                vRP.Datatable(user_id).Weight = vRP.Datatable(user_id).Weight + 50
                Global[user_id] = true
            end
        end
    end
end)


Objects = {}
-----------------------------------------------------------------------------------------------------------------------------------------
-- DELETEOBJECT
-----------------------------------------------------------------------------------------------------------------------------------------
RegisterServerEvent("DeleteObject")
AddEventHandler("DeleteObject", function(index, value)
    local source = source
    local user_id = vRP.Passport(source)
    if user_id then
        if value and Objects[user_id] and Objects[user_id][value] then
            index = Objects[user_id][value]
            Objects[user_id][value] = nil
        end
    end
    TriggerEvent("DeleteObjectServer", index)
end)
-----------------------------------------------------------------------------------------------------------------------------------------
-- DELETEOBJECTSERVER
-----------------------------------------------------------------------------------------------------------------------------------------
AddEventHandler("DeleteObjectServer", function(entIndex)
    local idNetwork = NetworkGetEntityFromNetworkId(entIndex)
    if DoesEntityExist(idNetwork) and not IsPedAPlayer(idNetwork) and 3 == GetEntityType(idNetwork) then
        DeleteEntity(idNetwork)
    end
end)
-----------------------------------------------------------------------------------------------------------------------------------------
-- DELETEPED
-----------------------------------------------------------------------------------------------------------------------------------------
RegisterServerEvent("DeletePed")
AddEventHandler("DeletePed", function(entIndex)
    local idNetwork = NetworkGetEntityFromNetworkId(entIndex)
    if DoesEntityExist(idNetwork) and not IsPedAPlayer(idNetwork) and 1 == GetEntityType(idNetwork) then
        DeleteEntity(idNetwork)
    end
end)
-----------------------------------------------------------------------------------------------------------------------------------------
-- DEBUGOBJECTS
-----------------------------------------------------------------------------------------------------------------------------------------
AddEventHandler("DebugObjects", function(value)
    if Objects[value] then
        for k, v in pairs(Objects[value]) do
            Objects[value][k] = nil
            TriggerEvent("DeleteObjectServer", k)
        end
    end
end)
-----------------------------------------------------------------------------------------------------------------------------------------
-- DEBUGWEAPONS
-----------------------------------------------------------------------------------------------------------------------------------------
AddEventHandler("DebugWeapons", function(value)
    if Objects[value] then
        for k, v in pairs(Objects[value]) do
            TriggerEvent("DeleteObjectServer", v)
            Objects[value] = nil
        end
        Objects[value] = nil
    end
end)
-----------------------------------------------------------------------------------------------------------------------------------------
-- GG
-----------------------------------------------------------------------------------------------------------------------------------------
RegisterCommand("gg", function(source)
    local source = source
    local user_id = vRP.Passport(source)
    if GetPlayerRoutingBucket(source) < 900000 and user_id and SURVIVAL.CheckDeath(source) then
        if vRP.UserPremium(user_id) then
            if ClearInventoryPremium then
                vRP.ClearInventory(user_id)
            end
        elseif CleanDeathInventory then
            vRP.ClearInventory(user_id)
        end
        local dataTable = vRP.Datatable(user_id)
        if WipeBackpackDeath and dataTable and dataTable.Weight then
            dataTable.Weight = BackpackWeightDefault
        end
        vRP.UpgradeThirst(user_id, 100)
        vRP.UpgradeHunger(user_id, 100)
        vRP.DowngradeStress(user_id, 100)
        TriggerEvent("Discord", "Airport", "**Source:** " .. source .. [[ **Passaporte:** ]] .. user_id .. [[ **Address:** ]] .. GetPlayerEndpoint(source), 3092790)
        SURVIVAL.Respawn(source)
    end
end)
-----------------------------------------------------------------------------------------------------------------------------------------
-- CLEARINVENTORY
-----------------------------------------------------------------------------------------------------------------------------------------
function vRP.ClearInventory(Passport)
    local source = vRP.Source(Passport)
    local dataTable = vRP.Datatable(Passport)
    if source and dataTable and dataTable.Inventory then
        exports.inventory:CleanWeapons(parseInt(Passport), true)
        TriggerEvent("DebugObjects", parseInt(Passport))
        TriggerEvent("DebugWeapons", parseInt(Passport))
        dataTable.Inventory = {}
    end
end
-----------------------------------------------------------------------------------------------------------------------------------------
-- UPGRADETHIRST
-----------------------------------------------------------------------------------------------------------------------------------------
function vRP.UpgradeThirst(Passport, Amount)
    local source = vRP.Source(Passport)
    local dataTable = vRP.Datatable(Passport)
    if dataTable and source then
        if not dataTable.Thirst then
            dataTable.Thirst = 0
        end
        dataTable.Thirst = dataTable.Thirst + parseInt(Amount)
        if dataTable.Thirst > 100 then
            dataTable.Thirst = 100
        end
        TriggerClientEvent("hud:Thirst", source, dataTable.Thirst)
    end
end
-----------------------------------------------------------------------------------------------------------------------------------------
-- UPGRADEHUNGER
-----------------------------------------------------------------------------------------------------------------------------------------
function vRP.UpgradeHunger(Passport, Amount)
    local source = vRP.Source(Passport)
    local dataTable = vRP.Datatable(Passport)
    if dataTable and source then
        if not dataTable.Hunger then
            dataTable.Hunger = 0
        end
        dataTable.Hunger = dataTable.Hunger + parseInt(Amount)
        if dataTable.Hunger > 100 then
            dataTable.Hunger = 100
        end
        TriggerClientEvent("hud:Hunger", source, dataTable.Hunger)
    end
end
-----------------------------------------------------------------------------------------------------------------------------------------
-- UPGRADESTRESS
-----------------------------------------------------------------------------------------------------------------------------------------
function vRP.UpgradeStress(Passport, Amount)
    local source = vRP.Source(Passport)
    local dataTable = vRP.Datatable(Passport)
    if dataTable and source then
        if not dataTable.Stress then
            dataTable.Stress = 0
        end
        dataTable.Stress = dataTable.Stress + parseInt(Amount)
        if dataTable.Stress > 100 then
            dataTable.Stress = 100
        end
        TriggerClientEvent("hud:Stress", source, dataTable.Stress)
    end
end
-----------------------------------------------------------------------------------------------------------------------------------------
-- DOWNGRADETHIRST
-----------------------------------------------------------------------------------------------------------------------------------------
function vRP.DowngradeThirst(Passport, Amount)
    local source = vRP.Source(Passport)
    local dataTable = vRP.Datatable(Passport)
    if dataTable and source then
        if not dataTable.Thirst then
            dataTable.Thirst = 100
        end
        dataTable.Thirst = dataTable.Thirst - parseInt(Amount)
        if dataTable.Thirst < 0 then
            dataTable.Thirst = 0
        end
        TriggerClientEvent("hud:Thirst", source, dataTable.Thirst)
    end
end
-----------------------------------------------------------------------------------------------------------------------------------------
-- DOWNGRADEHUNGER
-----------------------------------------------------------------------------------------------------------------------------------------
function vRP.DowngradeHunger(Passport, Amount)
    local source = vRP.Source(Passport)
    local dataTable = vRP.Datatable(Passport)
    if dataTable and source then
        if not dataTable.Hunger then
            dataTable.Hunger = 100
        end
        dataTable.Hunger = dataTable.Hunger - parseInt(Amount)
        if dataTable.Hunger < 0 then
            dataTable.Hunger = 0
        end
        TriggerClientEvent("hud:Hunger", source, dataTable.Hunger)
    end
end
-----------------------------------------------------------------------------------------------------------------------------------------
-- DOWNGRADESTRESS
-----------------------------------------------------------------------------------------------------------------------------------------
function vRP.DowngradeStress(Passport, Amount)
    local source = vRP.Source(Passport)
    local dataTable = vRP.Datatable(Passport)
    if dataTable and source then
        if not dataTable.Stress then
            dataTable.Stress = 0
        end
        dataTable.Stress = dataTable.Stress - parseInt(Amount)
        if dataTable.Stress < 0 then
            dataTable.Stress = 0
        end
        TriggerClientEvent("hud:Stress", source, dataTable.Stress)
    end
end
-----------------------------------------------------------------------------------------------------------------------------------------
-- FOODS
-----------------------------------------------------------------------------------------------------------------------------------------
function tvRP.Foods()
    local source = source
    local Passport = vRP.Passport(source)
    local dataTable = vRP.Datatable(Passport)
    if source and dataTable then
        if not dataTable.Thirst then
            dataTable.Thirst = 100
        end
        if not dataTable.Hunger then
            dataTable.Hunger = 100
        end
        dataTable.Hunger = dataTable.Hunger - 1
        dataTable.Thirst = dataTable.Thirst - 1
        if dataTable.Thirst < 0 then
            dataTable.Thirst = 0
        end
        if dataTable.Hunger < 0 then
            dataTable.Hunger = 0
        end
    end
end
-----------------------------------------------------------------------------------------------------------------------------------------
-- GETHEALTH
-----------------------------------------------------------------------------------------------------------------------------------------
function vRP.GetHealth(source)
    return GetEntityHealth((GetPlayerPed(source)))
end
-----------------------------------------------------------------------------------------------------------------------------------------
-- MODELPLAYER
-----------------------------------------------------------------------------------------------------------------------------------------
function vRP.ModelPlayer(source)
    if GetEntityModel((GetPlayerPed(source))) == GetHashKey("mp_f_freemode_01") then
        return "mp_f_freemode_01"
    end
    return "mp_m_freemode_01"
end
-----------------------------------------------------------------------------------------------------------------------------------------
-- GETEXPERIENCE
-----------------------------------------------------------------------------------------------------------------------------------------
function vRP.GetExperience(Passport, Work)
    local dataTable = vRP.Datatable(Passport)
    if dataTable and not dataTable[Work] then
        dataTable[Work] = 0
    end
    return dataTable[Work] or 0
end
-----------------------------------------------------------------------------------------------------------------------------------------
-- PUTEXPERIENCE
-----------------------------------------------------------------------------------------------------------------------------------------
function vRP.PutExperience(Passport, Work, Number)
    local dataTable = vRP.Datatable(Passport)
    if dataTable then
        if not dataTable[Work] then
            dataTable[Work] = 0
        end
        dataTable[Work] = dataTable[Work] + Number
    end
end
-----------------------------------------------------------------------------------------------------------------------------------------
-- SETARMOUR
-----------------------------------------------------------------------------------------------------------------------------------------
function vRP.SetArmour(source, Amount)
    if GetPedArmour((GetPlayerPed(source))) + Amount > 100 then
        Amount = 100 - GetPedArmour((GetPlayerPed(source)))
    end
    SetPedArmour(GetPlayerPed(source), GetPedArmour((GetPlayerPed(source))) + Amount)
end
-----------------------------------------------------------------------------------------------------------------------------------------
-- TELEPORT
-----------------------------------------------------------------------------------------------------------------------------------------
function vRP.Teleport(source, x, y, z)
    SetEntityCoords(GetPlayerPed(source), x + 1.0E-4, y + 1.0E-4, z + 1.0E-4, false, false, false, false)
end
-----------------------------------------------------------------------------------------------------------------------------------------
-- GETENTITYCOORDS
-----------------------------------------------------------------------------------------------------------------------------------------
function vRP.GetEntityCoords(source)
    return GetEntityCoords((GetPlayerPed(source)))
end
-----------------------------------------------------------------------------------------------------------------------------------------
-- INSIDEVEHICLE
-----------------------------------------------------------------------------------------------------------------------------------------
function vRP.InsideVehicle(source)
    if 0 == GetVehiclePedIsIn((GetPlayerPed(source))) or true then
    end
    return false
end
-----------------------------------------------------------------------------------------------------------------------------------------
-- CREATEPED
-----------------------------------------------------------------------------------------------------------------------------------------
function tvRP.CreatePed(Model, x, y, z, heading, typ)
    local spawnPed = 0
    local hash = GetHashKey(Model)
    local ped = CreatePed(typ, hash, x, y, z, heading, true, false)
    while true do
        if not DoesEntityExist(ped) and spawnPed <= 1000 then
            spawnPed = spawnPed + 1
            Wait(1)
        end
    end
    if DoesEntityExist(ped) then
        return true, NetworkGetNetworkIdFromEntity(ped)
    end
    return false
end
-----------------------------------------------------------------------------------------------------------------------------------------
-- CREATEOBJECT
-----------------------------------------------------------------------------------------------------------------------------------------
function tvRP.CreateObject(Model, x, y, z, Weapon)
    local Passport = vRP.Passport(source)
    if Passport then
        local spawnObjects = 0
        local hash = GetHashKey(Model)
        local object = CreateObject(hash, x, y, z, true, true, false)

        while not DoesEntityExist(object) and spawnObjects <= 1000 do
            spawnObjects = spawnObjects + 1
            Wait(1)
        end
        local network = NetworkGetNetworkIdFromEntity(object)
        if DoesEntityExist(object) then
            if Weapon then
                if not Objects[Passport] then
                    Objects[Passport] = {}
                end
                Objects[Passport][Weapon] = network
            else
                if not Objects[Passport] then
                    Objects[Passport] = {}
                end
                Objects[Passport][network] = true
            end
            return true, network
        end
    end
    return false
end
-----------------------------------------------------------------------------------------------------------------------------------------
-- THREAD
-----------------------------------------------------------------------------------------------------------------------------------------
CreateThread(function()
    while true do
        for k, v in pairs(Sources) do
            vRP.DowngradeHunger(k, ConsumeHunger)
            vRP.DowngradeThirst(k, ConsumeThirst)
        end
        Wait(CooldownHungerThrist)
    end
end)
-----------------------------------------------------------------------------------------------------------------------------------------
-- BUCKETCLIENT
-----------------------------------------------------------------------------------------------------------------------------------------
RegisterServerEvent("vRP:BucketClient")
AddEventHandler("vRP:BucketClient", function(value)
    local source = source
    local user_id = vRP.Passport(source)
    if user_id then
        if value == "Enter" then
            Player(source).state.Route = user_id
            SetPlayerRoutingBucket(source, user_id)
        else
            Player(source).state.Route = 0
            SetPlayerRoutingBucket(source, 0)
        end
    end
end)
-----------------------------------------------------------------------------------------------------------------------------------------
-- BUCKETSERVER
-----------------------------------------------------------------------------------------------------------------------------------------
RegisterServerEvent("vRP:BucketServer")
AddEventHandler("vRP:BucketServer", function(source, value, bucket)
    if value == "Enter" then
        Player(source).state.Route = bucket
        SetPlayerRoutingBucket(source, bucket)
        if bucket > 0 then
            SetRoutingBucketEntityLockdownMode(bucket, "relaxed")
            SetRoutingBucketPopulationEnabled(bucket, false)
        end
    else
        Player(source).state.Route = 0
        SetPlayerRoutingBucket(source, 0)
    end
end)
-----------------------------------------------------------------------------------------------------------------------------------------
-- DISCONNECT
-----------------------------------------------------------------------------------------------------------------------------------------
AddEventHandler("Disconnect", function(Passport)
    TriggerEvent("DebugObjects", Passport)
    TriggerEvent("DebugWeapons", Passport)
end)
