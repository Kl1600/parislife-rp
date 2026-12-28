local _ENV = PRLF2_Env('police') -- PRLF_Core2 : environnement isolé (ryze_police)
Config         = {}
Config.Service = false
Config.Jobs    = {
	["police"] = { -- Mettre lspd
		LabelJob = "Police",

		Service = {
			Position = {
				vector3(440.2607, -990.8856, 22.8414)
			}
		},

		Extra = {
			Position = {
				vector3(482.4677, -955.9625, 22.6501)
			}
		},

		Annonce = {
			["dispo"] = {
				Title = "👮 POLICE 🚔",
				Subtitle = "~r~Annonce Police 🚨",
				Message = "🙋‍♂️ La Police est maintenant disponible ! ✅",
				Char = "CHAR_PN"
			},
			["indispo"] = {
				Title = "👮 POLICE 🚔",
				Subtitle = "~r~Annonce Police 🚨",
				Message =
				"La Police est actuellement indisponible. ❌ \n\n🙋‍♂️ Nous serons de retour dans quelques instants !",
				Char = "CHAR_PN"
			},
			["recrutement"] = {
				Title = "👮 POLICE NATIONALE 🚔",
				Subtitle = "~r~Annonce Police 🚨",
				Message =
				"La Police Nationale recrute ! ✅ \n\n🙋‍♂️ Postulez dès maintenant sous GDOC Discord de la PN ! 🙋‍♂️",
				Char = "CHAR_PN"
			}
		},

		InfoPerso = {
			prise = {
				Title = "👮 POLICE 🚔",
				Subtitle = "~r~Annonce Police 🚨",
				Message = "Agent: ~g~{nom}\n~w~Code: ~g~10-8\n~w~Information: ~g~Prise de service.",
				Char = "CHAR_PN"
			},
			fin = {
				Title = "👮 POLICE 🚔",
				Subtitle = "~r~Annonce Police 🚨",
				Message = "Agent: ~g~{nom}\n~w~Code: ~g~10-10\n~w~Information: ~g~Fin de service.",
				Char = "CHAR_PN"
			},
			pause = {
				Title = "👮 POLICE 🚔",
				Subtitle = "~r~Annonce Police 🚨",
				Message = "Agent: ~g~{nom}\n~w~Code: ~g~10-6\n~w~Information: ~g~Pause de service.",
				Char = "CHAR_PN"
			},
			standby = {
				Title = "👮 POLICE 🚔",
				Subtitle = "~r~Annonce Police 🚨",
				Message = "Agent: ~g~{nom}\n~w~Code: ~g~10-12\n~w~Information: ~g~Standby, en attente de dispatch.",
				Char = "CHAR_PN"
			},
			control = {
				Title = "👮 POLICE 🚔",
				Subtitle = "~r~Annonce Police 🚨",
				Message = "Agent: ~g~{nom}\n~w~Code: ~g~10-48\n~w~Information: ~g~Contrôle routier en cours.",
				Char = "CHAR_PN"
			},
			refus = {
				Title = "👮 POLICE 🚔",
				Subtitle = "~r~Annonce Police 🚨",
				Message =
				"Agent: ~g~{nom}\n~w~Code: ~g~10-30\n~w~Information: ~g~Refus d'obtempérer / Délit de fuite en cours.",
				Char = "CHAR_PN"
			},
			crime = {
				Title = "👮 POLICE 🚔",
				Subtitle = "~r~Annonce Police 🚨",
				Message = "Agent: ~g~{nom}\n~w~Code: ~g~10-31\n~w~Information: ~g~Crime en cours / poursuite en cours.",
				Char = "CHAR_PN"
			}
		},

		renfort = {
			petit = {
				Title = "👮 POLICE 🚔",
				Subtitle = "~r~Informations 🚨",
				Message = "Demande de renfort demandée.\nRéponse: ~g~CODE-2\n~w~Importance: ~g~Légère.",
				Char = "CHAR_PN",
				Color = 2,
				PreSounds = {
					{ name = "Start_Squelch", set = "CB_RADIO_SFX" },
					{ name = "OOB_Start",     set = "GTAO_FM_Events_Soundset" }
				},
				ExtraPreSounds = nil,
				ExtraPostSounds = nil
			},
			petitt = {
				Title = "👮 POLICE 🚔",
				Subtitle = "~r~Informations 🚨",
				Message = "Demande de renfort demandée.\nRéponse: ~g~CODE-2\n~w~Importance: ~g~Légère.",
				Char = "CHAR_PN",
				Color = 47,
				PreSounds = {
					{ name = "Start_Squelch", set = "CB_RADIO_SFX" },
					{ name = "OOB_Start",     set = "GTAO_FM_Events_Soundset" }
				},
				ExtraPreSounds = nil,
				ExtraPostSounds = nil
			},
			importante = {
				Title = "👮 POLICE 🚔",
				Subtitle = "~r~Informations 🚨",
				Message = "Demande de renfort demandée.\nRéponse: ~g~CODE-3\n~w~Importance: ~o~Importante.",
				Char = "CHAR_PN",
				Color = 47,
				PreSounds = {
					{ name = "Start_Squelch", set = "CB_RADIO_SFX" },
					{ name = "OOB_Start",     set = "GTAO_FM_Events_Soundset" }
				},
				ExtraPreSounds = nil,
				ExtraPostSounds = nil
			},
			omgad = {
				Title = "👮 POLICE 🚔",
				Subtitle = "~r~Informations 🚨",
				Message =
				"Demande de renfort demandée.\nRéponse: ~g~CODE-99\n~w~Importance: ~r~URGENTE !\nDANGER IMPORTANT",
				Char = "CHAR_PN",
				Color = 1,
				PreSounds = {
					{ name = "Start_Squelch", set = "CB_RADIO_SFX" },
					{ name = "OOB_Start",     set = "GTAO_FM_Events_Soundset" }
				},
				ExtraPreSounds = {
					{ name = "FocusIn", set = "HintCamSounds" }
				},
				ExtraPostSounds = {
					{ name = "FocusOut", set = "HintCamSounds" }
				}
			},
			omgadd = {
				Title = "👮 POLICE 🚔",
				Subtitle = "~r~Informations 🚨",
				Message = "Demande de renfort demandée.\nRéponse: ~o~Importante.",
				Char = "CHAR_PN",
				Color = 47,
				PreSounds = {
					{ name = "Start_Squelch", set = "CB_RADIO_SFX" },
					{ name = "OOB_Start",     set = "GTAO_FM_Events_Soundset" }
				},
				ExtraPreSounds = nil,
				ExtraPostSounds = nil
			},

			toGN = {
				Title = "👮 POLICE 🚔",
				Subtitle = "~r~Informations 🚨",
				Message = "Demande de renfort demandée par la PN.\nRéponse: ~o~Importante.",
				Char = "CHAR_PN",
				Color = 47,
				PreSounds = {
					{ name = "Start_Squelch", set = "CB_RADIO_SFX" },
					{ name = "OOB_Start",     set = "GTAO_FM_Events_Soundset" }
				},
				ExtraPreSounds = nil,
				ExtraPostSounds = nil
			},

			toPM = {
				Title = "👮 POLICE 🚔",
				Subtitle = "~r~Informations 🚨",
				Message = "Demande de renfort demandée par la PN.\nRéponse: ~o~Importante.",
				Char = "CHAR_PN",
				Color = 47,
				PreSounds = {
					{ name = "Start_Squelch", set = "CB_RADIO_SFX" },
					{ name = "OOB_Start",     set = "GTAO_FM_Events_Soundset" }
				},
				ExtraPreSounds = nil,
				ExtraPostSounds = nil
			},
		},


		blips = {
			Position = vector3(467.4193, -956.1489, 30.2381),
			Sprite = 60,
			Scale = 0.7,
			Colour = 0,
			Name = "Police"
		},

		armurerie = {
			Position = {
				vector3(462.2880, -978.3972, 30.2503)
			},
			Weapons = {
				{
					label = "👮 ~y~Équipements de base",
					grade = { "all" },
					items = {
						{ Items = "WEAPON_FLASHLIGHT", Count = 1 },
						{ Items = "WEAPON_NIGHTSTICK", Count = 1 },
						{ Items = "WEAPON_STUNGUN",    Count = 1 },
					}
				},
				{
					label = "📍 Tablette Assurance",
					grade = { "all" },
					items = {
						{ Items = "police_scanner", Count = 1 }
					}
				},
				{
					label = "👮 Stop Stick",
					grade = { "all" },
					items = {
						{ Items = "stopstick", Count = 1 }
					}
				},
				{
					label = "📢 Megaphone",
					grade = { "all" },
					items = {
						{ Items = "WEAPON_MEGAPHONE", Count = 1 }
					}
				},
				{
					label = "💬 Gazeuse",
					grade = { "all" },
					items = {
						{ Items = "WEAPON_PEPPERSPRAY", Count = 1 }
					}
				},
				{
					label = "💊 Antidote Gazeuse",
					grade = { "all" },
					items = {
						{ Items = "WEAPON_ANTIDOTE", Count = 1 }
					}
				},
				{
					label = "🔍 Jumelles",
					grade = { "all" },
					items = {
						{ Items = "jumelles", Count = 1 }
					}
				},
				{
					label = "🔫 Silencieux",
					grade = { "all" },
					items = {
						{ Items = "at_suppressor_light", Count = 1 }
					}
				},
				{
					label = "🔫 Lampe-Torche",
					grade = { "all" },
					items = {
						{ Items = "at_flashlight", Count = 1 }
					}
				},
				{
					separator = true,
					label = "~s~↓ ~r~SPÉCIALISATIONS ~s~↓"
				},
				-- Catégorie GPX
				{
					label = "→ E-GPX | ~h~Pistolet",
					grade = { "boss", "grade1", "grade2", "grade3", "grade4", "grade5", "grade6", "grade7", "grade8", "grade9", "grade10" },
					items = {
						{ Items = "WEAPON_PISTOL", Count = 1 }
					}
				},
				{
					label = "→ E-GPX | ~h~Munitions de Pistolet x60",
					grade = { "boss", "grade1", "grade2", "grade3", "grade4", "grade5", "grade6", "grade7", "grade8", "grade9", "grade10" },
					items = {
						{ Items = "ammo-9", Count = 60 }
					}
				},
				-- Catégorie Brigadierchef
				{
					label = "→ BrigadierChef | ~h~LG-COUGAR",
					grade = { "boss", "grade4", "grade5", "grade6", "grade7", "grade8", "grade9", "grade10" },
					items = {
						{ Items = "WEAPON_LGCOUGAR", Count = 1 }
					}
				},
				{
					label = "→ BrigadierChef | ~h~Mun. COUGAR-LBD x50",
					grade = { "boss", "grade4", "grade5", "grade6", "grade7", "grade8", "grade9", "grade10" },
					items = {
						{ Items = "cartouche", Count = 50 }
					}
				},
				{
					label = "→ BrigadierChef | ~h~LBD",
					grade = { "boss", "grade4", "grade5", "grade6", "grade7", "grade8", "grade9", "grade10" },
					items = {
						{ Items = "WEAPON_LBD", Count = 1 }
					}
				},
				{
					label = "→ BrigadierChef | ~h~GLIF-4",
					grade = { "boss", "grade4", "grade5", "grade6", "grade7", "grade8", "grade9", "grade10" },
					items = {
						{ Items = "WEAPON_FLASHBANG", Count = 1 }
					}
				},
				{
					label = "→ BrigadierChef | ~h~Grenade Lacrym.",
					grade = { "boss", "grade1", "grade2", "grade5", "grade6", "grade7", "grade8", "grade9", "grade10" },
					items = {
						{ Items = "WEAPON_SMOKEGRENADE", Count = 5 }
					}
				},
				{
					label = "→ BRAV-M/L | ~h~GLOCK17",
					grade = { "boss", "grade1", "grade2", "grade5", "grade6", "grade7", "grade8", "grade9", "grade10" },
					items = {
						{ Items = "WEAPON_COMBATPISTOL", Count = 1 }
					}
				},
				{
					label = "→ Commandant | ~h~G36",
					grade = { "boss" },
					items = {
						{ Items = "WEAPON_SPECIALCARBINE", Count = 1 }
					}
				},
				-- Catégorie Commandant
				{
					label = "→ Commandant | ~h~Mun G36 x60",
					grade = { "boss" },
					items = {
						{ Items = "ammo-rifle", Count = 60 }
					}
				},
			}
		},


		saisie = {
			Position = {
				vector3(454.0334, -1003.4512, 22.8469),
			},
		},

		garage = {
			Menu = {
				vector3(450.9582, -967.6270, 22.8469), 450.9582, -967.6270, 22.8469, 177.0031
			},
			Rentrer = {
				vector3(472.4555, -966.3654, 22.6501),
			},
			Vehicle = {
{
    section = "🚨 Police Secours",
    entries = {
        { label = "PN - Mekane 5",    id = "Parislife_Vhl19", pos = vector4(454.4687, -966.6465, 22.2709, 179.9931) },
        { label = "PN - 5K8 2025",    id = "police1vl97",     pos = vector4(454.4687, -966.6465, 22.2709, 179.9931) },
        { label = "PN - 5K8",         id = "pagottepn",       pos = vector4(454.4687, -966.6465, 22.2709, 179.9931) },
        { label = "PN - Octovio",     id = "taviopn",         pos = vector4(454.4687, -966.6465, 22.2709, 179.9931) },
        { label = "PN - Scynik",      id = "Parislife_Vhl31", pos = vector4(454.4687, -966.6465, 22.2709, 179.9931) },
        { label = "PN - Skodo Elec.", id = "Parislife_Vhl5",  pos = vector4(454.4687, -966.6465, 22.2709, 179.9931) },
        { label = "PN - UberMacht Bana",      id = "RBvc_polm2g87",          pos = vector4(454.4687, -966.6465, 22.2709, 179.9931),
          grade = { "boss", "grade8" } },
        { label = "PN - Bus",         id = "tolpcoach",       pos = vector4(460.5088, -1009.1203, 30.1450, 0.3599) },
    }
},
				{
					section = "👮 BAC75N",
					entries = {
						{ label = "BAC75N - B. 1",                       id = "police1vl90",  pos = vector4(454.4687, -966.6465, 22.2709, 179.9931) },
						{ label = "BAC75N - B. 2",                       id = "DBRS6PD",         pos = vector4(454.4687, -966.6465, 22.2709, 179.9931) },
						{ label = "BAC75N - Shar. 1",                    id = "Parislife_Vhl7",  pos = vector4(454.4687, -966.6465, 22.2709, 179.9931) },
						{ label = "BAC75N - Shar. 2",                    id = "Parislife_Vhl9",  pos = vector4(454.4687, -966.6465, 22.2709, 179.9931) },
						{ label = "BAC75N - Banalisée Trois Cent Huit",  id = "pigottebana",     pos = vector4(454.4687, -966.6465, 22.2709, 179.9931) },
						{ label = "BAC75N - Octavio Banalisé",           id = "taviobana",       pos = vector4(454.4687, -966.6465, 22.2709, 179.9931) },
						{ label = "BAC75N - Cinq Cent SW Banalisé 2024", id = "Parislife_Vhl10", pos = vector4(454.4687, -966.6465, 22.2709, 179.9931) },
						{ label = "BAC75N - Cinq Cent Banalisé 2 2024",  id = "Parislife_Vhl38", pos = vector4(454.4687, -966.6465, 22.2709, 179.9931) },
						{ label = "BAC75N - Cinq Cent 8 BAC",            id = "Parislife_Vhl48", pos = vector4(454.4687, -966.6465, 22.2709, 179.9931) },
						{ label = "BAC75N - Mékane 4 Banalisé",          id = "Parislife_Vhl24", pos = vector4(454.4687, -966.6465, 22.2709, 179.9931) },
						{ label = "BAC75N - Bana 2026",                  id = "DBvc_polgolf8r", pos = vector4(454.4687, -966.6465, 22.2709, 179.9931) },
						---{ label = "BAC75N - Touarog R Banalisé", id = "touareggsprmcmodding", pos = vector4(451.9145, -989.1785, 24.6616, 90.2631) },
					}
				},
				{
					section = "👮 CSI75",
					entries = {
						{ label = "CSI75 - Cinq Cent 8 Bana",         id = "Parislife_Vhl38", pos = vector4(454.4687, -966.6465, 22.2709, 179.9931) },
						{ label = "CSI75 - Cinq Cent SW 8 Bana",      id = "Parislife_Vhl10", pos = vector4(454.4687, -966.6465, 22.2709, 179.9931) },
						{ label = "CSI75 - Mékane 4 Banalisé",        id = "Parislife_Vhl24", pos = vector4(454.4687, -966.6465, 22.2709, 179.9931) },
						----{ label = "CSI75 - Touarog Banalisé", id = "touareggsprmcmodding", pos = vector4(451.9145, -989.1785, 24.6616, 90.2631) },
						{ label = "CSI75 - Octavio Banalisé",         id = "taviobana",       pos = vector4(454.4687, -966.6465, 22.2709, 179.9931) },
						{ label = "CSI75 - Trois Cent Huit Banalisé", id = "pigottebana",     pos = vector4(454.4687, -966.6465, 22.2709, 179.9931) },
						{ label = "CRS/Police - XPert CI",            id = "Parislife_Vhl18", pos = vector4(454.4687, -966.6465, 22.2709, 179.9931) },
						----{ label = "CSI75 - UberMacht X Banalisé", id = "", pos = vector4(451.9145, -989.1785, 24.6616, 90.2631) },
					}
				},
				{
					section = "👮 BST",
					entries = {
						{ label = "BST - Cinq Cent SW 8 Bana", id = "Parislife_Vhl10", pos = vector4(454.4687, -966.6465, 22.2709, 179.9931) },
						{ label = "BST - Mékane 4 Banalisé",   id = "Parislife_Vhl24", pos = vector4(454.4687, -966.6465, 22.2709, 179.9931) },
						{ label = "BST - Cinq Cent 8 Bana",    id = "Parislife_Vhl38", pos = vector4(454.4687, -966.6465, 22.2709, 179.9931) },
						{ label = "BST - Trois Cent 8",        id = "pigottebana",     pos = vector4(454.4687, -966.6465, 22.2709, 179.9931) },
						---{ label = "BST - Touarog Banalisé", id = "touareggsprmcmodding", pos = vector4(451.9145, -989.1785, 24.6616, 90.2631) },
						{ label = "BST - XPert CI",            id = "Parislife_Vhl18", pos = vector4(454.4687, -966.6465, 22.2709, 179.9931) },
						{ label = "BST - Octavio Banalisé",    id = "taviobana",       pos = vector4(454.4687, -966.6465, 22.2709, 179.9931) },
						{ label = "BST - Bana 2026",           id = "DBvc_polgolf8r", pos = vector4(454.4687, -966.6465, 22.2709, 179.9931) },
					}
				},
				{
					section = "👮 Compagnies Républicaines/CRS",
					entries = {
						{ label = "PN/CRS - CRS8",          id = "airhess",         pos = vector4(454.4687, -966.6465, 22.2709, 179.9931) },
						{ label = "PN/CRS - E. 1",          id = "317cr",           pos = vector4(454.4687, -966.6465, 22.2709, 179.9931) },
						{ label = "CRS - 2024",             id = "Parislife_Vhl41", pos = vector4(454.4687, -966.6465, 22.2709, 179.9931) },
						{ label = "CRS/PN - Expert CI/CSI", id = "Parislife_Vhl18", pos = vector4(454.4687, -966.6465, 22.2709, 179.9931) },
						--{ label = "CRS/PN - Expert PMV", id = "expertpmv", pos = vector4(427.3353, -980.3754, 24.8722, 179.8272) },
						--{ label = "CRS/PN - Expert CRS 2", id = "expertcrs2", pos = vector4(427.3353, -980.3754, 24.8722, 179.8272) },
						--{ label = "CRS/PN - Expert CRS", id = "expertcrs", pos = vector4(427.3353, -980.3754, 24.8722, 179.8272) },
						--{ label = "CRS - Ubermacht 1", id = "1250rtcrs1", pos = vector4(427.3353, -980.3754, 24.8722, 179.8272) },
						--{ label = "CRS - Ubermacht 2", id = "1250rtcrs", pos = vector4(427.3353, -980.3754, 24.8722, 179.8272) },
					}
				},
				{
					section = "💥 BRAV-M",
					entries = {
						{ label = "BRAV-M - YM",          id = "Parislife_Vhl46", pos = vector4(454.4687, -966.6465, 22.2709, 179.9931) },
						{ label = "BRAV-M - UberMacht X", id = "Parislife_Vhl32", pos = vector4(454.4687, -966.6465, 22.2709, 179.9931) },
					}
				},
				{
					section = "💥 Brigade Motorisé",
					entries = {
						{ label = "Brigade Motorisé - Ubermacht 1", id = "pppn", pos = vector4(454.4687, -966.6465, 22.2709, 179.9931) },
					}
				},
				{
					section = "🥷 RAID",
					entries = {
						{ label = "RAID - Fourgon Blindé", id = "riot", pos = vector4(460.5088, -1009.1203, 30.1450, 0.3599) },
					}
				},
				{
					section = "🥷 BRI",
					entries = {
						{ label = "BRI - Fourgon Blindé", id = "Parislife_Vhl20", pos = vector4(460.5088, -1009.1203, 30.1450, 0.3599) },
						{ label = "BRI - TITS",           id = "brtit",           pos = vector4(460.5088, -1009.1203, 30.1450, 0.3599) },
						{ label = "BRI - TITS X",         id = "DBpd_escalader",  pos = vector4(460.5088, -1009.1203, 30.1450, 0.3599) },
						{ label = "BRI 4",         id = "DBescaladeprimePD",  pos = vector4(460.5088, -1009.1203, 30.1450, 0.3599) },
						{ label = "BRI 5",         id = "DB21ramtrx",  pos = vector4(460.5088, -1009.1203, 30.1450, 0.3599) },
						{ label = "BRI 6",         id = "DBRS6PD",  pos = vector4(460.5088, -1009.1203, 30.1450, 0.3599) },
					}
				},
			},
		},
	},
	["municipale"] = {
		LabelJob = "Brigade Municipale",

		Service = {
			Position = {
				vector3(67.7813, -394.7303, 48.1043)
			}
		},

		Annonce = {
			["dispo"] = {
				Title = "👮 BRIGADE MUNICIPALE",
				Subtitle = "~r~Annonce Police 🚨",
				Message = "🙋‍♂️ La Brigade Municipale est maintenant disponible ! ✅",
				Char = "CHAR_PM"
			},
			["indispo"] = {
				Title = "👮 BRIGADE MUNICIPALE",
				Subtitle = "~r~Annonce Police 🚨",
				Message =
				"La Brigade Municipale est actuellement indisponible. ❌ \n\n🙋‍♂️ Nous serons de retour dans quelques instants !",
				Char = "CHAR_PM"
			},
			["recrutement"] = {
				Title = "👮 BRIGADE MUNICIPALE",
				Subtitle = "~r~Annonce Police 🚨",
				Message = "La Brigade Municipale recrute ! ✅ \n\n🙋‍♂️ Postulez dès maintenant -> Discord de la PM ! 🙋‍♂️",
				Char = "CHAR_PM"
			}
		},

		InfoPerso = {
			prise = {
				Title = "👮 BRIGADE MUNICIPALE",
				Subtitle = "~r~Annonce Police 🚨",
				Message = "Agent: ~g~{nom}\n\n~w~Information: ~g~Prise de service.",
				Char = "CHAR_PM"
			},
			fin = {
				Title = "👮 BRIGADE MUNICIPALE",
				Subtitle = "~r~Annonce Police 🚨",
				Message = "Agent: ~g~{nom}\n~w~Code: ~g~10-10\n~w~Information: ~g~Fin de service.",
				Char = "CHAR_PM"
			},
			pause = {
				Title = "👮 BRIGADE MUNICIPALE",
				Subtitle = "~r~Annonce Police 🚨",
				Message = "Agent: ~g~{nom}\n~w~Code: ~g~10-6\n~w~Information: ~g~Pause de service.",
				Char = "CHAR_PM"
			},
			standby = {
				Title = "👮 BRIGADE MUNICIPALE",
				Subtitle = "~r~Annonce Police 🚨",
				Message = "Agent: ~g~{nom}\n~w~Code: ~g~10-12\n~w~Information: ~g~Standby, en attente de dispatch.",
				Char = "CHAR_PM"
			},
			control = {
				Title = "👮 BRIGADE MUNICIPALE",
				Subtitle = "~r~Annonce Police 🚨",
				Message = "Agent: ~g~{nom}\n~w~Code: ~g~10-48\n~w~Information: ~g~Contrôle routier en cours.",
				Char = "CHAR_PM"
			},
			refus = {
				Title = "👮 BRIGADE MUNICIPALE",
				Subtitle = "~r~Annonce Police 🚨",
				Message =
				"Agent: ~g~{nom}\n~w~Code: ~g~10-30\n~w~Information: ~g~Refus d'obtempérer / Délit de fuite en cours.",
				Char = "CHAR_PM"
			},
			crime = {
				Title = "👮 BRIGADE MUNICIPALE",
				Subtitle = "~r~Annonce Police 🚨",
				Message = "Agent: ~g~{nom}\n~w~Code: ~g~10-31\n~w~Information: ~g~Crime en cours / poursuite en cours.",
				Char = "CHAR_PM"
			}
		},

		renfort = {
			petit = {
				Title = "INFORMATIONS",
				Subtitle = "~b~P.M 👮",
				Message = "Demande de renfort demandée.\nRéponse: ~g~CODE-2\n~w~Importance: ~g~Légère.",
				Char = "CHAR_PM",
				Color = 2,
				PreSounds = {
					{ name = "Start_Squelch", set = "CB_RADIO_SFX" },
					{ name = "OOB_Start",     set = "GTAO_FM_Events_Soundset" }
				},
				ExtraPreSounds = nil,
				ExtraPostSounds = nil
			},
			petitt = {
				Title = "INFORMATIONS",
				Subtitle = "~b~P.M 👮",
				Message = "Demande de renfort demandée.\nRéponse: ~g~CODE-2\n~w~Importance: ~g~Légère.",
				Char = "CHAR_PM",
				Color = 47,
				PreSounds = {
					{ name = "Start_Squelch", set = "CB_RADIO_SFX" },
					{ name = "OOB_Start",     set = "GTAO_FM_Events_Soundset" }
				},
				ExtraPreSounds = nil,
				ExtraPostSounds = nil
			},
			importante = {
				Title = "INFORMATIONS",
				Subtitle = "~b~P.M 👮",
				Message = "Demande de renfort demandée.\nRéponse: ~g~CODE-3\n~w~Importance: ~o~Importante.",
				Char = "CHAR_PM",
				Color = 47,
				PreSounds = {
					{ name = "Start_Squelch", set = "CB_RADIO_SFX" },
					{ name = "OOB_Start",     set = "GTAO_FM_Events_Soundset" }
				},
				ExtraPreSounds = nil,
				ExtraPostSounds = nil
			},
			omgad = {
				Title = "INFORMATIONS",
				Subtitle = "~b~P.M 👮",
				Message =
				"Demande de renfort demandée.\nRéponse: ~g~CODE-99\n~w~Importance: ~r~URGENTE !\nDANGER IMPORTANT",
				Char = "CHAR_PM",
				Color = 1,
				PreSounds = {
					{ name = "Start_Squelch", set = "CB_RADIO_SFX" },
					{ name = "OOB_Start",     set = "GTAO_FM_Events_Soundset" }
				},
				ExtraPreSounds = {
					{ name = "FocusIn", set = "HintCamSounds" }
				},
				ExtraPostSounds = {
					{ name = "FocusOut", set = "HintCamSounds" }
				}
			},
			omgadd = {
				Title = "INFORMATIONS",
				Subtitle = "~r~P.M 👮",
				Message = "Demande de renfort demandée.\nRéponse: ~o~Importante.",
				Char = "CHAR_PM",
				Color = 47,
				PreSounds = {
					{ name = "Start_Squelch", set = "CB_RADIO_SFX" },
					{ name = "OOB_Start",     set = "GTAO_FM_Events_Soundset" }
				},
				ExtraPreSounds = nil,
				ExtraPostSounds = nil
			},

			toGN = {
				Title = "INFORMATIONS",
				Subtitle = "~r~P.M 👮",
				Message = "Demande de renfort demandée par la PM.\nRéponse: ~o~Importante.",
				Char = "CHAR_PM",
				Color = 47,
				PreSounds = {
					{ name = "Start_Squelch", set = "CB_RADIO_SFX" },
					{ name = "OOB_Start",     set = "GTAO_FM_Events_Soundset" }
				},
				ExtraPreSounds = nil,
				ExtraPostSounds = nil
			},

			toPN = {
				Title = "INFORMATIONS",
				Subtitle = "~r~P.M 👮",
				Message = "Demande de renfort demandée par la PM.\nRéponse: ~o~Importante.",
				Char = "CHAR_PM",
				Color = 47,
				PreSounds = {
					{ name = "Start_Squelch", set = "CB_RADIO_SFX" },
					{ name = "OOB_Start",     set = "GTAO_FM_Events_Soundset" }
				},
				ExtraPreSounds = nil,
				ExtraPostSounds = nil
			},
		},


		blips = {
			Position = vector3(70.5779, -401.1047, 72.0867),
			Sprite = 60,
			Scale = 0.7,
			Colour = 0,
			Name = "Brigade Municipale"
		},

		armurerie = {
			Position = {
				vector3(51.1148, -385.8100, 41.0033)
			},
			Weapons = {
				{
					label = "👮 ~y~Équipements de base",
					grade = { "all" },
					items = {
						{ Items = "WEAPON_FLASHLIGHT", Count = 1 },
						{ Items = "WEAPON_NIGHTSTICK", Count = 1 },
						{ Items = "WEAPON_STUNGUN",    Count = 1 },
					}
				},
				{
					label = "👮 Stop Stick",
					grade = { "all" },
					items = {
						{ Items = "stopstick", Count = 1 }
					}
				},
				{
					label = "📍 Tablette Assurance",
					grade = { "all" },
					items = {
						{ Items = "police_scanner", Count = 1 }
					}
				},
				{
					label = "💬 Gazeuse",
					grade = { "all" },
					items = {
						{ Items = "WEAPON_PEPPERSPRAY", Count = 1 }
					}
				},
				{
					label = "💊 Antidote Gazeuse",
					grade = { "all" },
					items = {
						{ Items = "WEAPON_ANTIDOTE", Count = 1 }
					}
				},
				{
					label = "🔫 Lampe-Torche",
					grade = { "all" },
					items = {
						{ Items = "at_flashlight", Count = 1 }
					}
				},
				{
					label = "🔍 Jumelles",
					grade = { "all" },
					items = {
						{ Items = "jumelles", Count = 1 }
					}
				},
				{
					separator = true,
					label = "~s~↓ ~r~SPÉCIALISATIONS~s~↓"
				},
				{
					label = "> Gardien | ~h~Pistolet",
					grade = { "boss", "gardien", "brigadier", "brigadierchef", "chefservice", "chefservicedeu", "cheff" },
					items = {
						{ Items = "WEAPON_PISTOL", Count = 1 }
					}
				},
				{
					label = "> Gardien | ~h~Mun. Pistolet x50",
					grade = { "boss", "gardien", "brigadier", "brigadierchef", "chefservice", "chefservicedeu", "cheff" },
					items = {
						{ Items = "ammo-9", Count = 50 }
					}
				},
				{
					label = "> Brigadier | ~h~LBD",
					grade = { "boss", "brigadier", "brigadierchef", "chefservice", "chefservicedeu", "cheff" },
					items = {
						{ Items = "WEAPON_LBD", Count = 1 }
					}
				},
				{
					label = "> Brigadier | ~h~Mun. LBD & COUGAR",
					grade = { "boss", "brigadier", "brigadierchef", "chefservice", "chefservicedeu", "cheff" },
					items = {
						{ Items = "cartouche", Count = 30 }
					}
				},
			}
		},


		saisie = {
			Position = {
				vector3(55.1687, -376.8482, 41.0399),
			}, 
		},

		garage = {
			Menu = {
				vector3(73.7986, -408.9155, 41.1575),
			},
			Rentrer = {
				vector3(85.6681, -415.1844, 40.7794),
			},
			Vehicle = {
				{
					section = "🚨 P.M",
					entries = {
						{ label = "PM - 5K8 2025",   id = "police2mc39",  pos = vector4(71.4289, -412.4070, 40.7785, 253.8909) },
						{ label = "PM - Enyoq",      id = "Parislife_Vhl1",  pos = vector4(71.4289, -412.4070, 40.7785, 253.8909) },
						{ label = "PM - Cinq C. SW", id = "Parislife_Vhl23", pos = vector4(71.4289, -412.4070, 40.7785, 253.8909) },
						{ label = "PM - K.",         id = "Parislife_Vhl13", pos = vector4(71.4289, -412.4070, 40.7785, 253.8909) },
						{ label = "PM - K. 2",       id = "Parislife_Vhl15", pos = vector4(71.4289, -412.4070, 40.7785, 253.8909) },
						{ label = "PM - Meg.",       id = "Parislife_Vhl29", pos = vector4(71.4289, -412.4070, 40.7785, 253.8909) },
						{ label = "PM - Tuc.",       id = "Parislife_Vhl16", pos = vector4(71.4289, -412.4070, 40.7785, 253.8909) },
						{ label = "PM - Z.",         id = "Parislife_Vhl14", pos = vector4(71.4289, -412.4070, 40.7785, 253.8909) },
						{ label = "PM - Bana 2026",  id = "DBvc_polgolf8r", pos = vector4(71.4289, -412.4070, 40.7785, 253.8909) },
						{ label = "PM - Motorisé.",  id = "police2mc23", pos = vector4(71.4289, -412.4070, 40.7785, 253.8909) },
						{ label = "PM - Motorisé. II",  id = "police2mc36", pos = vector4(71.4289, -412.4070, 40.7785, 253.8909) },
						{ label = "PM - Ubermacht Bana",  id = "DBpd_mh3", pos = vector4(71.4289, -412.4070, 40.7785, 253.8909) },
					}
				},
			},
		},
	},
	["gn"] = {
		LabelJob = "Gendarmerie",

		Service = {
			Position = {
				vector3(-477.259583, 5981.452148, 34.552654)
			}
		},

		Extra = {
			Position = {
				vector3(-466.5519, 5992.7412, 24.0934)
			}
		},

		Annonce = {
			["dispo"] = {
				Title = "👮 GENDARMERIE",
				Subtitle = "~r~Annonce🚨",
				Message = "🙋‍♂️ La Gendarmerie est maintenant disponible ! ✅",
				Char = "CHAR_GN"
			},
			["indispo"] = {
				Title = "👮 GENDARMERIE",
				Subtitle = "~r~Annonce🚨",
				Message =
				"La Gendarmerie est actuellement indisponible. ❌ \n\n🙋‍♂️ Nous serons de retour dans quelques instants !",
				Char = "CHAR_GN"
			},
			["recrutement"] = {
				Title = "👮 GENDARMERIE",
				Subtitle = "~r~Annonce🚨",
				Message = "La Gendarmerie recrute ! ✅ \n\n🙋‍♂️ Postulez dès maintenant sous GDOC Discord de la GN ! 🙋‍♂️",
				Char = "CHAR_GN"
			}
		},

		InfoPerso = {
			prise = {
				Title = "👮 GENDARMERIE",
				Subtitle = "~r~Annonce🚨",
				Message = "Agent: ~g~{nom}\n~w~Code: ~g~10-8\n~w~Information: ~g~Prise de service.",
				Char = "CHAR_GN"
			},
			fin = {
				Title = "👮 GENDARMERIE",
				Subtitle = "~r~Annonce🚨",
				Message = "Agent: ~g~{nom}\n~w~Code: ~g~10-10\n~w~Information: ~g~Fin de service.",
				Char = "CHAR_GN"
			},
			pause = {
				Title = "👮 GENDARMERIE",
				Subtitle = "~r~Annonce🚨",
				Message = "Agent: ~g~{nom}\n~w~Code: ~g~10-6\n~w~Information: ~g~Pause de service.",
				Char = "CHAR_GN"
			},
			standby = {
				Title = "👮 GENDARMERIE",
				Subtitle = "~r~Annonce🚨",
				Message = "Agent: ~g~{nom}\n~w~Code: ~g~10-12\n~w~Information: ~g~Standby, en attente de dispatch.",
				Char = "CHAR_GN"
			},
			control = {
				Title = "👮 GENDARMERIE",
				Subtitle = "~r~Annonce🚨",
				Message = "Agent: ~g~{nom}\n~w~Code: ~g~10-48\n~w~Information: ~g~Contrôle routier en cours.",
				Char = "CHAR_GN"
			},
			refus = {
				Title = "👮 GENDARMERIE",
				Subtitle = "~r~Annonce🚨",
				Message =
				"Agent: ~g~{nom}\n~w~Code: ~g~10-30\n~w~Information: ~g~Refus d'obtempérer / Délit de fuite en cours.",
				Char = "CHAR_GN"
			},
			crime = {
				Title = "👮 GENDARMERIE",
				Subtitle = "~r~Annonce🚨",
				Message = "Agent: ~g~{nom}\n~w~Code: ~g~10-31\n~w~Information: ~g~Crime en cours / poursuite en cours.",
				Char = "CHAR_GN"
			}
		},

		renfort = {
			petit = {
				Title = "INFORMATIONS",
				Subtitle = "~b~Gendarmerie 👮",
				Message = "Demande de renfort demandée.\nRéponse: ~g~CODE-2\n~w~Importance: ~g~Légère.",
				Char = "CHAR_GN",
				Color = 2,
				PreSounds = {
					{ name = "Start_Squelch", set = "CB_RADIO_SFX" },
					{ name = "OOB_Start",     set = "GTAO_FM_Events_Soundset" }
				},
				ExtraPreSounds = nil,
				ExtraPostSounds = nil
			},
			petitt = {
				Title = "INFORMATIONS",
				Subtitle = "~b~Gendarmerie 👮",
				Message = "Demande de renfort demandée.\nRéponse: ~g~CODE-2\n~w~Importance: ~g~Légère.",
				Char = "CHAR_GN",
				Color = 47,
				PreSounds = {
					{ name = "Start_Squelch", set = "CB_RADIO_SFX" },
					{ name = "OOB_Start",     set = "GTAO_FM_Events_Soundset" }
				},
				ExtraPreSounds = nil,
				ExtraPostSounds = nil
			},
			importante = {
				Title = "INFORMATIONS",
				Subtitle = "~b~Gendarmerie 👮",
				Message = "Demande de renfort demandée.\nRéponse: ~g~CODE-3\n~w~Importance: ~o~Importante.",
				Char = "CHAR_GN",
				Color = 47,
				PreSounds = {
					{ name = "Start_Squelch", set = "CB_RADIO_SFX" },
					{ name = "OOB_Start",     set = "GTAO_FM_Events_Soundset" }
				},
				ExtraPreSounds = nil,
				ExtraPostSounds = nil
			},
			omgad = {
				Title = "INFORMATIONS",
				Subtitle = "~b~Gendarmerie 👮",
				Message =
				"Demande de renfort demandée.\nRéponse: ~g~CODE-99\n~w~Importance: ~r~URGENTE !\nDANGER IMPORTANT",
				Char = "CHAR_GN",
				Color = 1,
				PreSounds = {
					{ name = "Start_Squelch", set = "CB_RADIO_SFX" },
					{ name = "OOB_Start",     set = "GTAO_FM_Events_Soundset" }
				},
				ExtraPreSounds = {
					{ name = "FocusIn", set = "HintCamSounds" }
				},
				ExtraPostSounds = {
					{ name = "FocusOut", set = "HintCamSounds" }
				}
			},
			omgadd = {
				Title = "INFORMATIONS",
				Subtitle = "~r~Gendarmerie 👮",
				Message = "Demande de renfort demandée.\nRéponse: ~o~Importante.",
				Char = "CHAR_GN",
				Color = 47,
				PreSounds = {
					{ name = "Start_Squelch", set = "CB_RADIO_SFX" },
					{ name = "OOB_Start",     set = "GTAO_FM_Events_Soundset" }
				},
				ExtraPreSounds = nil,
				ExtraPostSounds = nil
			},

			toPN = {
				Title = "INFORMATIONS",
				Subtitle = "~r~Gendarmerie 👮",
				Message = "Demande de renfort demandée par la Gendarmerie.\nRéponse: ~o~Importante.",
				Char = "CHAR_GN",
				Color = 47,
				PreSounds = {
					{ name = "Start_Squelch", set = "CB_RADIO_SFX" },
					{ name = "OOB_Start",     set = "GTAO_FM_Events_Soundset" }
				},
				ExtraPreSounds = nil,
				ExtraPostSounds = nil
			},

			toPM = {
				Title = "INFORMATIONS",
				Subtitle = "~r~Gendarmerie 👮",
				Message = "Demande de renfort demandée par la Gendarmerie.\nRéponse: ~o~Importante.",
				Char = "CHAR_GN",
				Color = 47,
				PreSounds = {
					{ name = "Start_Squelch", set = "CB_RADIO_SFX" },
					{ name = "OOB_Start",     set = "GTAO_FM_Events_Soundset" }
				},
				ExtraPreSounds = nil,
				ExtraPostSounds = nil
			},
		},


		blips = {
			Position = vector3(-458.227844, 6002.604004, 34.294220),
			Sprite = 137,
			Scale = 0.7,
			Colour = 4,
			Name = "Gendarmerie"
		},

		armurerie = {
			Position = {
				vector3(-469.738831, 5984.704102, 34.552692)
			},
			Weapons = {
				{
					label = "👮 ~y~Équipements de base",
					grade = { "all" },
					items = {
						{ Items = "WEAPON_FLASHLIGHT", Count = 1 },
						{ Items = "WEAPON_NIGHTSTICK", Count = 1 },
						{ Items = "WEAPON_STUNGUN",    Count = 1 },
					}
				},
				{
					label = "📍 Tablette Assurance",
					grade = { "all" },
					items = {
						{ Items = "police_scanner", Count = 1 }
					}
				},
				{
					label = "👮 Stop Stick",
					grade = { "all" },
					items = {
						{ Items = "stopstick", Count = 1 }
					}
				},
				{
					label = "📢 Megaphone",
					grade = { "all" },
					items = {
						{ Items = "WEAPON_MEGAPHONE", Count = 1 }
					}
				},
				{
					label = "💬 Gazeuse",
					grade = { "all" },
					items = {
						{ Items = "WEAPON_PEPPERSPRAY", Count = 1 }
					}
				},
				{
					label = "💊 Antidote Gazeuse",
					grade = { "all" },
					items = {
						{ Items = "WEAPON_ANTIDOTE", Count = 1 }
					}
				},
				{
					label = "🔍 Jumelles",
					grade = { "all" },
					items = {
						{ Items = "jumelles", Count = 1 }
					}
				},
				{
					label = "🔫 Silencieux",
					grade = { "all" },
					items = {
						{ Items = "at_suppressor_light", Count = 1 }
					}
				},
				{
					label = "🔫 Lampe-Torche",
					grade = { "all" },
					items = {
						{ Items = "at_flashlight", Count = 1 }
					}
				},
				{
					separator = true,
					label = "~s~↓ ~r~SPÉCIALISATIONS ~s~↓"
				},
				{
					label = "> Brigadier | ~h~Pistolet",
					grade = { "boss", "brigadier", "brigadierchef", "marechal", "gendarmecontrat", "gendarmecarriere", "marechallogis", "adjudant", "adjudantchef", "major", "aspirant", "eleveoffi", "souslieut", "lieutenant", "capitaine", "commandant", "lieutco", "genbri", "gendivi", "gencorp" },
					items = {
						{ Items = "WEAPON_COMBATPISTOL", Count = 1 }
					}
				},
				{
					label = "> Brigadier | ~h~Mun. Pistolet x50",
					grade = { "boss", "brigadier", "brigadierchef", "marechal", "gendarmecontrat", "gendarmecarriere", "marechallogis", "adjudant", "adjudantchef", "major", "aspirant", "eleveoffi", "souslieut", "lieutenant", "capitaine", "commandant", "lieutco", "genbri", "gendivi", "gencorp" },
					items = {
						{ Items = "ammo-9", Count = 50 }
					}
				},
				{
					label = "> BrigadierChef | ~h~LBD",
					grade = { "boss", "brigadierchef", "marechal", "gendarmecontrat", "gendarmecarriere", "marechallogis", "adjudant", "adjudantchef", "major", "aspirant", "eleveoffi", "souslieut", "lieutenant", "capitaine", "commandant", "lieutco", "genbri", "gendivi", "gencorp" },
					items = {
						{ Items = "WEAPON_LBD", Count = 1 }
					}
				},
				{
					label = "> BrigadierChef | ~h~Mun. LBD-COUGARx50",
					grade = { "boss", "brigadierchef", "marechal", "gendarmecontrat", "gendarmecarriere", "marechallogis", "adjudant", "adjudantchef", "major", "aspirant", "eleveoffi", "souslieut", "lieutenant", "capitaine", "commandant", "lieutco", "genbri", "gendivi", "gencorp" },
					items = {
						{ Items = "cartouche", Count = 50 }
					}
				},
				{
					label = "> Sous-Lieut | ~h~LG-COUGAR",
					grade = { "boss", "souslieut", "lieutenant", "capitaine", "commandant", "lieutco", "genbri", "gendivi", "gencorp" },
					items = {
						{ Items = "WEAPON_LGCOUGAR", Count = 1 }
					}
				},
				{
					label = "> Sous-Lieut | ~h~GLIF4",
					grade = { "boss", "commandant", "lieutco", "genbri", "gendivi", "gencorp" },
					items = {
						{ Items = "WEAPON_FLASHBANG", Count = 1 }
					}
				},
				{
					label = "> Commandant | ~h~G36",
					grade = { "boss", "commandant", "lieutco", "genbri", "gendivi", "gencorp" },
					items = {
						{ Items = "WEAPON_SPECIALCARBINE", Count = 1 }
					}
				},
				{
					label = "> Commandant | ~h~Mun. G36 x50",
					grade = { "boss", "commandant", "lieutco", "genbri", "gendivi", "gencorp" },
					items = {
						{ Items = "ammo-rifle", Count = 50 }
					}
				},
			}
		},


		saisie = {
			Position = {
				vector3(-457.642242, 5981.029785, 34.552685),
			},
		},

		garage = {
			Menu = {
				vector3(-462.855988, 5979.100098, 24.180243),
			},
			Rentrer = {
				vector3(-481.116028, 5987.795410, 24.093456),
			},
			Vehicle = {
				{
					section = "~r~🚨 DEPARTEMENTALE",
					entries = {
						{ label = "Gendarmerie - P.",              id = "pagottegn",       pos = vector4(-479.5817, 5966.4360, 23.8852, 314.6718) },
						{ label = "Gendarmerie - M.",              id = "Parislife_Vhl8",  pos = vector4(-479.5817, 5966.4360, 23.8852, 314.6718) },
						{ label = "Gendarmerie - KD.",             id = "Parislife_Vhl2",  pos = vector4(-479.5817, 5966.4360, 23.8852, 314.6718) },
						{ label = "Gendarmerie - SC.",             id = "Parislife_Vhl21", pos = vector4(-479.5817, 5966.4360, 23.8852, 314.6718) },
						{ label = "Gendarmerie - EX.",             id = "Parislife_Vhl33", pos = vector4(-479.5817, 5966.4360, 23.8852, 314.6718) },
						---{ label = "Gendarmerie - Ex. 2", id = "pe12", pos = vector4(-479.5817, 5966.4360, 23.8852, 314.6718) },
						---{ label = "Gendarmerie - K. 2", id = "rkangoo10_gn", pos = vector4(-479.5817, 5966.4360, 23.8852, 314.6718) },
						---{ label = "Gendarmerie - R. Maintien", id = "rmaster317_gm", pos = vector4(-479.5817, 5966.4360, 23.8852, 314.6718) },
						{ label = "Gendarmerie - Bus Recrutement", id = "pbus",            pos = vector4(-449.0620, 6016.5542, 32.9949, 315.0497) },
					}

				},
				{
					section = "~r~👮 MOBILE",
					entries = {
						{ label = "Gendarmerie - GN. MOB.", id = "idaily_gn",       pos = vector4(-447.8073, 6012.7104, 31.1649, 315.2668) },
						{ label = "Gendarmerie - VBRG",     id = "ggvb",            pos = vector4(-447.8073, 6012.7104, 31.1649, 315.2668) },
						{ label = "Gendarmerie - CENTAURE", id = "gendmc18", pos = vector4(-447.8073, 6012.7104, 31.1649, 315.2668) },
					}
				},
				{
					section = "~r~🏍️ EDSR",
					entries = {
						{ label = "Alp GN", id = "alpp",            pos = vector4(-479.5817, 5966.4360, 23.8852, 314.6718) },
						{ label = "AirHess GN", id = "ACTRPavant",            pos = vector4(-479.5817, 5966.4360, 23.8852, 314.6718) },
						{ label = "UberMacht 1",    id = "Parislife_Vhl40", pos = vector4(-479.5817, 5966.4360, 23.8852, 314.6718) },
						{ label = "UberMacht 2 GN", id = "ppgn",            pos = vector4(-479.5817, 5966.4360, 23.8852, 314.6718) },
					}
				},
				{
					section = "~r~🥷 PSIG",
					entries = {
						{ label = "P. PSIG",    id = "Parislife_Vhl11", pos = vector4(-479.5817, 5966.4360, 23.8852, 314.6718) },
						{ label = "E. PSIG",    id = "Parislife_Vhl12", pos = vector4(-479.5817, 5966.4360, 23.8852, 314.6718) },
						{ label = "S. PSIG",    id = "Parislife_Vhl4",  pos = vector4(-479.5817, 5966.4360, 23.8852, 314.6718) },
						{ label = "PSIG - 5C",  id = "Parislife_Vhl45", pos = vector4(-479.5817, 5966.4360, 23.8852, 314.6718) },
						----{ label = "Bana. K PSIG", id = "Parislife_Vhl49", pos = vector4(-479.5817, 5966.4360, 23.8852, 314.6718) },
						{ label = "Bana. PSIG", id = "Parislife_Vhl39", pos = vector4(-479.5817, 5966.4360, 23.8852, 314.6718) },
					}
				},
				{
					section = "~r~🥷 GIGN",
					entries = {
						{ label = "Bana. GIGN", id = "Parislife_Vhl35", pos = vector4(-479.5817, 5966.4360, 23.8852, 314.6718) },
						{ label = "200GIG",     id = "200gig",          pos = vector4(-447.8073, 6012.7104, 31.1649, 315.2668) },
						---{ label = "LOHR", id = "lohrpc", pos = vector4(-447.8073, 6012.7104, 31.1649, 315.2668) },
						---{ label = "Sherpa", id = "sherpagign", pos = vector4(-447.8073, 6012.7104, 31.1649, 315.2668) },
					}
				},
			},
		},
	},
	["douane"] = {
		LabelJob = "Douane",

		Service = {
			Position = {
				vector3(1544.068481, 834.779480, 78.127533)
			}
		},

		Annonce = {
			["dispo"] = {
				Title = "DOUANE 🚔",
				Subtitle = "~r~Annonce Douane 🚨",
				Message = "🙋‍♂️ La Douane est maintenant disponible ! ✅",
				Char = "CHAR_DOUANE"
			},
			["indispo"] = {
				Title = "DOUANE 🚔",
				Subtitle = "~r~Annonce Douane 🚨",
				Message =
				"La Douane est actuellement indisponible. ❌ \n\n🙋‍♂️ Nous serons de retour dans quelques instants !",
				Char = "CHAR_DOUANE"
			},
			["recrutement"] = {
				Title = "DOUANE 🚔",
				Subtitle = "~r~Annonce Douane 🚨",
				Message = "La Douane recrute ! ✅ \n\n🙋‍♂️ Postulez dès maintenant sous GDOC Radio D. Douane ! 🙋‍♂️",
				Char = "CHAR_DOUANE"
			}
		},

		InfoPerso = {
			prise = {
				Title = "DOUANE 🚔",
				Subtitle = "~r~Annonce Douane 🚨",
				Message = "Agent: ~g~{nom}\n~w~Code: ~g~10-8\n~w~Information: ~g~Prise de service.",
				Char = "CHAR_DOUANE"
			},
			fin = {
				Title = "DOUANE 🚔",
				Subtitle = "~r~Annonce Douane 🚨",
				Message = "Agent: ~g~{nom}\n~w~Code: ~g~10-10\n~w~Information: ~g~Fin de service.",
				Char = "CHAR_DOUANE"
			},
			pause = {
				Title = "DOUANE 🚔",
				Subtitle = "~r~Annonce Douane 🚨",
				Message = "Agent: ~g~{nom}\n~w~Code: ~g~10-6\n~w~Information: ~g~Pause de service.",
				Char = "CHAR_DOUANE"
			},
			standby = {
				Title = "DOUANE 🚔",
				Subtitle = "~r~Annonce Douane 🚨",
				Message = "Agent: ~g~{nom}\n~w~Code: ~g~10-12\n~w~Information: ~g~Standby, en attente de dispatch.",
				Char = "CHAR_DOUANE"
			},
			control = {
				Title = "DOUANE 🚔",
				Subtitle = "~r~Annonce Douane 🚨",
				Message = "Agent: ~g~{nom}\n~w~Code: ~g~10-48\n~w~Information: ~g~Contrôle routier en cours.",
				Char = "CHAR_DOUANE"
			},
			refus = {
				Title = "DOUANE 🚔",
				Subtitle = "~r~Annonce Douane 🚨",
				Message =
				"Agent: ~g~{nom}\n~w~Code: ~g~10-30\n~w~Information: ~g~Refus d'obtempérer / Délit de fuite en cours.",
				Char = "CHAR_DOUANE"
			},
			crime = {
				Title = "DOUANE 🚔",
				Subtitle = "~r~Annonce Douane 🚨",
				Message = "Agent: ~g~{nom}\n~w~Code: ~g~10-31\n~w~Information: ~g~Crime en cours / poursuite en cours.",
				Char = "CHAR_DOUANE"
			}
		},

		renfort = {
			petit = {
				Title = "INFORMATIONS",
				Subtitle = "~b~Police Nationale 👮",
				Message = "Demande de renfort demandée.\nRéponse: ~g~CODE-2\n~w~Importance: ~g~Légère.",
				Char = "CHAR_PN",
				Color = 2,
				PreSounds = {
					{ name = "Start_Squelch", set = "CB_RADIO_SFX" },
					{ name = "OOB_Start",     set = "GTAO_FM_Events_Soundset" }
				},
				ExtraPreSounds = nil,
				ExtraPostSounds = nil
			},
			petitt = {
				Title = "INFORMATIONS",
				Subtitle = "~b~Police Nationale 👮",
				Message = "Demande de renfort demandée.\nRéponse: ~g~CODE-2\n~w~Importance: ~g~Légère.",
				Char = "CHAR_PN",
				Color = 47,
				PreSounds = {
					{ name = "Start_Squelch", set = "CB_RADIO_SFX" },
					{ name = "OOB_Start",     set = "GTAO_FM_Events_Soundset" }
				},
				ExtraPreSounds = nil,
				ExtraPostSounds = nil
			},
			importante = {
				Title = "INFORMATIONS",
				Subtitle = "~b~Police Nationale 👮",
				Message = "Demande de renfort demandée.\nRéponse: ~g~CODE-3\n~w~Importance: ~o~Importante.",
				Char = "CHAR_PN",
				Color = 47,
				PreSounds = {
					{ name = "Start_Squelch", set = "CB_RADIO_SFX" },
					{ name = "OOB_Start",     set = "GTAO_FM_Events_Soundset" }
				},
				ExtraPreSounds = nil,
				ExtraPostSounds = nil
			},
			omgad = {
				Title = "INFORMATIONS",
				Subtitle = "~b~Police Nationale 👮",
				Message =
				"Demande de renfort demandée.\nRéponse: ~g~CODE-99\n~w~Importance: ~r~URGENTE !\nDANGER IMPORTANT",
				Char = "CHAR_PN",
				Color = 1,
				PreSounds = {
					{ name = "Start_Squelch", set = "CB_RADIO_SFX" },
					{ name = "OOB_Start",     set = "GTAO_FM_Events_Soundset" }
				},
				ExtraPreSounds = {
					{ name = "FocusIn", set = "HintCamSounds" }
				},
				ExtraPostSounds = {
					{ name = "FocusOut", set = "HintCamSounds" }
				}
			},
			omgadd = {
				Title = "INFORMATIONS",
				Subtitle = "~r~Police Nationale 👮",
				Message = "Demande de renfort demandée.\nRéponse: ~o~Importante.",
				Char = "CHAR_PN",
				Color = 47,
				PreSounds = {
					{ name = "Start_Squelch", set = "CB_RADIO_SFX" },
					{ name = "OOB_Start",     set = "GTAO_FM_Events_Soundset" }
				},
				ExtraPreSounds = nil,
				ExtraPostSounds = nil
			},

			toGN = {
				Title = "INFORMATIONS",
				Subtitle = "~r~Police Nationale 👮",
				Message = "Demande de renfort demandée par la police nationale.\nRéponse: ~o~Importante.",
				Char = "CHAR_PN",
				Color = 47,
				PreSounds = {
					{ name = "Start_Squelch", set = "CB_RADIO_SFX" },
					{ name = "OOB_Start",     set = "GTAO_FM_Events_Soundset" }
				},
				ExtraPreSounds = nil,
				ExtraPostSounds = nil
			},

			toPM = {
				Title = "INFORMATIONS",
				Subtitle = "~r~Police Nationale 👮",
				Message = "Demande de renfort demandée par la Police nationale.\nRéponse: ~o~Importante.",
				Char = "CHAR_PN",
				Color = 47,
				PreSounds = {
					{ name = "Start_Squelch", set = "CB_RADIO_SFX" },
					{ name = "OOB_Start",     set = "GTAO_FM_Events_Soundset" }
				},
				ExtraPreSounds = nil,
				ExtraPostSounds = nil
			},
		},


		blips = {
			Position = vector3(1529.692017, 783.528137, 77.438934),
			Sprite = 426,
			Scale = 0.7,
			Colour = 3,
			Name = "Douane"
		},

		armurerie = {
			Position = {
				vector3(1565.991699, 832.533813, 78.127548)
			},
			Weapons = {
				{
					label = "👮 ~y~Équipements de base",
					grade = { "all" },
					items = {
						{ Items = "WEAPON_FLASHLIGHT", Count = 1 },
						{ Items = "WEAPON_NIGHTSTICK", Count = 1 },
						{ Items = "WEAPON_STUNGUN",    Count = 1 },
					}
				},
				{
					label = "👮 Stop Stick",
					grade = { "all" },
					items = {
						{ Items = "stopstick", Count = 1 }
					}
				},
				{
					label = "📍 Tablette Assurance",
					grade = { "all" },
					items = {
						{ Items = "police_scanner", Count = 1 }
					}
				},
				{
					label = "📢 Megaphone",
					grade = { "all" },
					items = {
						{ Items = "WEAPON_MEGAPHONE", Count = 1 }
					}
				},
				{
					label = "🔍 Jumelles",
					grade = { "all" },
					items = {
						{ Items = "jumelles", Count = 1 }
					}
				},
				{
					label = "🔫 Lampe-Torche",
					grade = { "all" },
					items = {
						{ Items = "at_flashlight", Count = 1 }
					}
				},
				{
					separator = true,
					label = "~s~↓ ~r~SPÉCIALISATIONS ~s~↓"
				},
				-- Catégorie GPX
				{
					label = "→ Douanier | ~h~Pistolet",
					grade = { "all" },
					items = {
						{ Items = "WEAPON_PISTOL", Count = 1 }
					}
				},
				{
					label = "→ Douanier | ~h~Munitions de Pistolet x60",
					grade = { "all" },
					items = {
						{ Items = "ammo-9", Count = 60 }
					}
				},
			}
		},

		saisie = {
			Position = {
				vector3(1550.372559, 822.033813, 78.127548),
			},
		},

		garage = {
			Menu = {
				vector3(1536.497437, 823.283203, 77.451447),
			},
			Rentrer = {
				vector3(1541.5132, 819.6769, 77.1478),
			},
			Vehicle = {
				{
					section = "🚨 Douane",
					entries = {
						{ label = "Douane - X D1",                id = "douanemc4", pos = vector4(1541.5132, 819.6769, 77.1478, 151.2567) },
						{ label = "Douane - X D2",                id = "douanemc18", pos = vector4(1541.5132, 819.6769, 77.1478, 151.2567) },
						{ label = "Douane - D1",                  id = "debadge21gtedouane", pos = vector4(1541.5132, 819.6769, 77.1478, 151.2567) },
						{ label = "Douane - D2",                  id = "debadge21gtedouane2", pos = vector4(1541.5132, 819.6769, 77.1478, 151.2567) },
						{ label = "Douane - Moto",                id = "douanemc2", pos = vector4(1541.5132, 819.6769, 77.1478, 151.2567) },
						{ label = "Douane - D3",                  id = "douaneparis", pos = vector4(1541.5132, 819.6769, 77.1478, 151.2567) },
						{ label = "Douane - D2 Renforcé Barrage", id = "terbyte",     pos = vector4(1546.6693, 806.9802, 77.5236, 62.1097) },
					}
				},
			},
		},
	},
}

