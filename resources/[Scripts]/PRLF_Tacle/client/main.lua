--===================================================
-- By Retrace
-- BETTER TACKLE SCRIPT
--===================================================


local Keys             = {
	["ESC"] = 322,
	["F1"] = 288,
	["F2"] = 289,
	["F3"] = 170,
	["F5"] = 166,
	["F6"] = 167,
	["F7"] = 168,
	["F8"] = 169,
	["F9"] = 56,
	["F10"] = 57,
	["~"] = 243,
	["1"] = 157,
	["2"] = 158,
	["3"] = 160,
	["4"] = 164,
	["5"] = 165,
	["6"] = 159,
	["7"] = 161,
	["8"] = 162,
	["9"] = 163,
	["-"] = 84,
	["="] = 83,
	["BACKSPACE"] = 177,
	["TAB"] = 37,
	["Q"] = 44,
	["W"] = 32,
	["E"] = 38,
	["R"] = 45,
	["T"] = 245,
	["Y"] = 246,
	["U"] = 303,
	["P"] = 199,
	["["] = 39,
	["]"] = 40,
	["ENTER"] = 18,
	["CAPS"] = 137,
	["A"] = 34,
	["S"] = 8,
	["D"] = 9,
	["F"] = 23,
	["G"] = 47,
	["H"] = 74,
	["K"] = 311,
	["L"] = 182,
	["LEFTSHIFT"] = 21,
	["Z"] = 20,
	["X"] = 73,
	["C"] = 26,
	["V"] = 0,
	["B"] = 29,
	["N"] = 249,
	["M"] = 244,
	[","] = 82,
	["."] = 81,
	["LEFTCTRL"] = 36,
	["LEFTALT"] = 19,
	["SPACE"] = 22,
	["RIGHTCTRL"] = 70,
	["HOME"] = 213,
	["PAGEUP"] = 10,
	["PAGEDOWN"] = 11,
	["DELETE"] = 178,
	["LEFT"] = 174,
	["RIGHT"] = 175,
	["TOP"] = 27,
	["DOWN"] = 173,
	["NENTER"] = 201,
	["N4"] = 108,
	["N5"] = 60,
	["N6"] = 107,
	["N+"] = 96,
	["N-"] = 97,
	["N7"] = 117,
	["N8"] = 61,
	["N9"] = 118
}

local isTackling       = false
local isGettingTackled = false

local tackleLib        = 'missmic2ig_11'
local tackleAnim       = 'mic_2_ig_11_intro_goon'
local tackleVictimAnim = 'mic_2_ig_11_intro_p_one'

local lastTackleTime   = 0
local isRagdoll        = false

HoldedPlayers          = {}
CurrentHolding         = false

Citizen.CreateThread(function()
	while true do
		Citizen.Wait(0)

		if isRagdoll then
			SetPedToRagdoll(GetPlayerPed(-1), 1000, 1000, 0, 0, 0, 0)
		end
	end
end)

RegisterNetEvent('esx_kekke_tackle:getTackled')
AddEventHandler('esx_kekke_tackle:getTackled', function(target)
	isGettingTackled = true

	local playerPed = GetPlayerPed(-1)
	local targetPed = GetPlayerPed(GetPlayerFromServerId(target))

	RequestAnimDict(tackleLib)

	while not HasAnimDictLoaded(tackleLib) do
		Citizen.Wait(10)
	end

	AttachEntityToEntity(GetPlayerPed(-1), targetPed, 11816, 0.25, 0.5, 0.0, 0.5, 0.5, 180.0, false, false, false, false,
		2, false)
	TaskPlayAnim(playerPed, tackleLib, tackleVictimAnim, 8.0, -8.0, 3000, 0, 0, false, false, false)

	Citizen.Wait(3000)
	DetachEntity(GetPlayerPed(-1), true, false)

	isRagdoll = true
	Citizen.Wait(3000)
	isRagdoll = false

	isGettingTackled = false
end)

RegisterNetEvent('esx_kekke_tackle:playTackle')
AddEventHandler('esx_kekke_tackle:playTackle', function()
	local playerPed = GetPlayerPed(-1)

	RequestAnimDict(tackleLib)

	while not HasAnimDictLoaded(tackleLib) do
		Citizen.Wait(10)
	end

	TaskPlayAnim(playerPed, tackleLib, tackleAnim, 8.0, -8.0, 3000, 0, 0, false, false, false)

	Citizen.Wait(3000)

	isTackling = false
end)
function GetClosestPlayer()
	local players = GetActivePlayers()
	local closestDistance = -1
	local closestPlayer = -1
	local ply = GetPlayerPed(-1)
	local plyCoords = GetEntityCoords(ply, 0)

	for index, value in ipairs(players) do
		local target = GetPlayerPed(value)
		if (target ~= ply) then
			local targetCoords = GetEntityCoords(GetPlayerPed(value), 0)
			local distance = GetDistanceBetweenCoords(targetCoords['x'], targetCoords['y'], targetCoords['z'],
				plyCoords['x'], plyCoords['y'], plyCoords['z'], true)
			if (closestDistance == -1 or closestDistance > distance) then
				closestPlayer = value
				closestDistance = distance
			end
		end
	end

	return closestPlayer, closestDistance
end

local canTackle = false

local function RefreshTackleState()
	if ESX and ESX.PlayerData and ESX.PlayerData.job then
		local name = ESX.PlayerData.job.name
		canTackle = (name == 'police' or name == 'gn' or name == 'municipale')
	end
