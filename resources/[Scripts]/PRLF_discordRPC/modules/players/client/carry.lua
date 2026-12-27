local carry = {
	InProgress = false,
	targetSrc = -1,
	type = "",
	personCarrying = {
		animDict = "missfinale_c2mcs_1",
		anim = "fin_c2_mcs_1_camman",
		flag = 49,
	},
	personCarried = {
		animDict = "nm",
		anim = "firemans_carry",
		attachX = 0.27,
		attachY = 0.15,
		attachZ = 0.63,
		flag = 33,
	}
}


RegisterCommand("porter", function()
	local isDead = false
	if GetResourceState('wasabi_ambulance') == 'started' then
		isDead = exports.wasabi_ambulance:isPlayerDead()
	end

	if isDead then
		ESX.ShowNotification("Vous ne pouvez pas porter quelqu'un si vous êtes mort.")
		return
	end

	if not carry.InProgress then
		local closestPlayer = PlayerManager.getClosePlayers(3)
		if closestPlayer then
			local targetSrc = GetPlayerServerId(closestPlayer)
			if targetSrc ~= -1 then
				-- ParislifeRP : on porte directement, sans demander l'accord de l'autre joueur
				TriggerServerEvent("CarryPeople:request", targetSrc)
			else
				ESX.ShowNotification("Personne à proximité à porter !")
			end
		else
			ESX.ShowNotification("Personne à proximité à porter !")
		end
	else
		carry.InProgress = false
		ClearPedSecondaryTask(PlayerPedId())
		DetachEntity(PlayerPedId(), true, false)
		TriggerServerEvent("CarryPeople:stop", carry.targetSrc)
		carry.targetSrc = -1
		ESX.ShowNotification("Vous avez posé la personne.")
	end
end, false)

RegisterNetEvent("CarryPeople:askPermission", function(targetSrc)
	Citizen.CreateThread(function()
		local timer = 0
		while timer < 1000 do
			timer = timer + 1
			ESX.ShowHelpNotification("~b~Quelqu'un veut vous porter.~n~~g~Y Accepter~n~~r~BACK Refuser")
			if IsControlJustPressed(0, 246) then -- Y
				TriggerServerEvent("CarryPeople:accept", targetSrc)
				return
			end
			if IsControlJustPressed(0, 249) then -- BACKSPACE (N)
				TriggerServerEvent("CarryPeople:refuse", targetSrc)
				return
			end
			Wait(0)
		end
	end)
end)

RegisterNetEvent("CarryPeople:startSource", function(targetSrc)
	carry.InProgress = true
	carry.targetSrc = targetSrc
	carry.type = "carrying"

	LoadAnimDict(carry.personCarrying.animDict)

	Citizen.CreateThread(function()
		while carry.InProgress do
			local ped = PlayerPedId()
			if carry.type == "carrying" and not IsEntityPlayingAnim(ped, carry.personCarrying.animDict, carry.personCarrying.anim, 3) then
				TaskPlayAnim(ped, carry.personCarrying.animDict, carry.personCarrying.anim, 8.0, -8.0, -1,
					carry.personCarrying.flag, 0, false, false, false)
			elseif carry.type == "beingcarried" and not IsEntityPlayingAnim(ped, carry.personCarried.animDict, carry.personCarried.anim, 3) then
				TaskPlayAnim(ped, carry.personCarried.animDict, carry.personCarried.anim, 8.0, -8.0, -1,
					carry.personCarried.flag, 0, false, false, false)
			end
			Wait(500)
		end
	end)
end)

RegisterNetEvent("CarryPeople:syncTarget", function(targetSrc)
	local targetPed = GetPlayerPed(GetPlayerFromServerId(targetSrc))
	carry.InProgress = true
	carry.type = "beingcarried"
	LoadAnimDict(carry.personCarried.animDict)
	AttachEntityToEntity(PlayerPedId(), targetPed, 0, carry.personCarried.attachX, carry.personCarried.attachY,
		carry.personCarried.attachZ, 0.5, 0.5, 180.0, false, false, false, false, 2, false)

	Citizen.CreateThread(function()
		while carry.InProgress do
			local ped = PlayerPedId()
			if not IsEntityPlayingAnim(ped, carry.personCarried.animDict, carry.personCarried.anim, 3) then
				TaskPlayAnim(ped, carry.personCarried.animDict, carry.personCarried.anim, 8.0, -8.0, -1,
					carry.personCarried.flag, 0, false, false, false)
			end
			Wait(500)
		end
	end)
end)

RegisterNetEvent("CarryPeople:cl_stop", function()
	carry.InProgress = false
	ClearPedSecondaryTask(PlayerPedId())
	DetachEntity(PlayerPedId(), true, false)
end)

-- =====================================================================
--  ParislifeRP : menu contextuel (Alt + clic droit)
--  « Porter » sur un joueur (3 m maximum), « Poser la personne » quand on porte quelqu'un
-- =====================================================================
local function PutDown()
	if not carry.InProgress or carry.type ~= "carrying" then return end
	carry.InProgress = false
	ClearPedSecondaryTask(PlayerPedId())
	DetachEntity(PlayerPedId(), true, false)
	TriggerServerEvent("CarryPeople:stop", carry.targetSrc)
	carry.targetSrc = -1
	ESX.ShowNotification("Vous avez posé la personne.")
end

local function FindCtx()
	if GetResourceState('PRLF_Core2') == 'started' then return 'PRLF_Core2' end
	if GetResourceState('ContextMenuV6') == 'started' then return 'ContextMenuV6' end
end

local carryCtxRegistered = false
local function RegisterCarryContext()
	if carryCtxRegistered then return end
	carryCtxRegistered = true
	local res, tries = FindCtx(), 0
	while not res and tries < 60 do Wait(1000) tries = tries + 1 res = FindCtx() end
	if not res then carryCtxRegistered = false return end
	Wait(1500)
	local ECM = exports[res]
	local function add(label, icon, fn)
		local id = ECM:AddItem(0, label)
		ECM:LeftIcon(id, icon)
		ECM:CloseOnActivate(id, true)
		ECM:OnActivate(id, function() CreateThread(fn) end)
	end

	ECM:Register(function(_, _, _, hit)
		-- on porte déjà quelqu'un : on peut le poser en cliquant n'importe où
		if carry.InProgress then
			if carry.type == "carrying" then add('Poser la personne', 'fa-solid fa-person-arrow-down-to-line', PutDown) end
			return
		end
		if not hit or hit == 0 or not DoesEntityExist(hit) then return end
		local me = PlayerPedId()
		if hit == me or not IsEntityAPed(hit) or not IsPedAPlayer(hit) or IsPedInAnyVehicle(me, false) then return end
		if #(GetEntityCoords(me) - GetEntityCoords(hit)) > 3.0 then return end
		if GetResourceState('wasabi_ambulance') == 'started' and exports.wasabi_ambulance:isPlayerDead() then return end
		local targetSrc = GetPlayerServerId(NetworkGetPlayerIndexFromPed(hit))
		if not targetSrc or targetSrc <= 0 then return end
		add('Porter', 'fa-solid fa-people-carry-box', function()
			if carry.InProgress then return end
			TriggerServerEvent("CarryPeople:request", targetSrc)
		end)
	end)
end

CreateThread(RegisterCarryContext)
AddEventHandler('onClientResourceStop', function(name)
	if name == 'PRLF_Core2' or name == 'ContextMenuV6' then carryCtxRegistered = false end
end)
AddEventHandler('onClientResourceStart', function(name)
	if name == 'PRLF_Core2' or name == 'ContextMenuV6' then CreateThread(RegisterCarryContext) end
end)
