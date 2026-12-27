local takeHostage = {
	allowedWeapons = {
		`WEAPON_PISTOL`,
		`WEAPON_COMBATPISTOL`,
		`WEAPON_CARBINERIFLE`,
		`WEAPON_SMG`,
		`WEAPON_AK_47_CHR`,
		`WEAPON_WOLFRIFLE_CANDLE`,
		`WEAPON_M249_ALLSTAR`,
		`WEAPON_MINISMG`,
		-- ajoute ici d’autres armes autorisées
	},
	InProgress = false,
	type = "",
	targetSrc = -1,
	agressor = {
		animDict = "anim@gangops@hostage@",
		anim = "perp_idle",
		flag = 49,
	},
	hostage = {
		animDict = "anim@gangops@hostage@",
		anim = "victim_idle",
		attachX = -0.24,
		attachY = 0.11,
		attachZ = 0.0,
		flag = 49,
	}
}


local activeThreads = false

local function startHostageThreads()
	if activeThreads then return end
	activeThreads = true

	Citizen.CreateThread(function()
		while takeHostage.InProgress do
			local sleep = 500
			if takeHostage.type == "agressor" then
				sleep = 0
				if not IsEntityPlayingAnim(PlayerPedId(), takeHostage.agressor.animDict, takeHostage.agressor.anim, 3) then
					TaskPlayAnim(PlayerPedId(), takeHostage.agressor.animDict, takeHostage.agressor.anim, 8.0, -8.0, -1,
						takeHostage.agressor.flag, 0, false, false, false)
				end
			elseif takeHostage.type == "hostage" then
				sleep = 0
				if not IsEntityPlayingAnim(PlayerPedId(), takeHostage.hostage.animDict, takeHostage.hostage.anim, 3) then
					TaskPlayAnim(PlayerPedId(), takeHostage.hostage.animDict, takeHostage.hostage.anim, 8.0, -8.0, -1,
						takeHostage.hostage.flag, 0, false, false, false)
				end
			end
			Wait(sleep)
		end
		activeThreads = false
	end)

	CreateThread(function()
		while takeHostage.InProgress do
			local sleep = 500
			local ped = PlayerPedId()

			if takeHostage.type == "agressor" then
				sleep = 0
				DisableControlAction(0, 24, true)
				DisableControlAction(0, 25, true)
				DisableControlAction(0, 47, true)
				DisableControlAction(0, 58, true)
				DisableControlAction(0, 21, true)
				DisablePlayerFiring(ped, true)
				ESX.ShowHelpNotification("Appuyez sur [G] pour relâcher, [H] pour tuer")

				if IsEntityDead(ped) then
					takeHostage.type = ""
					takeHostage.InProgress = false
					LoadAnimDict("reaction@shove")
					TaskPlayAnim(ped, "reaction@shove", "shove_var_a", 8.0, -8.0, -1, 168, 0, false, false, false)
					TriggerServerEvent("TakeHostage:releaseHostage", takeHostage.targetSrc)
				end

				if IsDisabledControlJustPressed(0, 47) then -- G relâcher
					takeHostage.type = ""
					takeHostage.InProgress = false
					LoadAnimDict("reaction@shove")
					TaskPlayAnim(ped, "reaction@shove", "shove_var_a", 8.0, -8.0, -1, 168, 0, false, false, false)
					TriggerServerEvent("TakeHostage:releaseHostage", takeHostage.targetSrc)
				elseif IsDisabledControlJustPressed(0, 74) then -- H tuer
					takeHostage.type = ""
					takeHostage.InProgress = false
					LoadAnimDict("anim@gangops@hostage@")
					TaskPlayAnim(ped, "anim@gangops@hostage@", "perp_fail", 8.0, -8.0, -1, 168, 0, false, false, false)
					TriggerServerEvent("TakeHostage:killHostage", takeHostage.targetSrc)
					TriggerServerEvent("TakeHostage:stop", takeHostage.targetSrc)
					Wait(100)
					SetPedShootsAtCoord(ped, 0.0, 0.0, 0.0, 0)
				end
			elseif takeHostage.type == "hostage" then
				sleep = 0
				DisableAllControlActions(0)
			end

			Wait(sleep)
		end
	end)
end


RegisterCommand("otage", function()
	callTakeHostage()
end)