end

RegisterNetEvent('esx:playerLoaded', function(xPlayer)
	ESX.PlayerData = xPlayer
	RefreshTackleState()
end)

RegisterNetEvent('esx:setJob', function(job)
	ESX.PlayerData.job = job
	RefreshTackleState()
end)

-- Main thread
Citizen.CreateThread(function()
	while not ESX or not ESX.PlayerData.job do Citizen.Wait(100) end
	RefreshTackleState()

	while true do
		local sleep = 1000
		if canTackle then
			sleep = 0
			if not isTackling and not isGettingTackled and IsControlPressed(0, Keys['LEFTSHIFT']) and IsControlPressed(0, Keys['E']) then
				local ped = PlayerPedId()
				if not IsPedInAnyVehicle(ped, false) then
					local closestPlayer, distance = GetClosestPlayer()

					if distance ~= -1 and distance <= Config.TackleDistance then
						local targetPed = GetPlayerPed(closestPlayer)
						if not IsPedInAnyVehicle(targetPed, false) then
							isTackling = true
							lastTackleTime = GetGameTimer()
							TriggerServerEvent('esx_kekke_tackle:tryTackle', closestPlayer,
								GetPlayerServerId(closestPlayer))
							Citizen.Wait(1500)
						end
					end
				end
			end
		end
		Citizen.Wait(sleep)
	end
end)

RegisterNetEvent('Tackle:Client:StartTackleLoop', function(pedId)
	local targetPed = GetPlayerPed(pedId)
	CreateThread(function()
		local serverID = GetPlayerServerId(pedId)
		while not IsPedRagdoll(targetPed) do
			Wait(0)
		end
		while IsPedRagdoll(targetPed) and not HoldedPlayers[serverID] do
			Wait(0)

			local targetCoords = GetEntityCoords(targetPed)
			local pedCoords = GetEntityCoords(PlayerPedId())
			local dist = #(pedCoords - targetCoords)
			if dist <= 3 then
				DrawScriptText(targetCoords, '~b~E~w~ - Restrain player')

				if IsControlJustPressed(0, 38) then
					TriggerServerEvent('js-tackle:server:syncHoldTackle', targetPed, serverID)
					CurrentHolding = serverID
					ExecuteCommand('me starts applying pressure to their midback area with their knee.')
				end
			end
		end
	end)
end)

RegisterNetEvent('js-tackle:client:setCopAnimation', function(targetID)
	CreateThread(function()
		RequestAnimationDict("amb@world_human_bum_wash@male@low@idle_a")
		while HoldedPlayers[targetID] do
			Wait(100)
			TaskPlayAnim(PlayerPedId(), "amb@world_human_bum_wash@male@low@idle_a", "idle_a", 3.0, 3.0, -1, 9, 0, false,
				false, false)
		end

		ClearPedTasksImmediately(PlayerPedId())
	end)
end)

RegisterCommand('helpup', function()
	if not CurrentHolding then return end

	TriggerServerEvent('js-tackle:server:helpupPlayer', CurrentHolding)
end)

RegisterNetEvent('js-tackle:client:syncHoldTackle', function(serverID)
	HoldedPlayers[serverID] = true
end)

RegisterNetEvent('js-tackle:client:setUnlimitedRagdoll', function(targetID)
	CreateThread(function()
		while HoldedPlayers[targetID] do
			Wait(100)
			SetPedToRagdoll(PlayerPedId(), 1000, 1000, 2, true, true, false)
		end
	end)

	Citizen.SetTimeout(5000, function()
		local success = lib.skillCheck({ 'easy', 'easy', { areaSize = 60, speedMultiplier = 2 }, 'easy' }, { "e" })
		if success then
			-- no ragdoll anymore
			TriggerServerEvent("js-tackle:server:undoTackle", targetID)
			ExecuteCommand('me pushes the individual off and starts to get up off the ground.')
		end
	end)
end)

RegisterNetEvent('js-tackle:client:undoTackle', function(targetID)
	HoldedPlayers[targetID] = false
end)


RegisterNetEvent('js-tackle:server:helpupPlayer', function()
	RequestAnimationDict("missheist_agency3amcs_4a")
	TaskPlayAnim(PlayerPedId(), "missheist_agency3amcs_4a", "help_standup_player1", 3.0, 3.0, 4500, 36, 0, false, false,
		false)
end)

RegisterNetEvent('js-tackle:server:getUpByPlayer', function()
	RequestAnimationDict("missheist_agency3amcs_4a")
	TaskPlayAnim(PlayerPedId(), "missheist_agency3amcs_4a", "help_standup_crew2", 3.0, 3.0, 4500, 36, 0, false, false,
		false)
end)

function DrawScriptText(coords, text)
	local onScreen, _x, _y = World3dToScreen2d(coords["x"], coords["y"], coords["z"])

	SetTextScale(0.35, 0.35)
	SetTextFont(6)
	SetTextProportional(1)
	SetTextColour(255, 255, 255, 215)
	SetTextEntry("STRING")
	SetTextCentre(true)
	AddTextComponentString(text)
	DrawText(_x, _y)

	local factor = string.len(text) / 370

	DrawRect(_x, _y + 0.0125, 0.015 + factor, 0.03, 0, 0, 0, 65)
end

function RequestAnimationDict(AnimDict)
	RequestAnimDict(AnimDict)
	while not HasAnimDictLoaded(AnimDict) do
		Citizen.Wait(1)
	end
end