-- =====================================================================
--  NOTIFICATIONS — style « Parislife RP » de dNotif
--  Codes couleur gardés : ~g~ vert, ~r~ rouge, ~b~ bleu, ~o~ orange, ~y~ jaune, ~s~ blanc
-- =====================================================================
PoliceNotifTime = 5000
PoliceNotifSubtitle = "Général"

-- Logo dNotif (dossier dNotif/WebApp/wNotif/dist) pour chaque icône GTA des annonces
PoliceNotifLogos = {
    CHAR_PN     = "Char_pn.png",
    CHAR_PM     = "Char_PM.png",
    CHAR_GN     = "Char_gn.png",
    CHAR_DOUANE = "Char_douane.png",
}

-- Titre / sous-titre : texte simple (sans codes couleur)
local function PoliceCleanLabel(text)
    if text == nil then return nil end
    text = tostring(text):gsub("~[%a]~", ""):gsub("^%s+", ""):gsub("%s+$", "")
    if text == "" then return nil end
    return text
end

if IsDuplicityVersion() then
    -- Serveur : notif à un joueur (ou -1 pour tout le monde)
    function PoliceNotifyPlayer(target, msg, subtitle, time)
        TriggerClientEvent("dNotif:SendBrandNotif", target, tostring(msg or ""),
            time or PoliceNotifTime, PoliceCleanLabel(subtitle) or PoliceNotifSubtitle)
    end
else
    -- Client : notif simple
    function PoliceNotify(msg, subtitle, time, title, logo)
        msg = tostring(msg or "")
        if GetResourceState("dNotif") == "started" then
            exports["dNotif"]:SendBrandNotif(msg, time or PoliceNotifTime,
                PoliceCleanLabel(subtitle) or PoliceNotifSubtitle, PoliceCleanLabel(title), logo)
        elseif ESX then
            ESX.ShowNotification(msg)
        end
    end

    -- Client : annonce (titre, sous-titre et logo du service)
    function PoliceNotifyAdvanced(title, subtitle, msg, char, time)
        PoliceNotify(msg, subtitle, time or 8000, title, PoliceNotifLogos[char])
    end
end

PRLF2_Done('police') -- PRLF_Core2 : fichier chargé jusqu'au bout
