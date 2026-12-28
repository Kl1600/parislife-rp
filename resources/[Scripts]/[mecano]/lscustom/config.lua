Config                  = {}
Config.DrawDistance     = 15.0
Config.Locale           = 'fr'
Config.IsMecanoJobOnly  = true
Config.OnlyUpgradeJob   = { "pariscustom", "cergymeca" } -- Jobs qui ont accès uniquement aux perfs (sauf cergymeca qui a les deux)
Config.FullAccessJobs   = { "cergymeca", "pariscustom", "parismeca" } -- ParislifeRP : les 3 garages ont perfs ET custom
Config.shopProfit       = 20
Config.shopProfitPerJob = {
	["cergymeca"] = 30, -- Bénéfice net de 30% pour Cergy Méca
}


Config.Zones = {
	ls1 = {
		job                 = "pariscustom",
		Pos                 = vector3(-313.213928, -134.794342, 39.009731),
		distanceInteraction = 1.5,
		distance            = 20.5,
		MarkerType          = 1,
		Size                = vector3(1.75, 1.75, 0.10),
		Color               = vector4(15, 67, 178, 100)
	},
	ls2 = {
		job                 = "pariscustom",
		Pos                 = vector3(-317.452515, -145.299484, 39.009686),
		distanceInteraction = 1.5,
		distance            = 20.5,
		MarkerType          = 1,
		Size                = vector3(1.75, 1.75, 0.10),
		Color               = vector4(15, 67, 178, 100)
	},
	ls3 = {
		job                 = "pariscustom",
		Pos                 = vector3(-321.463989, -156.213394, 39.009743),
		distanceInteraction = 1.5,
		distance            = 20.5,
		MarkerType          = 1,
		Size                = vector3(1.75, 1.75, 0.10),
		Color               = vector4(15, 67, 178, 100)
	},
	ls4 = {
		job                 = "pariscustom",
		Pos                 = vector3(-340.234039, -161.901093, 39.009399),
		distanceInteraction = 1.5,
		distance            = 20.5,
		MarkerType          = 1,
		Size                = vector3(1.75, 1.75, 0.10),
		Color               = vector4(15, 67, 178, 100)
	},
	ls5 = {
		job                 = "parismeca",
		Pos                 = vector3(-2200.465576, -401.129822, 13.821227),
		distanceInteraction = 1.5,
		distance            = 20.5,
		MarkerType          = 1,
		Size                = vector3(1.75, 1.75, 0.10),
		Color               = vector4(15, 67, 178, 100)
	},
	ls6 = {
		job                 = "parismeca",
		Pos                 = vector3(-2207.224121, -408.836243, 13.821225),
		distanceInteraction = 1.5,
		distance            = 20.5,
		MarkerType          = 1,
		Size                = vector3(1.75, 1.75, 0.10),
		Color               = vector4(15, 67, 178, 100)
	},
	ls8 = {
		job                 = "parismeca",
		Pos                 = vector3(-2233.748291, -385.955139, 13.662421),
		distanceInteraction = 1.5,
		distance            = 20.5,
		MarkerType          = 1,
		Size                = vector3(1.75, 1.75, 0.10),
		Color               = vector4(15, 67, 178, 100)
	},


	-- Ajoute d'autre points pour custom si tu veux !
	ls9 = {
		job                 = "cergymeca",
		Pos                 = vector3(163.551682, 6650.280273, 31.905815), -- Points a faire vec3(163.551682, 6650.280273, 31.905815)
		distanceInteraction = 1.5,
		distance            = 20.5,
		MarkerType          = 1,
		Size                = vector3(1.75, 1.75, 0.10),
		Color               = vector4(15, 67, 178, 100)
	},

	ls10 = {
		job                 = "cergymeca",
		Pos                 = vector3(168.364166, 6645.502930, 31.905819), -- Points a faire vec3(163.551682, 6650.280273, 31.905815) vec3(168.364166, 6645.502930, 31.905819)
		distanceInteraction = 1.5,
		distance            = 20.5,
		MarkerType          = 1,
		Size                = vector3(1.75, 1.75, 0.10),
		Color               = vector4(15, 67, 178, 100)
	},

	ls11 = {
		job                 = "cergymeca",
		Pos                 = vector3(150.581711, 6648.302246, 31.905836), --vec3(150.581711, 6648.302246, 31.905836)
		distanceInteraction = 1.5,
		distance            = 20.5,
		MarkerType          = 1,
		Size                = vector3(1.75, 1.75, 0.10),
		Color               = vector4(15, 67, 178, 100)
	},
}


