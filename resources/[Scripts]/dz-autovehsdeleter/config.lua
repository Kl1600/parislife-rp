Config = {}

Config.TimeLoop = 120 -- In Minutes - Every 55 minues the counter shows on screen before the auto vehicles deleter
Config.TimerDuration = 1  -- In Minutes - The timer start counting 5 minutes before the auto vehicles deleter
Config.TimerLastAlert = 30  -- In Seconds - The timer's color change to red when it reachs 20 seconds to alert players

Config.ScreenTimer = { -- Timer screen position
	Text = {0.025, 0.486}, -- Timer text screen position
	Rect = {0.08, 0.50}, -- Timer background screen position
	
	Font = 4, -- Timer text font type
	CustomFont = { -- This option for servers that use custom fonts or other languages - Used Natives: RegisterFontFile(FontName) / RegisterFontId(FontName)
		UseCustomFont = false, -- Set to "true" to enable using custom font
		FontName = '', -- Custom font file name
	},
	
	TextColors = {
		Clear   = { 0, 255, 0 },		-- Green
		Normal  = { 255, 255, 255 },	-- White
		Warning = { 255, 0, 0 },		-- Red
		Stopped = { 0, 255, 255 },		-- Cyan
	},
}

------------------------------------------------------------------------------------------------------------------
----------------------------------------------- Ignore Options ---------------------------------------------------

Config.IgnoreOwnedVehicles = false -- The auto vehicles deleter won't remove players spawned vehicles
Config.IgnoreLockedVehicles = false -- The auto vehicles deleter won't remove the locked vehciles
Config.IgnoreMissionVehicles = false -- The auto vehicles deleter won't remove the mission entity vehciles

Config.IgnoreZones = { -- Vehicle in this custom zones will not be deleted
	{ Coords = vector3(-41.26, -1097.4, 26.0), Radius = 42.0 }, -- Cardealer Zone example
	-- { Coords = vector3(0.0, 0.0, 0.0), Radius = 100.0 },
}

Config.IgnoreModels = { -- The auto vehicles deleter won't remove those models
	---`journey`,



	-- `model`,
}

------------------------------------------------------------------------------------------------------------------
------------------------------------------------- Translation ----------------------------------------------------

Config.Translation = {
	['auto_vehs_del']	= 'Suppression de véhicules inactif.',
	['all_clear']		= 'Tout est clair, profitez sur Parislife ✅',
	['timer_stopped']	= 'Suppression de véhicules automobiles arrêté.',
}

------------------------------------------------------------------------------------------------------------------
------------------------------------ Pre-Configured Timer Screen Position ----------------------------------------

-- Right Side:

	-- Top Right:
		-- Text = {0.87, 0.036},
		-- Rect = {0.925, 0.05},

	-- Middle Right:
		-- Text = {0.87, 0.486},
		-- Rect = {0.925, 0.50},

	-- Bottom Right:
		-- Text = {0.87, 0.936},
		-- Rect = {0.925, 0.95},



-- Left Side:

	-- Top Left:
		-- Text = {0.025, 0.036},
		-- Rect = {0.08, 0.05},

	-- Middle Left:
		-- Text = {0.025, 0.486},
		-- Rect = {0.08, 0.50},

	-- Bottom Left:
		-- Text = {0.025, 0.936},
		-- Rect = {0.08, 0.95},