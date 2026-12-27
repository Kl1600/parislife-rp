local _ENV = PRLF2_Env('police2') -- PRLF_Core2 : environnement isolé (PRLF_Police2)
player.interactions = {}

if not Config.Interactions.enable then return end

local IsPedFatallyInjured      = IsPedFatallyInjured
local IsPedCuffed              = IsPedCuffed
local IsEntityPlayingAnim      = IsEntityPlayingAnim
local IsPedArmed               = IsPedArmed
local TriggerEvent             = TriggerEvent
local GetVehicleDoorAngleRatio = GetVehicleDoorAngleRatio

local function isEntityFragile(entity)
	return IsPedCuffed(entity)
		or IsEntityPlayingAnim(entity, 'dead', 'dead_a', 3)
		or IsEntityPlayingAnim(entity, 'mp_arresting', 'idle', 3)
		or IsEntityPlayingAnim(entity, 'missminuteman_1ig_2', 'handsup_base', 3)
		or IsEntityPlayingAnim(entity, 'missminuteman_1ig_2', 'handsup_enter', 3)
		or IsEntityPlayingAnim(entity, 'random@mugging3', 'handsup_standing_base', 3)
		or IsEntityPlayingAnim(entity, 'anim@move_m@prisoner_cuffed', 'idle', 3)
		or IsEntityPlayingAnim(entity, 'random@dealgonewrong', 'idle_a', 3)
end

-- PRLF : fouille par un joueur = mains levées uniquement (la police peut aussi menotté / à terre)
local function isEntityHandsUp(entity)
	return IsEntityPlayingAnim(entity, 'missminuteman_1ig_2', 'handsup_base', 3)
		or IsEntityPlayingAnim(entity, 'missminuteman_1ig_2', 'handsup_enter', 3)
		or IsEntityPlayingAnim(entity, 'random@mugging3', 'handsup_standing_base', 3)
end
local SEARCH_POLICE = { police = true, gn = true, municipale = true, pm = true }
local function canSearch(entity)
	if isEntityHandsUp(entity) then return true end
	local ok, job = pcall(function() return exports['es_extended']:getSharedObject().GetPlayerData().job end)
	return ok and job and SEARCH_POLICE[job.name] and isEntityFragile(entity) or false
end

local function isEntityHandCuffed(entity)
	return IsPedCuffed(entity)
		or IsEntityPlayingAnim(entity, 'anim@move_m@prisoner_cuffed', 'idle', 3)
		or IsEntityPlayingAnim(entity, 'mp_arresting', 'idle', 3)
end

local function playerInteractions()
	if Config.Interactions.search then
		table.insert(player.interactions, {
			name = 'search_suspect',
			icon = 'fas fa-magnifying-glass',
			label = "Fouiller",
			distance = 3,
			canInteract = function(entity, distance, coords, name)
				utils.debug(("^1search_suspect ^3 Is Target Fragile: %s"):format(isEntityFragile(entity)))
				utils.debug(("^1search_suspect ^3 Are you armed: %s"):format(IsPedArmed(cache.ped, 6)))

				return canSearch(entity)
			end,
			onSelect = function(data)
				ExecuteCommand("me fouille l'individu")
				exports.ox_inventory:openNearbyInventory()
			end,
		})
	end

	if Config.Interactions.handcuffs then
		table.insert(player.interactions,
			{
				name = 'handcuff_suspect',
				icon = 'fas fa-magnifying-glass',
				label = "Menotter le suspect",
				groups = {"police", "gn"},
				distance = 3,
				canInteract = function(entity, distance, coords, name)

					utils.debug(("^2handcuff_suspect ^3 Is target handcuffed: %s"):format(not
						isEntityHandCuffed(entity)))

					return not isEntityHandCuffed(entity)
				end,
				onSelect = function(data)
					player.handcuff(data.entity)
				end,
			}
		)
		table.insert(player.interactions,
			{
				name = 'uncuff_suspect',
				icon = 'fas fa-magnifying-glass',
				label = "Détacher les menottes",
				groups = {"police", "gn"},
				distance = 3,
				canInteract = function(entity, distance, coords, name)
					utils.debug(("uncuff_suspect Is Target handcuffed: %s"):format(isEntityHandCuffed(entity)))

					return isEntityHandCuffed(entity)
				end,
				onSelect = function(data)
					player.uncuff(data.entity)
				end,
			}
		)
	end

	if Config.Interactions.escort then
		table.insert(player.interactions,
			{
				name = 'drag_suspect',
				icon = 'fas fa-magnifying-glass',
				label = "Traîner le suspect",
				groups = Config.Interactions.jobs,
				distance = 3,
				canInteract = function(entity, distance, coords, name)
					utils.debug(("^4drag_suspect ^3 Is Target handcuffed: %s"):format(isEntityHandCuffed(entity)))

					return isEntityHandCuffed(entity)
				end,
				onSelect = function(data)
					player.drag(data.entity)
				end,
			}
		)
	end


	if Config.Interactions.fines then
		table.insert(player.interactions, {
			name = 'fine_suspect',
			icon = 'fas fa-magnifying-glass',
			label = "Mettre une amende",
			groups = Config.Interactions.jobs,
			distance = 3,
			onSelect = function(data)
				player.finePlayer(data.entity)
			end
		})
	end

	exports.ox_target:addGlobalPlayer(player.interactions)
end

playerInteractions()

PRLF2_Done('police2') -- PRLF_Core2 : fichier chargé jusqu'au bout