function GetPlatesName(index)
	if (index == 0) then
		return _U('blue_on_white_1')
	elseif (index == 1) then
		return _U('yellow_on_black')
	elseif (index == 2) then
		return _U('yellow_blue')
	elseif (index == 3) then
		return _U('blue_on_white_2')
	elseif (index == 4) then
		return _U('blue_on_white_3')
	end
end

Config.bodyParts = {
	[1] = {
		mod = 'modSpoilers',
		label = _U('spoilers'),
		modType = 0,
		items = {
			label = {},
			price = 0.35
		}
	},
	[2] = {
		mod = 'modFrontBumper',
		label = _U('frontbumper'),
		modType = 1,
		items = {
			label = {},
			price = 0.35
		}
	},
	[3] = {
		mod = 'modRearBumper',
		label = _U('rearbumper'),
		modType = 2,
		items = {
			label = {},
			price = 0.35
		}
	},
	[4] = {
		mod = 'modSideSkirt',
		label = _U('sideskirt'),
		modType = 3,
		items = {
			label = {},
			price = 0.35
		}
	},
	[5] = {
		mod = 'modExhaust',
		label = _U('exhaust'),
		modType = 4,
		items = {
			label = {},
			price = 0.35
		}
	},
	[6] = {
		mod = 'modFrame',
		label = _U('cage'),
		modType = 5,
		items = {
			label = {},
			price = 0.35
		}
	},
	[7] = {
		mod = 'modGrille',
		label = _U('grille'),
		modType = 6,
		items = {
			label = {},
			price = 0.35
		}
	},
	[8] = {
		mod = 'modHood',
		label = _U('hood'),
		modType = 7,
		items = {
			label = {},
			price = 0.35
		}
	},
	[9] = {
		mod = 'modFender',
		label = _U('leftfender'),
		modType = 8,
		items = {
			label = {},
			price = 0.35
		}
	},
	[10] = {
		mod = 'modRightFender',
		label = _U('rightfender'),
		modType = 9,
		items = {
			label = {},
			price = 0.35
		}
	},
	[11] = {
		mod = 'modRoof',
		label = _U('roof'),
		modType = 10,
		items = {
			label = {},
			price = 0.35
		}
	},
	[12] = {
		mod = 'wheels',
		label = _U('wheel_type'),
		items = { _U('sport'), _U('muscle'), _U('lowrider'), _U('suv'), _U('allterrain'), _U('tuning'), _U('highend'), _U('motorcycle') },
		modType = 23,
		wheelType = { 0, 1, 2, 3, 4, 5, 7, 6 },
	},
	[13] = {
		mod = 'modFrontWheels',
		label = _U('wheels'),
		modType = 23,
		items = {
			label = {},
			price = 0.35
		}
	}
}

Config.windowTints = {
	mod = 'windowTint',
	label = { '[1/7]', '[2/7]', '[3/7]', '[4/7]', '[5/7]', '[6/7]', '[7/7]' },
	label1 = _U('windowtint'),
	tint = { -1, 0, 1, 2, 3, 4, 5 },
	price = 0.35
}

Config.colorParts = {
	label = { "Primaire", "Secondaire", "Nacré", "Fenêtre", "Intérieur" },
	mod = { 'primary', 'secondary', 'pearlescent', 'windows', 'interior' },
	wheelColorPrice = 0.48,
	primaryColorPrice = 3,
	secondaryColorPrice = 2,
	pearlescentColorPrice = 2,
	interiorColorPrice = 2,
	customPrimaryColorPrice = 2,
	customSecondaryColorPrice = 2,
	primaryPaintFinishPrice = 3,
	secondaryPaintFinishPrice = 2
}

Config.resprayTypes = {
	[1] = {
		label = { "Métallique", "Matte", "Util", "Worn", "Brushed", "Autre", "Personnaliser" },
		mod = { 'metallic', 'matte', 'util', 'worn', 'brushed', 'others', 'personalize' }
	},
	[2] = {
		label = { "Métallique", "Matte", "Util", "Worn", "Brushed", "Autre", "Personnaliser" },
		mod = { 'metallic', 'matte', 'util', 'worn', 'brushed', 'others', 'personalize' }
	},
	[3] = {
		label = { "Métallique", "Matte", "Util", "Worn", "Brushed", "Autre" },
		mod = { 'metallic', 'matte', 'util', 'worn', 'brushed', 'others' }
	},
	[4] = {
		label = { '[1/7]', '[2/7]', '[3/7]', '[4/7]', '[5/7]', '[6/7]', '[7/7]' },
		tint = { -1, 0, 1, 2, 3, 4, 5 },
		price = 0.35
	},
	[5] = {
		label = { "Métallique", "Matte", "Util", "Worn", "Brushed", "Autre" },
		mod = { 'metallic', 'matte', 'util', 'worn', 'brushed', 'others' }
	},
}

