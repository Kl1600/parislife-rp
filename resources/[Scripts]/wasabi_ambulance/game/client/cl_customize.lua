-- ParislifeRP : béquilles et fauteuil roulant réservés au CHU (job ambulance)
function IsCHU()
	return wsb.hasGroup('ambulance') and true or false
end

-----------------For support, scripts, and more----------------
--------------- https://discord.gg/wasabiscripts  -------------
---------------------------------------------------------------
if not wsb then return print((Strings.no_wsb):format(GetCurrentResourceName())) end
ESX = nil
QBCore = nil
if wsb.framework == 'esx' then
	ESX = exports['es_extended']:getSharedObject() -- Custom esx object?
end
if wsb.framework == 'qb' then
	QBCore = exports['qb-core']:GetCoreObject()
end

IsDispatched = false
local canRespawn = false
----------------------------------------------------------------
-- Customize text ui, notifications, target and more with the --
-- "wasabi_bridge" dependency in the "customize" directory    --
-- "wasabi_bridge/customize/cl_customize.lua"                 --
----------------------------------------------------------------


RegisterNetEvent('wasabi_ambulance:resetStatus', function() -- Set your own custom hunger/thirst reset logic?
	if wsb.framework == 'esx' then
		TriggerEvent('esx_status:set', 'hunger', 1000000)
		TriggerEvent('esx_status:set', 'thirst', 1000000)
	elseif wsb.framework == 'qb' then
		TriggerServerEvent('QBCore:Server:SetMetaData', 'hunger', 100)
		TriggerServerEvent('QBCore:Server:SetMetaData', 'thirst', 100)
	end
	if Config.MythicHospital then
		TriggerEvent('mythic_hospital:client:RemoveBleed')
		TriggerEvent('mythic_hospital:client:ResetLimbs')
	end
end)

RegisterNetEvent('wasabi_ambulance:customInjuryClear', function()
	exports['pma-voice']:resetProximityCheck()
end)

SetCarFuel = function(vehicle, value)
	if Config.FuelSystem == 'ox' then
		Entity(vehicle).state.fuel = value
	elseif Config.FuelSystem == 'legacy' then
		exports.LegacyFuel.SetFuel(vehicle, value)
	else
		SetVehicleFuelLevel(vehicle, value)
	end
end

SendDistressSignal = function()
	TriggerEvent('wasabi_bridge:notify', Strings.distress_sent_title, Strings.distress_sent_desc, 'success')
	TriggerServerEvent('wasabi_ambulance:onPlayerDistress') 
end

AddEventHandler('wasabi_ambulance:changeClothes', function(data)
	local gender = wsb.getGender()
	if not gender or gender == 0 or gender == 'm' then gender = 'male' end
	if gender == 'f' or gender == 1 then gender = 'female' end
	if data == 'civ_wear' then
		RemoveClothingProps()
		RequestCivilianOutfit()
		return
	end
	if type(data) ~= 'table' then return end
	SaveCivilianOutfit()
	RemoveClothingProps()
	if data[gender] and data[gender].clothing and next(data[gender].clothing) then
		for _, clothing in pairs(data[gender].clothing) do
			SetPedComponentVariation(wsb.cache.ped, clothing.component, clothing.drawable, clothing.texture, 0)
		end
	end
	if data[gender] and data[gender].props and next(data[gender].props) then
		for _, prop in pairs(data[gender].props) do
			SetPedPropIndex(wsb.cache.ped, prop.component, prop.drawable, prop.texture, true)
		end
	end
end)