function callTakeHostage()
	local ped = PlayerPedId()
	ClearPedSecondaryTask(ped)
	DetachEntity(ped, true, false)

	local canTakeHostage = false
	local foundWeapon

	for i = 1, #takeHostage.allowedWeapons do
		if HasPedGotWeapon(ped, takeHostage.allowedWeapons[i], false) then
			if GetAmmoInPedWeapon(ped, takeHostage.allowedWeapons[i]) > 0 then
				canTakeHostage = true
				foundWeapon = takeHostage.allowedWeapons[i]
				break
			end
		end
	end

	if not canTakeHostage then
		ESX.ShowNotification("~r~Vous avez besoin d'un pistolet avec des munitions pour prendre un otage !")
		return
	end

	if not takeHostage.InProgress then
		local closestPlayer = PlayerManager.getClosePlayers(3)
		if closestPlayer then
			local targetSrc = GetPlayerServerId(closestPlayer)
			if targetSrc ~= -1 then
				SetCurrentPedWeapon(ped, foundWeapon, true)
				local targetSrc = GetPlayerServerId(closestPlayer)
				if targetSrc ~= -1 then
					takeHostage.targetSrc = targetSrc
					takeHostage.foundWeapon = foundWeapon -- Sauvegarde pour plus tard
					TriggerServerEvent("TakeHostage:sync", targetSrc)
				else
					ESX.ShowNotification("~r~Erreur ID joueur.")
				end
			else
				ESX.ShowNotification("~r~Personne à proximité à prendre en otage !")
			end
		else
			ESX.ShowNotification("~r~Personne à proximité à prendre en otage !")
		end
	end
end

RegisterNetEvent("TakeHostage:syncTarget")
AddEventHandler("TakeHostage:syncTarget", function(target)
	local targetPed = GetPlayerPed(GetPlayerFromServerId(target))
	takeHostage.InProgress = true
	LoadAnimDict(takeHostage.hostage.animDict)
	AttachEntityToEntity(PlayerPedId(), targetPed, 0, takeHostage.hostage.attachX, takeHostage.hostage.attachY,
		takeHostage.hostage.attachZ, 0.5, 0.5, 0.0, false, false, false, false, 2, false)
	takeHostage.type = "hostage"
	startHostageThreads()
end)

RegisterNetEvent("TakeHostage:releaseHostage")
AddEventHandler("TakeHostage:releaseHostage", function()
	takeHostage.InProgress = false
	takeHostage.type = ""
	local ped = PlayerPedId()
	DetachEntity(ped, true, false)
	LoadAnimDict("reaction@shove")
	TaskPlayAnim(ped, "reaction@shove", "shoved_back", 8.0, -8.0, -1, 0, 0, false, false, false)
	Wait(250)
	ClearPedSecondaryTask(ped)
end)

RegisterNetEvent("TakeHostage:killHostage")
AddEventHandler("TakeHostage:killHostage", function()
	takeHostage.InProgress = false
	takeHostage.type = ""
	local ped = PlayerPedId()
	SetEntityHealth(ped, 0)
	DetachEntity(ped, true, false)
	LoadAnimDict("anim@gangops@hostage@")
	TaskPlayAnim(ped, "anim@gangops@hostage@", "victim_fail", 8.0, -8.0, -1, 168, 0, false, false, false)
end)

RegisterNetEvent("TakeHostage:cl_stop")
AddEventHandler("TakeHostage:cl_stop", function()
	takeHostage.InProgress = false
	takeHostage.type = ""
	local ped = PlayerPedId()
	ClearPedSecondaryTask(ped)
	DetachEntity(ped, true, false)
end)

RegisterNetEvent("TakeHostage:agressorStart")
AddEventHandler("TakeHostage:agressorStart", function(targetSrc)
	local ped = PlayerPedId()
	-- On s'assure d'avoir la bonne arme si on l'a sauvegardée, sinon on garde l'actuelle
	if takeHostage.foundWeapon then
		SetCurrentPedWeapon(ped, takeHostage.foundWeapon, true)
	end

	takeHostage.InProgress = true
	takeHostage.targetSrc = targetSrc
	LoadAnimDict(takeHostage.agressor.animDict)
	takeHostage.type = "agressor"
	startHostageThreads()
end)