Config.tireSmoke = {
	mod = 'modSmokeEnabled',
	label = _U('tireSmoke'),
	mod1 = 'tyreSmokeColor',
	label1 = _U('tireSmokeColor'),
	price = 0.35
}

Config.xenon = {
	mod = 'modXenon',
	label = _U('headlights'),
	mod1 = 'xenonColor',
	label1 = _U('xenonColor'),
	items = {
		label = { '[1/14]', '[2/14]', '[3/14]', '[4/14]', '[5/14]', '[6/14]', '[7/14]', '[8/14]', '[9/14]', '[10/14]', '[11/14]', '[12/14]', '[13/14]', '[14/14]' },
		color = { -1, 0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12 }
	},
	price = 0.35
}

Config.colorPalette = {
	[1] = {
		metallic = { 0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 27, 28, 29, 30, 31, 32, 33, 34, 35, 36, 37, 38, 49, 50, 51, 52, 53, 54, 61, 62, 63, 64, 65, 66, 67, 68, 69, 70, 71, 72, 73, 74, 88, 89, 90, 91, 92, 93, 94, 95, 96, 97, 98, 99, 100, 101, 102, 103, 104, 105, 106, 107, 112, 125, 137, 141, 142, 143, 145, 146, 150, 156 }
	},
	[2] = {
		matte = { 12, 13, 14, 39, 40, 41, 42, 55, 82, 83, 84, 128, 129, 131, 148, 149, 151, 152, 153, 154, 155 }
	},
	[3] = {
		util = { 15, 16, 17, 18, 19, 20, 43, 44, 45, 56, 57, 75, 76, 77, 78, 79, 80, 81, 108, 109, 110, 122 }
	},
	[4] = {
		worn = { 21, 22, 23, 24, 25, 26, 47, 48, 58, 59, 60, 85, 86, 87, 113, 114, 115, 116, 121, 123, 124, 126, 130, 132, 133 }
	},
	[5] = {
		brushed = { 117, 118, 119, 159 }
	},
	[6] = {
		others = { 120, 127, 134, 135, 136, 138, 139, 140, 144, 147, 157, 158 }
	},
	[7] = {
		personalize = {}
	},
	[8] = {
		wheelPrice = 0.35
	}
}

Config.paintFinish = { 0, 12, 15, 21, 117, 120 }

Config.neons = {
	[1] = {
		mod = 'leftNeon',
		label = _U('leftNeon'),
		price = 0.35
	},
	[2] = {
		mod = 'rightNeon',
		label = _U('rightNeon'),
		price = 0.35
	},
	[3] = {
		mod = 'frontNeon',
		label = _U('frontNeon'),
		price = 0.35
	},
	[4] = {
		mod = 'backNeon',
		label = _U('backNeon'),
		price = 0.35
	},
	[5] = {
		label = 'Cor neon',
		mod = 'neonColor',
		mod1 = 'neonEnabled',
		price = 0.35
	}
}