-- Death screen related editables
-- Détermine la raison du décès et l'ID session du tueur (si un joueur est
-- responsable), pour affichage sur le death screen.
local WeaponDeathLabels = {
	[`WEAPON_UNARMED`] = "Mains nues",
	[`WEAPON_PISTOL`] = "Pistolet",
	[`WEAPON_PISTOL_MK2`] = "Pistolet",
	[`WEAPON_COMBATPISTOL`] = "Pistolet de combat",
	[`WEAPON_PISTOL50`] = "Pistolet .50",
	[`WEAPON_SNSPISTOL`] = "SNS Pistol",
	[`WEAPON_HEAVYPISTOL`] = "Pistolet lourd",
	[`WEAPON_SMG`] = "SMG",
	[`WEAPON_SMG_MK2`] = "SMG",
	[`WEAPON_MICROSMG`] = "Micro SMG",
	[`WEAPON_ASSAULTRIFLE`] = "Fusil d'assaut",
	[`WEAPON_ASSAULTRIFLE_MK2`] = "Fusil d'assaut",
	[`WEAPON_CARBINERIFLE`] = "Carabine",
	[`WEAPON_CARBINERIFLE_MK2`] = "Carabine",
	[`WEAPON_SPECIALCARBINE`] = "Carabine spéciale",
	[`WEAPON_ADVANCEDRIFLE`] = "Fusil avancé",
	[`WEAPON_MG`] = "Mitrailleuse",
	[`WEAPON_COMBATMG`] = "Mitrailleuse de combat",
	[`WEAPON_SNIPERRIFLE`] = "Sniper",
	[`WEAPON_HEAVYSNIPER`] = "Sniper lourd",
	[`WEAPON_HEAVYSNIPER_MK2`] = "Sniper lourd",
	[`WEAPON_PUMPSHOTGUN`] = "Fusil à pompe",
	[`WEAPON_SAWNOFFSHOTGUN`] = "Fusil à canon scié",
	[`WEAPON_ASSAULTSHOTGUN`] = "Fusil d'assaut (à pompe)",
	[`WEAPON_GRENADE`] = "Grenade",
	[`WEAPON_STICKYBOMB`] = "Bombe collante",
	[`WEAPON_PIPEBOMB`] = "Bombe artisanale",
	[`WEAPON_RPG`] = "Roquette",
	[`WEAPON_KNIFE`] = "Couteau",
	[`WEAPON_BAT`] = "Batte",
	[`WEAPON_HAMMER`] = "Marteau",
	[`WEAPON_CROWBAR`] = "Pied de biche",
	[`WEAPON_MACHETE`] = "Machette",
	[`WEAPON_RAMMEDBYVEHICLE`] = "Percuté par un véhicule",
	[`WEAPON_RUNOVERBYVEHICLE`] = "Écrasé par un véhicule",
	[`WEAPON_EXPLOSION`] = "Explosion",
	[`WEAPON_FALL`] = "Chute",
	[`WEAPON_DROWNING`] = "Noyade",
	[`WEAPON_FIRE`] = "Feu",
	[`WEAPON_ELECTRIC_UNARMED`] = "Choc électrique",
}

function GetDeathReasonAndKiller()
	local ped = PlayerPedId()
	local reason = "Inconnue"
	local killerId = "Aucun"

	local ok, causeHash = pcall(GetPedCauseOfDeath, ped)
	if ok and causeHash and WeaponDeathLabels[causeHash] then
		reason = WeaponDeathLabels[causeHash]
	end

	local okSrc, sourceEntity = pcall(GetPedSourceOfDeath, ped)
	if okSrc and sourceEntity and sourceEntity ~= 0 and DoesEntityExist(sourceEntity) then
		if sourceEntity == ped then
			killerId = "Vous-même"
		elseif IsPedAPlayer(sourceEntity) then
			local killerPlayerIndex = NetworkGetPlayerIndexFromPed(sourceEntity)
			if killerPlayerIndex and killerPlayerIndex ~= -1 then
				killerId = tostring(GetPlayerServerId(killerPlayerIndex))
			end
		elseif IsEntityAVehicle(sourceEntity) and reason == "Inconnue" then
			reason = "Véhicule"
		end
	end

	return reason, killerId
end

