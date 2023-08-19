-----------------------------------------------------------------------------------------------------------------------------------------
-- VRP
-----------------------------------------------------------------------------------------------------------------------------------------
local Tunnel = module("vrp","lib/Tunnel")
local Proxy = module("vrp","lib/Proxy")
-----------------------------------------------------------------------------------------------------------------------------------------
-- CONNECTION
-----------------------------------------------------------------------------------------------------------------------------------------
tvRP = {}
Proxy.addInterface("vRP",tvRP)
Tunnel.bindInterface("vRP",tvRP)
vRPS = Tunnel.getInterface("vRP")
-----------------------------------------------------------------------------------------------------------------------------------------
-- VARIABLES
-----------------------------------------------------------------------------------------------------------------------------------------
local Blipmin = false
local Information = false
blipsPlayers = {}
-----------------------------------------------------------------------------------------------------------------------------------------
-- BLIPADMIN
-----------------------------------------------------------------------------------------------------------------------------------------
function tvRP.BlipAdmin()
	Blipmin = not Blipmin

	while Blipmin do
		blipsPlayers = vRPS.PlayersId()
		Wait(10000)
	end
end
-----------------------------------------------------------------------------------------------------------------------------------------
-- THREADBLIPS
-----------------------------------------------------------------------------------------------------------------------------------------
CreateThread(function()
	while true do
		local timeDistance = 999
		if Blipmin then
			timeDistance = 1

			local Ped = PlayerPedId()
			local userList = GetPlayers()
			local Coords = GetEntityCoords(Ped)

			for k,v in pairs(userList) do
				local uPlayer = GetPlayerFromServerId(k)
				if uPlayer ~= PlayerId() and NetworkIsPlayerConnected(uPlayer) then
					local uPed = GetPlayerPed(uPlayer)
					local uCoords = GetEntityCoords(uPed)
					local Distance = #(Coords - uCoords)
					if Distance <= 1000 and blipsPlayers[k] ~= nil then
						DrawText3D(uCoords["x"],uCoords["y"],uCoords["z"] + 1.10,"~o~ID:~w~ "..blipsPlayers[k].."     ~g~H:~w~ "..GetEntityHealth(uPed).."     ~y~A:~w~ "..GetPedArmour(uPed),0.275)
					end
				end
			end
		end

		Wait(timeDistance)
	end
end)
-----------------------------------------------------------------------------------------------------------------------------------------
-- CLOSESTPEDS
-----------------------------------------------------------------------------------------------------------------------------------------
function tvRP.ClosestPeds(Radius)
	local Players = {}
	local Ped = PlayerPedId()
	local Coords = GetEntityCoords(Ped)

	for _,source in pairs(GetPlayers()) do
		local Player = GetPlayerFromServerId(source)
		if Player ~= PlayerId() and NetworkIsPlayerConnected(Player) then
			local OtherPed = GetPlayerPed(Player)
			local OtherCoords = GetEntityCoords(OtherPed)
			local Distance = #(Coords - OtherCoords)

			if Distance <= Radius then
				Players[Player] = { Distance,source }
			end
		end
	end

	return Players
end
-----------------------------------------------------------------------------------------------------------------------------------------
-- CLOSESTPED
-----------------------------------------------------------------------------------------------------------------------------------------
function tvRP.ClosestPed(Radius)
	local Selected = false
	local Min = Radius + 0.0001
	local Players = tvRP.ClosestPeds(Radius)

	for _,v in pairs(Players) do
		if v[1] <= Min then
			Selected = v[2]
			Min = v[1]
		end
	end

	return Selected
end
-----------------------------------------------------------------------------------------------------------------------------------------
-- GETPLAYERS
-----------------------------------------------------------------------------------------------------------------------------------------
function GetPlayers()
	local Players = {}

	for _,v in ipairs(GetActivePlayers()) do
		Players[#Players + 1] = GetPlayerServerId(v)
	end

	return Players
end
-----------------------------------------------------------------------------------------------------------------------------------------
-- PLAYERS
-----------------------------------------------------------------------------------------------------------------------------------------
function tvRP.Players()
	return GetPlayers()
end
-----------------------------------------------------------------------------------------------------------------------------------------
-- PLAYSOUND
-----------------------------------------------------------------------------------------------------------------------------------------
function tvRP.PlaySound(Dict,Name)
	PlaySoundFrontend(-1,Dict,Name,false)
end
-----------------------------------------------------------------------------------------------------------------------------------------
-- PASSPORTENALBLE
-----------------------------------------------------------------------------------------------------------------------------------------
function PassportEnable()
	if UsableF7 then
		if Information or not MumbleIsConnected() then return end

		Information = true
		local playerList = vRPS.PlayersId()
		
		while Information do
			local Ped = PlayerPedId()
			local userList = GetPlayers()
			local Coords = GetEntityCoords(Ped)
		
			for k,v in pairs(userList) do
				local uPlayer = GetPlayerFromServerId(k)
				if NetworkIsPlayerConnected(uPlayer) then
					local uPed = GetPlayerPed(uPlayer)
					local uCoords = GetEntityCoords(uPed)
					local Distance = #(Coords - uCoords)
					if Distance <= 5 then
						DrawText3D(uCoords["x"],uCoords["y"],uCoords["z"] + 1.10,playerList[k],0.45)
					end
				end
			end
		
			Wait(0)
		end
	end
end
-----------------------------------------------------------------------------------------------------------------------------------------
-- PASSPORTDISABLE
-----------------------------------------------------------------------------------------------------------------------------------------
function passportDisable()
	Information = false
end
-----------------------------------------------------------------------------------------------------------------------------------------
-- PASSPORTCOMMANDS
-----------------------------------------------------------------------------------------------------------------------------------------
RegisterCommand("+Information",PassportEnable)
RegisterCommand("-Information",passportDisable)
RegisterKeyMapping("+Information","Visualizar passaportes.","keyboard","F7")
-----------------------------------------------------------------------------------------------------------------------------------------
-- DRAWTEXT3D
-----------------------------------------------------------------------------------------------------------------------------------------
function DrawText3D(x,y,z,text,weight)
	local onScreen,_x,_y = GetScreenCoordFromWorldCoord(x,y,z)

	if onScreen then
		BeginTextCommandDisplayText("STRING")
		AddTextComponentSubstringKeyboardDisplay(text)
		SetTextColour(255,255,255,150)
		SetTextScale(0.35,0.35)
		SetTextFont(4)
		SetTextCentre(1)
		EndTextCommandDisplayText(_x,_y)

		local width = (string.len(text) + 4) / 160 * weight
		DrawRect(_x,_y + 0.0125,width,0.03,15,15,15,175)
	end
end
-----------------------------------------------------------------------------------------------------------------------------------------
-- ONCLIENTRESOURCESTART
-----------------------------------------------------------------------------------------------------------------------------------------
RegisterNetEvent("onClientResourceStart")
AddEventHandler("onClientResourceStart",function(Resource)
	if (GetCurrentResourceName() ~= Resource) then
		return
	end

	DoScreenFadeOut(0)
	DisplayRadar(false)
	ShutdownLoadingScreen()
	TriggerEvent("spawn:Opened")
end)