Config.extras = {
	[1] = {
		mod = 'modPlateHolder',
		label = _U('modplateholder'),
		modType = 25,
		items = {
			label = {},
			price = 0.35
		}
	},
	[2] = {
		mod = 'modVanityPlate',
		label = _U('modvanityplate'),
		modType = 26,
		items = {
			label = {},
			price = 0.35
		}
	},
	[3] = {
		mod = 'modTrimA',
		label = _U('interior'),
		modType = 27,
		items = {
			label = {},
			price = 0.35
		}
	},
	[4] = {
		mod = 'modOrnaments',
		label = _U('trim'),
		modType = 28,
		items = {
			label = {},
			price = 0.35
		}
	},
	[5] = {
		mod = 'modDashboard',
		label = _U('dashboard'),
		modType = 29,
		items = {
			label = {},
			price = 0.35
		}
	},
	[6] = {
		mod = 'modDial',
		label = _U('speedometer'),
		modType = 30,
		items = {
			label = {},
			price = 0.35
		}
	},
	[7] = {
		mod = 'modDoorSpeaker',
		label = _U('door_speakers'),
		modType = 31,
		items = {
			label = {},
			price = 0.35
		}
	},
	[8] = {
		mod = 'modSeats',
		label = _U('seats'),
		modType = 32,
		items = {
			label = {},
			price = 0.35
		}
	},
	[9] = {
		mod = 'modSteeringWheel',
		label = _U('steering_wheel'),
		modType = 33,
		items = {
			label = {},
			price = 0.35
		}
	},
	[10] = {
		mod = 'modShifterLeavers',
		label = _U('gear_lever'),
		modType = 34,
		items = {
			label = {},
			price = 0.35
		}
	},
	[11] = {
		mod = 'modAPlate',
		label = _U('quarter_deck'),
		modType = 35,
		items = {
			label = {},
			price = 0.35
		}
	},
	[12] = {
		mod = 'modSpeakers',
		label = _U('speakers'),
		modType = 36,
		items = {
			label = {},
			price = 0.35
		}
	},
	[13] = {
		mod = 'modTrunk',
		label = _U('trunk'),
		modType = 37,
		items = {
			label = {},
			price = 0.35
		}
	},
	[14] = {
		mod = 'modHydrolic',
		label = _U('hydraulic'),
		modType = 38,
		items = {
			label = {},
			price = 0.35
		}
	},
	[15] = {
		mod = 'modEngineBlock',
		label = _U('engine_block'),
		parent = 'cosmetics',
		modType = 39,
		items = {
			label = {},
			price = 0.35
		}
	},
	[16] = {
		mod = 'modAirFilter',
		label = _U('air_filter'),
		modType = 40,
		items = {
			label = {},
			price = 0.35
		}
	},
	[17] = {
		mod = 'modStruts',
		label = _U('struts'),
		modType = 41,
		items = {
			label = {},
			price = 0.35
		}
	},
	[18] = {
		mod = 'modArchCover',
		label = _U('arch_cover'),
		modType = 42,
		items = {
			label = {},
			price = 0.35
		}
	},
	[19] = {
		mod = 'modAerials',
		label = _U('aerials'),
		modType = 43,
		items = {
			label = {},
			price = 0.35
		}
	},
	[20] = {
		mod = 'modTrimB',
		label = _U('wings'),
		modType = 44,
		items = {
			label = {},
			price = 0.35
		}
	},
	[21] = {
		mod = 'modTank',
		label = _U('fuel_tank'),
		modType = 45,
		items = {
			label = {},
			price = 0.35
		}
	},
	[22] = {
		mod = 'modWindows',
		label = _U('windows'),
		modType = 46,
		items = {
			label = {},
			price = 0.35
		}
	},
	[23] = {
		mod = 'modLivery',
		label = _U('stickers'),
		modType = 48,
		items = {
			label = {},
			price = 0.35
		}
	},
	[24] = {
		mod = 'modHorns',
		label = _U('horns'),
		modType = 14,
		items = {
			label = {},
			price = 0.35
		}
	}
}

Config.upgrades = {

	[1] = {
		mod = 'modEngine',
		label = _U('engine'),
		modType = 11,
		items = {
			--[[label = {'Stock', 'Level 1', 'Level 2', 'Level 3', 'Level 4'},--]]
			label = {},
			price = { 0, 0.50, 1.00, 1.30, 1.50, 2.00, 2.5, 3.00, 3.50, 4.00, 5.00, 5.50, 6.00, 6.50, 7.00 }
		}
	},
	[2] = {
		mod = 'modTransmission',
		label = _U('transmission'),
		modType = 13,
		items = {
			--[[label = {'Stock', 'Level 1', 'Level 2', 'Level 3', 'Level 4'},--]]
			label = {},
			price = { 0, 0.50, 1.00, 1.30, 1.50, 2.00, 2.5, 3.00, 3.50, 4.00, 5.00, 5.50, 6.00, 6.50, 7.00 }
		}
	},
	[3] = {
		mod = 'modBrakes',
		label = _U('brakes'),
		modType = 12,
		items = {
			--[[label = {'Stock', 'Level 1', 'Level 2', 'Level 3', 'Level 4'},--]]
			label = {},
			price = { 0, 0.50, 1.00, 1.30, 1.50, 2.00, 2.5, 3.00, 3.50, 4.00, 5.00, 5.50, 6.00, 6.50, 7.00 }
		}
	},
	[4] = {
		mod = 'modSuspension',
		label = _U('suspension'),
		modType = 15,
		items = {
			--[[label = {'Stock', 'Level 1', 'Level 2', 'Level 3', 'Level 4', 'Level 5'},--]]
			label = {},
			price = { 0, 0.50, 1.00, 1.30, 1.50, 2.00, 2.5, 3.00, 3.50, 4.00, 5.00, 5.50, 6.00, 6.50, 7.00 }
		}
	},
	[5] = {
		mod = 'modTurbo',
		label = _U('turbo'),
		modType = 18,
		items = {
			--[[label = {'Stock', 'Level 1'},--]]
			label = {},
			price = { 0, 9.70 }
		}
	}
}