function StartDeathTimer()
	canRespawn = false
	if not Config.DisableDeathAnimation then
		SetGameplayCamRelativeHeading(-360)
	end

	-- Curseur cliquable pour les boutons du death screen, sans bloquer les
	-- contrôles du jeu (déplacement, rampement, etc. restent actifs).
	SetNuiFocus(true, true)
	SetNuiFocusKeepInput(true)

	-- On bloque uniquement la caméra (souris) pour ne pas la faire tourner en
	-- cliquant sur les boutons, sans toucher au reste des contrôles.
	IsDeathScreenOpen = true
	LocalPlayer.state:set('wsbDeathScreen', true, true)
	CreateThread(function()
		while IsDeathScreenOpen do
			-- Bloque tous les contrôles (caméra, touches d'action, Échap...).
			-- Les boutons du death screen restent cliquables : les clics NUI
			-- passent par le navigateur (CEF), pas par les contrôles du jeu.
			DisableAllControlActions(0)
			DisableAllControlActions(1)
			DisableAllControlActions(2)
			DisableControlAction(0, 200, true) -- INPUT_FRONTEND_PAUSE (Échap)
			DisableControlAction(0, 322, true) -- INPUT_FRONTEND_PAUSE_ALTERNATE
			DisableControlAction(0, 51, true)  -- INPUT_CONTEXT (E)
			DisableControlAction(0, 38, true)  -- INPUT_PICKUP (E)
			DisableControlAction(0, 245, true) -- INPUT_MP_TEXT_CHAT_ALL (T)
			Wait(0)
		end
	end)

	local earlySpawnTimer = math.floor(Config.RespawnTimer / 1000)
	local bleedoutTimer = math.floor(Config.BleedoutTimer / 1000)
	TriggerServerEvent('InteractSound_SV:PlayOnSource', 'mid', 0.1) ---cmiddleeast
	local deathReason, deathKillerId = GetDeathReasonAndKiller()

	SendNUIMessage({
		action = 'displayDeathScreen',
		counter = earlySpawnTimer,
		dispatched = false,
		canRespawn = canRespawn,
		type = Config.DeathScreenType,
		color = Config.UIColor,
		translationStrings = UIStrings,
		emsOnline = EMSAvailable or 0,
		showCount = Config.ShowEMSCountOnDeath or false,
		reason = deathReason,
		killerId = deathKillerId
	})

	CreateThread(function()
		while earlySpawnTimer > 0 and isDead do
			Wait(1000)
			if not wsb.playerLoaded then
				HideDeathNui()
				break
			end
			if earlySpawnTimer > 0 then
				earlySpawnTimer = earlySpawnTimer - 1
				if not IsCheckedIn and isDead then
					SendNUIMessage({
						action = 'updateDeathScreen',
						counter = earlySpawnTimer,
						dispatched = IsDispatched and true or false,
						canRespawn = canRespawn,
						emsOnline = EMSAvailable or 0,
						color = Config.UIColor,
						type = Config.DeathScreenType,
						showCount = Config.ShowEMSCountOnDeath or false
					})
				else
					HideDeathNui()
					break
				end
			end
		end
		while bleedoutTimer > 0 and isDead do
			if isDead == 'laststand' then SetEntityHealth(wsb.cache.ped, 0) end
			Wait(1000)
			if not wsb.playerLoaded then
				HideDeathNui()
				break
			end
			if bleedoutTimer > 0 then
				bleedoutTimer = bleedoutTimer - 1
				if not IsCheckedIn and isDead then
					SendNUIMessage({
						action = 'updateDeathScreen',
						counter = bleedoutTimer,
						dispatched = IsDispatched or false,
						canRespawn = canRespawn,
						emsOnline = EMSAvailable or 0,
						color = Config.UIColor,
						type = Config.DeathScreenType,
						showCount = Config.ShowEMSCountOnDeath or false
					})
				else
					HideDeathNui()
					break
				end
			end
		end
	end)


	CreateThread(function()
		local timeHeld = 0
		while earlySpawnTimer > 0 and isDead do
			Wait(0)
			if not IsDispatched then
				if IsControlJustReleased(0, 51) then --Old 47
					IsDispatched = true
					SendDistressSignal()
				end
			else
				Wait(1000)
			end
		end
		while bleedoutTimer > 0 and isDead do
			Wait(0)
			if not IsDispatched then
				if IsControlJustReleased(0, 51) then --Old 47
					IsDispatched = true
					SendDistressSignal()
				end
			end
			if not canRespawn then
				SendNUIMessage({
					action = 'updateDeathScreen',
					counter = bleedoutTimer,
					dispatched = IsDispatched or false,
					canRespawn = true,
					emsOnline = EMSAvailable or 0,
					color = Config.UIColor,
					type = Config.DeathScreenType,
					showCount = Config.ShowEMSCountOnDeath or false
				})
				canRespawn = true
			end
			if not IsCheckedIn then
				if IsControlPressed(0, 38) and timeHeld > 60 then
					StartRPDeath()
					break
				end
				if IsControlPressed(0, 38) then
					timeHeld = timeHeld + 1
				else
					timeHeld = 0
				end
			else
				Wait(1000)
			end
		end
		if bleedoutTimer < 1 and isDead then
			StartRPDeath()
		end
	end)
end

-- ===================== Boutons cliquables du death screen =====================
-- Remplace les anciennes touches maintenues par de vrais boutons NUI, tout en
-- déclenchant exactement les mêmes actions qu'avant.
RegisterNUICallback('deathscreen:callEms', function(data, cb)
	if isDead and not IsDispatched then
		IsDispatched = true
		SendDistressSignal()
	end
	cb({ ok = true })
end)

RegisterNUICallback('deathscreen:goToHospital', function(data, cb)
	if isDead and canRespawn and not IsCheckedIn then
		StartRPDeath()
	end
	cb({ ok = true })
end)

function OnPlayerDeath(stagetwo)
	if not isDead or isDead ~= 'dead' then
		isDead = 'dead'
		exports['pma-voice']:overrideProximityCheck(function(player)
			return false
		end)
		TriggerServerEvent('wasabi_ambulance:setDeathStatus', 'dead', true)
		DrugIntake = {}
		if not stagetwo then
			StartDeathTimer()
		end
		startDeathAnimation(false)
	else
		startDeathAnimation(true)
	end
	if Config.CompleteDeath.enabled and wsb.framework == 'esx' then
		TriggerServerEvent('wasabi_ambulance:deathCount')
	end
end

-- Job menu edits?
function OpenJobMenu()
	if not wsb.hasGroup(Config.ambulanceJobs or Config.ambulanceJob) then return end
	if isPlayerDead() then return end
	if not wsb.isOnDuty() then return end
	Options = {
		{
			title = Strings.annonce_title,
			description = Strings.annonce_desc,
			icon = 'truck-medical',
			arrow = false,
			event = 'wasabi_ambulance:annonceMenu',
			disabled = isPlayerDead() == true
		},
		{
			title = Strings.dispatch,
			description = Strings.dispatch_desc,
			icon = 'truck-medical',
			arrow = true,
			event = 'wasabi_ambulance:dispatchMenu',
			disabled = isPlayerDead() == true
		},
		{
			title = Strings.diagnose_patient,
			description = Strings.diagnose_patient_desc,
			icon = 'stethoscope',
			arrow = false,
			event = 'wasabi_ambulance:diagnosePlayer',
			disabled = isPlayerDead() == true
		},
		{
			title = Strings.revive_patient,
			description = Strings.revive_patient_desc,
			icon = 'kit-medical',
			arrow = false,
			event = 'wasabi_ambulance:reviveTarget',
			disabled = isPlayerDead() == true
		},
		{
			title = Strings.heal_patient,
			description = Strings.heal_patient_desc,
			icon = 'bandage',
			arrow = false,
			event = 'wasabi_ambulance:healTarget',
			disabled = isPlayerDead() == true
		},
		{
			title = Strings.place_patient,
			description = Strings.place_patient_desc,
			icon = 'car',
			arrow = false,
			event = 'wasabi_ambulance:placeInVehicle',
			disabled = isPlayerDead() == true
		},
		{
			title = "Demande de renfort",
			description = "Demander de l'aide à vos collègues",
			icon = 'walkie-talkie',
			arrow = true,
			event = 'wasabi_ambulance:backupMenu',
			disabled = isPlayerDead() == true
		},
		{
			title = "Appel Inter-Service",
			description = "Contacter Police/Gendarmerie/PM",
			icon = 'phone',
			arrow = true,
			event = 'wasabi_ambulance:interServiceMenu',
			disabled = isPlayerDead() == true
		}
	}
	if Config.EnviPrescriptions.enabled then
		local _job, grade = wsb.hasGroup(Config.ambulanceJobs or Config.ambulanceJob)
		if grade and grade >= Config.EnviPrescriptions.minRank then
			Options[#Options + 1] = {
				title = Strings.prescription_menu,
				description = Strings.prescription_menu_desc,
				icon = 'pills',
				arrow = true,
				event = 'envi-prescriptions:openPrescriptionsMenu',
				disabled = isPlayerDead() == true
			}
		end
	end
	Options[#Options + 1] = {
		title = Strings.sedate_patient,
		description = Strings.sedate_patient_desc,
		icon = 'syringe',
		arrow = false,
		event = 'wasabi_ambulance:useSedative',
		disabled = isPlayerDead() == true
	}
	Options[#Options + 1] = { -- Ryze option brancard !
		title = Strings.toggle_stretcher,
		description = Strings.toggle_stretcher_desc,
		icon = 'bed',
		arrow = false,
		event = 'wasabi_ambulance:toggleStretcher',
		disabled = isPlayerDead() == true
	}

	if Config?.wasabi_crutch?.crutchInJobMenu and IsCHU() then
		Options[#Options + 1] = {
			title = Strings.menu_crutch,
			description = Strings.menu_crutch_desc,
			icon = 'crutch',
			arrow = false,
			event = 'wasabi_ambulance:crutchMenu',
			disabled = isPlayerDead() == true
		}

		Options[#Options + 1] = {
			title = Strings.menu_remove_crutch,
			description = Strings.menu_remove_crutch_desc,
			icon = 'crutch',
			arrow = false,
			event = 'wasabi_ambulance:crutchRemoveMenu',
			disabled = isPlayerDead() == true
		}
	end
	if Config?.wasabi_crutch?.chairInJobMenu and IsCHU() then
		Options[#Options + 1] = {
			title = Strings.menu_chair,
			description = Strings.menu_chair_desc,
			icon = 'wheelchair',
			arrow = false,
			event = 'wasabi_ambulance:chairMenu',
			disabled = isPlayerDead() == true
		}

		Options[#Options + 1] = {
			title = Strings.menu_remove_chair,
			description = Strings.menu_remove_chair_desc,
			icon = 'wheelchair',
			arrow = false,
			event = 'wasabi_ambulance:chairRemoveMenu',
			disabled = isPlayerDead() == true
		}
	end

	if Config.billingSystem and Config?.wasabi_crutch?.billCrutch?.enabled and IsCHU() then
		Options[#Options + 1] = {
			title = "Facture béquilles / fauteuil",
			description = ("Facturer le patient pour ses béquilles ou son fauteuil roulant (%s€)"):format(Config.wasabi_crutch.billCrutch.amount),
			icon = 'file-invoice-dollar',
			arrow = false,
			event = 'wasabi_ambulance:billCrutch',
			disabled = isPlayerDead() == true
		}
	end

	if Config.billingSystem then
		Options[#Options + 1] = {
			title = "Facture Soin",
			description = "Facturer le patient concernant les soins (200€)",
			icon = 'file-invoice',
			arrow = false,
			event = 'wasabi_ambulance:billPatient',
			disabled = isPlayerDead() == true
		}
	end

	if Config.MobileMenu.enabled then
		wsb.showMenu({
			id = 'ems_job_menu',
			color = Config.UIColor,
			title = Strings.JobMenuTitle,
			position = Config.MobileMenu.position,
			options = Options
		})
		return
	end

	wsb.showContextMenu({
		id = 'ems_job_menu',
		color = Config.UIColor,
		title = Strings.JobMenuTitle,
		options = Options
	})
end

-- Medbag menu edits?
function InteractBag()
	if isPlayerDead() then return end
	if wsb.hasGroup(Config.ambulanceJobs or Config.ambulanceJob) or (Config.policeCanTreat.enabled and wsb.hasGroup(Config.policeCanTreat.jobs)) then
		local Options = {
			{
				title = Strings.medbag_tweezers,
				description = Strings.medbag_tweezers_desc,
				arrow = false,
				event = 'wasabi_ambulance:gItem',
				args = { item = Config.TreatmentItems.shot }
			},
			{
				title = Strings.medbag_suture,
				description = Strings.medbag_suture_desc,
				arrow = false,
				event = 'wasabi_ambulance:gItem',
				args = { item = Config.TreatmentItems.stabbed }
			},
			{
				title = Strings.medbag_icepack,
				description = Strings.medbag_icepack_desc,
				arrow = false,
				event = 'wasabi_ambulance:gItem',
				args = { item = Config.TreatmentItems.beat }
			},
			{
				title = Strings.medbag_burncream,
				description = Strings.medbag_burncream_desc,
				arrow = false,
				event = 'wasabi_ambulance:gItem',
				args = { item = Config.TreatmentItems.burned }
			},
			{
				title = Strings.medbag_defib,
				description = Strings.medbag_defib_desc,
				arrow = false,
				event = 'wasabi_ambulance:gItem',
				args = { item = Config.EMSItems.revive.item }
			},
			{
				title = Strings.medbag_medikit,
				description = Strings.medbag_medikit_desc,
				arrow = false,
				event = 'wasabi_ambulance:gItem',
				args = { item = Config.EMSItems.heal.item }
			},
			{
				title = Strings.medbag_sedative,
				description = Strings.medbag_sedative_desc,
				arrow = false,
				event = 'wasabi_ambulance:gItem',
				args = { item = Config.EMSItems.sedate.item }
			}

		}
		if Config?.wasabi_crutch?.crutchInMedbag?.enabled and IsCHU() then
			Options[#Options + 1] = {
				title = Strings.medbag_crutch,
				description = Strings.medbag_crutch_desc,
				arrow = false,
				event = 'wasabi_ambulance:gItem',
				args = { item = Config.wasabi_crutch.crutchInMedbag.item }
			}
		end
		if Config?.wasabi_crutch?.chairInMedbag?.enabled and IsCHU() then
			Options[#Options + 1] = {
				title = Strings.medbag_chair,
				description = Strings.medbag_chair_desc,
				arrow = false,
				event = 'wasabi_ambulance:gItem',
				args = { item = Config.wasabi_crutch.chairInMedbag.item }
			}
		end

		local menu = Config.MobileMenu.enabled and 'showMenu' or 'showContextMenu'

		wsb[menu]({
			id = 'medbag',
			title = Strings.medbag,
			color = Config.UIColor,
			position = Config.MobileMenu.position,
			options = Options
		})
	else
		TriggerEvent('wasabi_bridge:notify', Strings.not_medic, Strings.not_medic_desc, 'error')
	end
end



RegisterNetEvent('wasabi_ambulance:backupMenu', function()
	local Options = {
		{
			title = "Renfort Faible",
			description = "Pour une situation standard",
			icon = 'shield',
			arrow = false,
			event = 'wasabi_ambulance:sendBackup',
			args = { level = "Faible" }
		},
		{
			title = "Renfort Moyen",
			description = "Pour une situation complexe",
			icon = 'shield-halved',
			arrow = false,
			event = 'wasabi_ambulance:sendBackup',
			args = { level = "Moyen" }
		},
		{
			title = "Renfort Élevé",
			description = "Urgence vitale / absolue",
			icon = 'shield-virus',
			arrow = false,
			event = 'wasabi_ambulance:sendBackup',
			args = { level = "Élevé" }
		}
	}
	
	local menu = Config.MobileMenu.enabled and 'showMenu' or 'showContextMenu'
	wsb[menu]({
		id = 'backup_menu',
		title = "Demande de renfort",
		color = Config.UIColor,
		position = Config.MobileMenu.position,
		options = Options
	})
end)

RegisterNetEvent('wasabi_ambulance:sendBackup', function(data)
	local ped = PlayerPedId()
	local coords = GetEntityCoords(ped)
	local street, cross = GetStreetNameAtCoord(coords.x, coords.y, coords.z)
	local streetName = GetStreetNameFromHashKey(street)
	if cross ~= 0 then
		streetName = streetName .. " / " .. GetStreetNameFromHashKey(cross)
	end

	TriggerServerEvent('wasabi_ambulance:sendBackupRequest', data.level, streetName)
	TriggerEvent('wasabi_bridge:notify', "Renfort", "Demande de renfort " .. data.level .. " envoyée.", 'success')
end)

RegisterNetEvent('wasabi_ambulance:interServiceMenu', function()
	local Options = {
		{
			title = "CHU",
			description = "Appeler le CHU",
			icon = 'briefcase-medical',
			arrow = false,
			event = 'wasabi_ambulance:sendInterService',
			args = { target = "SAMU" }
		},
		{
			title = "Police",
			description = "Appeler la Police",
			icon = 'shield-halved',
			arrow = false,
			event = 'wasabi_ambulance:sendInterService',
			args = { target = "PN" }
		},
		{
			title = "GN",
			description = "Appeler la GN",
			icon = 'shield-halved',
			arrow = false,
			event = 'wasabi_ambulance:sendInterService',
			args = { target = "GN" }
		},
		{
			title = "Brigade Municipale",
			description = "Appeler la Brigade Municipale",
			icon = 'shield-halved',
			arrow = false,
			event = 'wasabi_ambulance:sendInterService',
			args = { target = "PM" }
		}
	}
	
	local menu = Config.MobileMenu.enabled and 'showMenu' or 'showContextMenu'
	wsb[menu]({
		id = 'interservice_menu',
		title = "Appel Inter-Service",
		color = Config.UIColor,
		position = Config.MobileMenu.position,
		options = Options
	})
end)

RegisterNetEvent('wasabi_ambulance:sendInterService', function(data)
	local ped = PlayerPedId()
	local coords = GetEntityCoords(ped)
	local street, cross = GetStreetNameAtCoord(coords.x, coords.y, coords.z)
	local streetName = GetStreetNameFromHashKey(street)
	if cross ~= 0 then
		streetName = streetName .. " / " .. GetStreetNameFromHashKey(cross)
	end

	TriggerServerEvent('wasabi_ambulance:sendInterServiceRequest', streetName, data.target)
	TriggerEvent('wasabi_bridge:notify', "Inter-Service", "Appel envoyé.", 'success')
end)

RegisterNetEvent('wasabi_ambulance:setBackupBlip', function(coords, job, level)
	local blip = AddBlipForCoord(coords.x, coords.y, coords.z)
	SetBlipSprite(blip, 161)
	SetBlipScale(blip, 1.2)
	
	local color = 1 -- Rouge (par défaut)
	if level == "Faible" then
		color = 2 -- Vert
	elseif level == "Moyen" then
		color = 81 -- Orange
	elseif level == "Élevé" then
		color = 1 -- Rouge
	end
	SetBlipColour(blip, color)
	
	BeginTextCommandSetBlipName("STRING")
	AddTextComponentString("Renfort " .. level .. " - " .. string.upper(job))
	EndTextCommandSetBlipName(blip)
	
	TriggerEvent('wasabi_bridge:notify', "Renfort", "Une demande de renfort a été signalée sur votre GPS.", 'inform')
	
	SetTimeout(60000, function()
		if DoesBlipExist(blip) then RemoveBlip(blip) end
	end)
end)

RegisterNetEvent('wasabi_ambulance:setInterServiceBlip', function(coords, job)
	local blip = AddBlipForCoord(coords.x, coords.y, coords.z)
	SetBlipSprite(blip, 436)
	SetBlipScale(blip, 1.2)
	SetBlipColour(blip, 4)
	BeginTextCommandSetBlipName("STRING")
	AddTextComponentString("Appel Inter-Service - " .. string.upper(job))
	EndTextCommandSetBlipName(blip)
	
	TriggerEvent('wasabi_bridge:notify', "Inter-Service", "Une demande d'assistance a été signalée sur votre GPS.", 'inform')
	
	SetTimeout(60000, function()
		if DoesBlipExist(blip) then RemoveBlip(blip) end
	end)
end)


-- =====================================================================
--  ParislifeRP : béquilles automatiques après chaque mort
--  Dès que le joueur passe de « mort / au sol » à « vivant », il reçoit
--  des béquilles (quelle que soit la façon dont il s'est relevé).
-- =====================================================================
CreateThread(function()
    local cfg = Config.wasabi_crutch and Config.wasabi_crutch.crutchOnRevive
    if not cfg or not cfg.enabled then return end

    local wasDead = false
    while true do
        local dead = LocalPlayer.state.isDead or LocalPlayer.state.dead
        if dead then
            -- mort en zone gunfight : pas de béquilles
            wasDead = not LocalPlayer.state.inGunfight
        elseif wasDead then
            wasDead = false
            -- pendant un séjour à l'hôpital, on attend la sortie (le fauteuil est donné là-bas)
            while IsCheckedIn do Wait(1000) end
            -- petit délai : laisse le temps à l'hôpital de donner ses propres béquilles
            SetTimeout(8000, function()
                if LocalPlayer.state.isDead or LocalPlayer.state.dead then return end
                if LocalPlayer.state.inGunfight then return end
                -- revive staff « cheater/freekill » (wolf-admin) : pas de béquilles
                if LocalPlayer.state.noCrutchRevive then return end
                if GetResourceState('wasabi_crutch') ~= 'started' then return end
                local ok, active = pcall(function() return exports.wasabi_crutch:IsCrutchActive() end)
                if ok and active then return end
                -- déjà en fauteuil roulant (retour hôpital) : pas de béquilles en plus
                local ok2, chair = pcall(function() return exports.wasabi_crutch:IsWheelchairActive() end)
                if ok2 and chair then return end
                TriggerServerEvent('wasabi_crutch:giveCrutch', GetPlayerServerId(PlayerId()), cfg.duration or 20)
            end)
        end
        Wait(1000)
    end
end)


-- =====================================================================
--  ParislifeRP : facture béquilles / fauteuil roulant (CHU uniquement)
-- =====================================================================
AddEventHandler('wasabi_ambulance:billCrutch', function()
	local cfg = Config?.wasabi_crutch?.billCrutch
	if not cfg or not cfg.enabled or not IsCHU() then return end

	local coords = GetEntityCoords(wsb.cache.ped)
	local player = wsb.getClosestPlayer(vec3(coords.x, coords.y, coords.z), 2.0)
	if not player then
		return TriggerEvent('wasabi_bridge:notify', Strings.no_nearby, Strings.no_nearby_desc, 'error')
	end

	local targetId = GetPlayerServerId(player)
	local amount = cfg.amount or 300
	if Config.billingSystem == 'esx' then
		TriggerServerEvent('esx_billing:sendBill', targetId, 'society_ambulance', cfg.label or 'CHU', amount)
	elseif Config.billingSystem == 'pefcl' then
		TriggerServerEvent('wasabi_ambulance:billPlayer', targetId, amount)
	elseif Config.billingSystem == 'qb' then
		TriggerServerEvent('wasabi_ambulance:qbBill', targetId, amount, 'ambulance')
	else
		return print('[wasabi_ambulance] Facture béquilles : système de facturation non géré')
	end
	TriggerEvent('wasabi_bridge:notify', 'Facture', ('Facture de %s€ envoyée pour les béquilles / le fauteuil.'):format(amount), 'success')
end)
