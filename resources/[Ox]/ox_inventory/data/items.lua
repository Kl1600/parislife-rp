return {

	['black_money'] = {
		label = 'Argent Sale',
	},

	['money'] = {
		label = 'Argent',
	},


	-------------Cloth----------------
	['outfit_cloth'] = {
		label = 'Tenue',
		weight = 100,
		stack = false,
		close = false,
	},
	['cloth_torso'] = {
		label = 'Veste',
		weight = 0,
		stack = false,
		close = false,
	},
	['cloth_tshirt'] = {
		label = 'T-Shirt',
		weight = 0,
		stack = false,
		close = false,
	},
	['cloth_arms'] = {
		label = 'Bras',
		weight = 0,
		stack = false,
		close = false,
	},
	['cloth_pants'] = {
		label = 'Pantalon',
		weight = 0,
		stack = false,
		close = false,
	},
	['cloth_shoes'] = {
		label = 'Chaussures',
		weight = 0,
		stack = false,
		close = false,
	},
	['cloth_decals'] = {
		label = 'Calques',
		weight = 0,
		stack = false,
		close = false,
	},
	['cloth_ears'] = {
		label = "Boucle d'Oreilles",
		weight = 0,
		stack = false,
		close = false,
	},
	['cloth_mask'] = {
		label = 'Masque',
		weight = 0,
		stack = false,
		close = false,
	},
	['cloth_bproof'] = {
		label = 'Gilet Par Balle',
		weight = 0,
		stack = false,
		close = false,
	},
	['cloth_chain'] = {
		label = 'Collier',
		weight = 0,
		stack = false,
		close = false,
	},
	['cloth_bags'] = {
		label = 'Sac',
		weight = 0,
		stack = false,
		close = false,
	},
	['cloth_glasses'] = {
		label = 'Lunettes',
		weight = 0,
		stack = false,
		close = false,
	},
	['cloth_watches'] = {
		label = 'Montre',
		weight = 0,
		stack = false,
		close = false,
	},
	['cloth_bracelets'] = {
		label = 'Bracelet',
		weight = 0,
		stack = false,
		close = false,
	},
	['cloth_helmet'] = {
		label = 'Chapeaux',
		weight = 0,
		stack = false,
		close = false,
	},

	-----------------------------------

	['medikit'] = { -- Make sure not already a medikit
		label = 'Medikit',
		weight = 165,
		stack = true,
		close = true,
	},

	['medbag'] = {
		label = 'Sac médical',
		weight = 165,
		stack = false,
		close = true,
	},

	['tweezers'] = {
		label = 'Pince à épiler',
		weight = 2,
		stack = true,
		close = true,
	},

	['binoculars'] = {
		label = 'Jumelles',
		weight = 1000,
		stack = true,
		close = true,
	},

	['suturekit'] = {
		label = 'Kit de sutures',
		weight = 15,
		stack = true,
		close = true,
	},

	['burncream'] = {
		label = 'Crème brûlures',
		weight = 19,
		stack = true,
		close = true,
	},

	['defib'] = {
		label = 'Défibrillateur',
		weight = 225,
		stack = false,
		close = true,
	},

	['crutch'] = {
		label = 'Béquille',
		weight = 165,
		stack = false,
		close = true,
	},

	['wheelchair'] = {
		label = 'Fauteuil roulant',
		weight = 540,
		stack = false,
		close = true,
	},

	['notepad'] = {
		label = 'Bloc-Notes',
		weight = 1000,
		stack = false,
		close = true,
		description = 'Un cahier dans lequel vous pouvez écrire des notes et donner les pages à quelqu\'un d\'autre',
		client = {
			image = 'notepad.png',
		},
		server = {
			export = 'sh-notepad.notepadUsed',
		},
	},

	['notepadpage'] = {
		label = 'Page du Bloc-Notes',
		weight = 1000,
		stack = false,
		close = true,
		description = 'Une page arrachée du carnet de quelqu\'un',
		client = {
			image = 'notepadpage.png',
		},
		server = {
			export = 'sh-notepad.pageUsed',
		},
	},

	['sedative'] = {
		label = 'Sédatif',
		weight = 15,
		stack = true,
		close = true,
	},

	['basketball_hoop'] = {
		label = 'Basketball Hoop',
		weight = 250,
		close = true,
		consume = 0,
		client = {},
		server = {
			export = 'rcore_basketball.basketball_hoop',
		},
	},

	['morphine30'] = {
		label = 'Morphine 30MG',
		weight = 2,
		stack = true,
		close = true,
	},

	['morphine15'] = {
		label = 'Morphine 15MG',
		weight = 2,
		stack = true,
		close = true,
	},

	['perc30'] = {
		label = 'Percocet 30MG',
		weight = 2,
		stack = true,
		close = true,
	},

	['perc10'] = {
		label = 'Percocet 10MG',
		weight = 2,
		stack = true,
		close = true,
	},

	['perc5'] = {
		label = 'Percocet 5MG',
		weight = 2,
		stack = true,
		close = true,
	},

	-- Other
	['vu_ticket'] = {
		label = 'Ticket - Vanilla Unicorn',
		weight = 1,
		stack = true,
		close = true,
		description = 'Vanilla unicorn ticket.'
	},

	['vu_cleansponge'] = {
		label = 'Clean Sponge',
		weight = 1,
		stack = true,
		close = true,
		description = 'Clean sponge which is ready for some cleaning!'
	},

	['vu_dirtysponge'] = {
		label = 'Dirty Sponge',
		weight = 1,
		stack = true,
		close = true,
		description = 'Dirty sponge which needs to be cleaned!'
	},

	['vu_redwoodcigpack'] = {
		label = 'Redwood Cigarette Pack',
		weight = 1,
		stack = true,
		close = true,
		description = 'A pack of premium Redwood cigarettes, the favorite brand of Vinewood elites.'
	},

	['vu_redwoodcigsingle'] = {
		label = 'Redwood Cigarette',
		weight = 1,
		stack = true,
		close = true,
		description = 'A single Redwood cigarette, smooth and satisfying.'
	},

	['vu_estanciacigpack'] = {
		label = 'Estancia Cigarette Pack',
		weight = 1,
		stack = true,
		close = true,
		description = 'A pack of Estancia cigarettes, known for their bold and rich flavor.'
	},

	['vu_estanciacigsingle'] = {
		label = 'Estancia Cigarette',
		weight = 1,
		stack = true,
		close = true,
		description = 'A single Estancia cigarette, a strong hit for those who crave intensity.'
	},

	['ticket_bronze'] = {
		label = 'Ticket Bronze',
		weight = 1000,
		stack = true,
		close = true,
		description = 'Un ticket à gratter de niveau Bronze. Tentez votre chance pour gagner des récompenses !',
	},

	['ticket_argent'] = {
		label = 'Ticket Argent',
		weight = 1000,
		stack = true,
		close = true,
		description = 'Un ticket à gratter de niveau Argent. De meilleures récompenses vous attendent !',
	},

	['ticket_or'] = {
		label = 'Ticket Or',
		weight = 1000,
		stack = true,
		close = true,
		description = 'Un ticket à gratter de niveau Or. Gros gains possibles !',
	},

	['ticket_diamant'] = {
		label = 'Ticket Diamant',
		weight = 1000,
		stack = true,
		close = true,
		description = 'Un ticket à gratter de niveau Diamant. Le jackpot vous attend !',
	},

	['vu_sugar'] = {
		label = 'Sugar',
		weight = 1,
		stack = true,
		close = true,
		description = 'Sugar.'
	},

	['vu_ice'] = {
		label = 'Ice',
		weight = 1,
		stack = true,
		close = true,
		description = 'Ice ready to cool your drink!'
	},

	['vu_soda'] = {
		label = 'Soda',
		weight = 1,
		stack = true,
		close = true,
		description = 'Soda.'
	},

	['vu_juice'] = {
		label = 'Juice',
		weight = 1,
		stack = true,
		close = true,
		description = 'Juice.'
	},

	['vu_coconutcream'] = {
		label = 'Coconut Cream',
		weight = 1,
		stack = true,
		close = true,
		description = 'Coconut Cream.'
	},


	['devkit_caesarsalad'] = {
		label = 'Assiette de Salade Cesar',
		weight = 1000, -- poids en grammes
		stack = true,
		close = true,
		description = 'Une bonne Cesar Salade.',
		client = {
			status = { hunger = 500000, thirst = 500000 }, -- +30 faim, +15 soif
			anim = { dict = 'anim@eat@fork', clip = 'fork_clip' },
			prop = {
				{ model = 'devkit_fork',        pos = vec3(0.14, 0.02, 0.01),  rot = vec3(-118.0, 192.0, 24.0), bone = 57005 },
				{ model = 'devkit_caesarsalad', pos = vec3(0.0700, 0.00, 0.0), rot = vec3(0.0, 0.0, 0.0),       bone = 60309 },
			},
			usetime = 20000, -- 10 sec pour manger
			notification = 'Tu dégustes une Salade Cesar fraîche',
		}
	},

	['devkit_calamarirings'] = {
		label = 'Anneaux de Calamars',
		weight = 1000, -- poids en grammes
		stack = true,
		close = true,
		description = 'Un petit plat de calamars croustillants',
		client = {
			status = { hunger = 700000, thirst = 700000 }, -- +70 faim et +70 soif
			anim = { dict = 'anim@eat@fork', clip = 'fork_clip' },
			prop = {
				{ model = 'devkit_fork',          pos = vec3(0.14, 0.02, 0.01),  rot = vec3(-118.0, 192.0, 24.0), bone = 57005 },
				{ model = 'devkit_calamarirings', pos = vec3(0.0700, 0.00, 0.0), rot = vec3(0.0, 0.0, 0.0),       bone = 60309 },
			},
			usetime = 20000, -- 5 secondes pour manger
			notification = 'Tu dégustes des calamars croustillants',
		}
	},


	['devkit_chickentenders'] = {
		label = 'Chicken Tenders',
		weight = 1000, -- poids en grammes
		stack = true,
		close = true,
		description = 'De tendres morceaux de poulet croustillants',
		client = {
			status = { hunger = 700000, thirst = 700000 }, -- +70 faim et +70 soif
			anim = { dict = 'anim@eat@fork', clip = 'fork_clip' },
			prop = {
				{ model = 'devkit_fork',           pos = vec3(0.14, 0.02, 0.01),  rot = vec3(-118.0, 192.0, 24.0), bone = 57005 },
				{ model = 'devkit_chickentenders', pos = vec3(0.0700, 0.00, 0.0), rot = vec3(0.0, 0.0, 0.0),       bone = 60309 },
			},
			usetime = 20000, -- 10 secondes pour manger
			notification = 'Tu dégustes de délicieux chicken tenders',
		}
	},


	['devkit_cobbsalad'] = {
		label = 'Assiette de Cobb Salade',
		weight = 1000, -- poids en grammes
		stack = true,
		close = true,
		description = 'Un délicieux Cobb Salad garni de légumes et de poulet',
		client = {
			status = { hunger = 500000, thirst = 500000 }, -- +70 faim et +70 soif
			anim = { dict = 'anim@eat@fork', clip = 'fork_clip' },
			prop = {
				{ model = 'devkit_fork',      pos = vec3(0.14, 0.02, 0.01),  rot = vec3(-118.0, 192.0, 24.0), bone = 57005 },
				{ model = 'devkit_cobbsalad', pos = vec3(0.0700, 0.00, 0.0), rot = vec3(0.0, 0.0, 0.0),       bone = 60309 },
			},
			usetime = 20000, -- 10 secondes pour manger
			notification = 'Tu dégustes un savoureux Cobb Salad',
		}
	},


	['devkit_eggsbenedict'] = {
		label = 'Oeufs Benedict',
		weight = 1000, -- poids en grammes
		stack = true,
		close = true,
		description = 'Un plat raffiné d\'œufs bénédicte avec sauce hollandaise',
		client = {
			status = { hunger = 700000, thirst = 700000 }, -- +70 faim et +70 soif
			anim = { dict = 'anim@eat@fork', clip = 'fork_clip' },
			prop = {
				{ model = 'devkit_fork',         pos = vec3(0.14, 0.02, 0.01),  rot = vec3(-118.0, 192.0, 24.0), bone = 57005 },
				{ model = 'devkit_eggsbenedict', pos = vec3(0.0700, 0.00, 0.0), rot = vec3(0.0, 0.0, 0.0),       bone = 60309 },
			},
			usetime = 20000, -- 20 secondes pour manger
			notification = 'Tu dégustes des Eggs Benedict savoureux',
		}
	},


	['devkit_filetmignon'] = {
		label = 'Filet Mignon',
		weight = 1000, -- poids en grammes
		stack = true,
		close = true,
		description = 'Un tendre filet mignon parfaitement cuit',
		client = {
			status = { hunger = 700000, thirst = 700000 }, -- +70 faim et +70 soif
			anim = { dict = 'anim@eat@fork', clip = 'fork_clip' },
			prop = {
				{ model = 'devkit_fork',        pos = vec3(0.14, 0.02, 0.01),  rot = vec3(-118.0, 192.0, 24.0), bone = 57005 },
				{ model = 'devkit_filetmignon', pos = vec3(0.0700, 0.20, 0.0), rot = vec3(0.0, 0.0, 0.0),       bone = 60309 },
			},
			usetime = 20000, -- 20 secondes pour manger
			notification = 'Tu dégustes un délicieux Filet Mignon',
		}
	},

	['devkit_kebabplate'] = {
		label = 'Kebab Assiette',
		weight = 1000, -- poids en grammes
		stack = true,
		close = true,
		description = 'Une assiette de kebab garnie et savoureuse',
		client = {
			status = { hunger = 700000, thirst = 700000 }, -- +70 faim et +70 soif
			anim = { dict = 'anim@eat@fork', clip = 'fork_clip' },
			prop = {
				{ model = 'devkit_fork',       pos = vec3(0.14, 0.02, 0.01),  rot = vec3(-118.0, 192.0, 24.0), bone = 57005 },
				{ model = 'devkit_kebabplate', pos = vec3(0.0700, 0.00, 0.0), rot = vec3(0.0, 0.0, 0.0),       bone = 60309 },
			},
			usetime = 20000, -- 20 secondes pour manger
			notification = 'Tu dégustes une délicieuse assiette de kebab',
		}
	},

	["stopstick"] = {
        label = "Stop Stick",
        weight = 800,
        stack = false,
        client = {
            export = "PRLF_Police2.deploySpikestrip"
        }
    },


	['devkit_lobstermac'] = {
		label = 'Macaroni fromage',
		weight = 1000, -- poids en grammes
		stack = true,
		close = true,
		description = 'Un macaroni au fromage raffiné avec du homard',
		client = {
			status = { hunger = 700000, thirst = 700000 }, -- +70 faim et +70 soif
			anim = { dict = 'anim@eat@fork', clip = 'fork_clip' },
			prop = {
				{ model = 'devkit_fork',       pos = vec3(0.14, 0.02, 0.01),   rot = vec3(-118.0, 192.0, 24.0), bone = 57005 },
				{ model = 'devkit_lobstermac', pos = vec3(0.0700, -0.05, 0.0), rot = vec3(0.0, 0.0, 0.0),       bone = 60309 },
			},
			usetime = 20000, -- 20 secondes pour manger
			notification = 'Tu dégustes un Lobster Mac crémeux et savoureux',
		}
	},


	['devkit_nachos'] = {
		label = 'Nachos',
		weight = 1000, -- poids en grammes
		stack = true,
		close = true,
		description = 'Une assiette de nachos croustillants avec fromage',
		client = {
			status = { hunger = 700000, thirst = 700000 }, -- +70 faim et +70 soif
			anim = { dict = 'anim@eat@fork', clip = 'fork_clip' },
			prop = {
				{ model = 'devkit_nachos', pos = vec3(0.0700, 0.65, 0.0), rot = vec3(0.0, 0.0, 0.0), bone = 60309 },
			},
			usetime = 20000, -- 20 secondes pour manger
			notification = 'Tu dégustes des nachos croustillants et fondants',
		}
	},


	['devkit_padthai'] = {
		label = 'Pattes Thai',
		weight = 1000, -- poids en grammes
		stack = true,
		close = true,
		description = 'Un plat traditionnel thaïlandais savoureux de Pattes Thai',
		client = {
			status = { hunger = 700000, thirst = 700000 }, -- +70 faim et +70 soif
			anim = { dict = 'anim@eat@fork', clip = 'fork_clip' },
			prop = {
				{ model = 'devkit_fork',    pos = vec3(0.14, 0.02, 0.01),  rot = vec3(-118.0, 192.0, 24.0), bone = 57005 },
				{ model = 'devkit_padthai', pos = vec3(0.0700, 0.05, 0.0), rot = vec3(0.0, 0.0, 0.0),       bone = 60309 },
			},
			usetime = 20000, -- 20 secondes pour manger
			notification = 'Tu dégustes un délicieux Pad Thai',
		}
	},


	['devkit_redvelvetcheese'] = {
		label = 'Red Velvet Cheesecake',
		weight = 1000, -- poids en grammes
		stack = true,
		close = true,
		description = 'Un gâteau Red Velvet au fromage crémeux et gourmand',
		client = {
			status = { hunger = 500000, thirst = 500000 }, -- +70 faim et +70 soif
			anim = { dict = 'anim@eat@fork', clip = 'fork_clip' },
			prop = {
				{ model = 'devkit_fork',            pos = vec3(0.14, 0.02, 0.01),   rot = vec3(-118.0, 192.0, 24.0), bone = 57005 },
				{ model = 'devkit_redvelvetcheese', pos = vec3(0.0700, 0.05, 0.02), rot = vec3(0.0, 0.0, 0.0),       bone = 60309 },
			},
			usetime = 20000, -- 20 secondes pour manger
			notification = 'Tu dégustes un délicieux Red Velvet Cheesecake',
		}
	},


	['devkit_salmondish'] = {
		label = 'Saumon',
		weight = 1000, -- poids en grammes
		stack = true,
		close = true,
		description = 'Un plat raffiné de saumon accompagné de garnitures',
		client = {
			status = { hunger = 700000, thirst = 700000 }, -- +70 faim et +70 soif
			anim = { dict = 'anim@eat@fork', clip = 'fork_clip' },
			prop = {
				{ model = 'devkit_fork',       pos = vec3(0.14, 0.02, 0.01),   rot = vec3(-118.0, 192.0, 24.0), bone = 57005 },
				{ model = 'devkit_salmondish', pos = vec3(0.0700, 0.05, 0.02), rot = vec3(0.0, 0.0, 0.0),       bone = 60309 },
			},
			usetime = 20000, -- 20 secondes pour manger
			notification = 'Tu dégustes un délicieux plat de saumon',
		}
	},


	['devkit_thaichicken'] = {
		label = 'Thai Chicken',
		weight = 1000, -- poids en grammes
		stack = true,
		close = true,
		description = 'Un savoureux plat de poulet thaïlandais épicé',
		client = {
			status = { hunger = 700000, thirst = 700000 }, -- +70 faim et +70 soif
			anim = { dict = 'anim@eat@fork', clip = 'fork_clip' },
			prop = {
				{ model = 'devkit_fork',        pos = vec3(0.14, 0.02, 0.01),   rot = vec3(-118.0, 192.0, 24.0), bone = 57005 },
				{ model = 'devkit_thaichicken', pos = vec3(0.0700, 0.05, 0.02), rot = vec3(0.0, 0.0, 0.0),       bone = 60309 },
			},
			usetime = 20000, -- 20 secondes pour manger
			notification = 'Tu dégustes un délicieux plat de poulet thaïlandais',
		}
	},


	['devkit_waffles'] = {
		label = 'Waffles',
		weight = 1000, -- poids en grammes
		stack = true,
		close = true,
		description = 'De délicieuses gaufres sucrées et croustillantes',
		client = {
			status = { hunger = 400000, thirst = 400000 }, -- +70 faim et +70 soif
			anim = { dict = 'anim@eat@fork', clip = 'fork_clip' },
			prop = {
				{ model = 'devkit_fork',    pos = vec3(0.14, 0.02, 0.01),  rot = vec3(-118.0, 192.0, 24.0), bone = 57005 },
				{ model = 'devkit_waffles', pos = vec3(-0.05, 0.05, 0.02), rot = vec3(0.0, 0.0, 0.0),       bone = 60309 },
			},
			usetime = 20000, -- 20 secondes pour manger
			notification = 'Tu dégustes de délicieuses gaufres',
		}
	},



	['kushbrownies'] = {
		label = 'Kush Brownies',
		weight = 10,
		stack = true,
		close = true,
		description = nil
	},

	['highgummies'] = {
		label = 'High Gummies',
		weight = 10,
		stack = true,
		close = true,
		description = nil
	},

	-- Snacks
	['vu_cleanbowl'] = {
		label = 'Clean Bowl',
		weight = 1,
		stack = true,
		close = true,
		description = 'Clean bowl to put food into.'
	},

	['vu_dirtybowl'] = {
		label = 'Dirty Bowl',
		weight = 1,
		stack = true,
		close = true,
		description = 'Dirty bowl ready to be cleaned.'
	},

	['vu_beanbowl'] = {
		label = 'Bean Bowl',
		weight = 1,
		stack = true,
		close = true,
		description = 'Bean bowl ready to be eaten.'
	},

	['vu_nutbowl'] = {
		label = 'Nut Bowl',
		weight = 1,
		stack = true,
		close = true,
		description = 'Nut bowl ready to be eaten.'
	},

	['vu_beans'] = {
		label = 'Beans',
		weight = 1,
		stack = true,
		close = true,
		description = 'Beans to put into a clean bowl.'
	},

	['vu_nuts'] = {
		label = 'Nuts',
		weight = 1,
		stack = true,
		close = true,
		description = 'Nuts to put into a clean bowl.'
	},

	-- Drinks
	['vu_cleanshortglass'] = {
		label = 'Clean Short Glass',
		weight = 1,
		stack = true,
		close = true,
		description = 'Clean short glass ready to be filled up with a drink of your choice.'
	},

	['vu_dirtyshortglass'] = {
		label = 'Dirty Short Glass',
		weight = 1,
		stack = true,
		close = true,
		description = 'Dirty short glass ready to be cleaned.'
	},

	['vu_cleantallglass'] = {
		label = 'Clean Tall Glass',
		weight = 1,
		stack = true,
		close = true,
		description = 'Clean tall glass ready to be filled up with a drink of your choice.'
	},

	['vu_dirtytallglass'] = {
		label = 'Dirty Tall Glass',
		weight = 1,
		stack = true,
		close = true,
		description = 'Dirty tall glass ready to be cleaned.'
	},

	['vu_cleancocktailglass'] = {
		label = 'Clean Cocktail Glass',
		weight = 1,
		stack = true,
		close = true,
		description = 'Clean cocktail glass ready to be filled up with a drink of your choice.'
	},

	['vu_dirtycocktailglass'] = {
		label = 'Dirty Cocktail Glass',
		weight = 1,
		stack = true,
		close = true,
		description = 'Dirty cocktail glass ready to be cleaned.'
	},

	['vu_rhumbottle'] = {
		label = 'Rhum Glass',
		weight = 1,
		stack = true,
		close = true,
		description = 'A bottle of fine rhum.'
	},

	['vu_tequilabottle'] = {
		label = 'Tequila Glass',
		weight = 1,
		stack = true,
		close = true,
		description = 'A premium bottle of tequila.'
	},

	['vu_vodkabottle'] = {
		label = 'Vodka Glass',
		weight = 1,
		stack = true,
		close = true,
		description = 'A crisp and clean vodka bottle, perfect for mixing or enjoying straight.'
	},

	['vu_whiskeybottle'] = {
		label = 'Whiskey Glass',
		weight = 1,
		stack = true,
		close = true,
		description = 'A smooth bottle of aged whiskey.'
	},

	['vu_mojitodrink'] = {
		label = 'Mojito Cocktail',
		weight = 1,
		stack = true,
		close = true,
		description = 'A refreshing cocktail made with rum, mint, lime, sugar, and soda water.'
	},

	['vu_pinacoladadrink'] = {
		label = 'Piña Colada',
		weight = 1,
		stack = true,
		close = true,
		description = 'A tropical mix of rum, pineapple, and coconut cream over ice.'
	},

	['vu_tequilasunrisedrink'] = {
		label = 'Tequila Sunrise',
		weight = 1,
		stack = true,
		close = true,
		description = 'A vibrant cocktail with tequila, citrus juice, and a hint of sweetness.'
	},

	['vu_unicornblissdrink'] = {
		label = 'Unicorn Bliss',
		weight = 1,
		stack = true,
		close = true,
		description = 'A smooth vodka cocktail with citrus juice and a hint of lemon.'
	},

	['vu_lossantosdrink'] = {
		label = 'Los Santos',
		weight = 1,
		stack = true,
		close = true,
		description = 'A smooth vodka cocktail with citrus juice and a hint of lemon.'
	},

	['vu_paletobaydrink'] = {
		label = 'Paleto Bay',
		weight = 1,
		stack = true,
		close = true,
		description = 'A smooth vodka cocktail with citrus juice and a hint of lemon.'
	},

	['vu_rhumdrink'] = {
		label = 'Rhum Drink',
		weight = 1,
		stack = true,
		close = true,
		description = 'A rich and flavorful cocktail crafted with premium rhum.'
	},

	['vu_tequiladrink'] = {
		label = 'Tequila Shot',
		weight = 1,
		stack = true,
		close = true,
		description = 'A strong and smooth tequila shot.'
	},

	['vu_whiskeydrink'] = {
		label = 'Whiskey Glass',
		weight = 1,
		stack = true,
		close = true,
		description = 'A fine glass of aged whiskey, perfect for sipping and enjoying.'
	},

	['vu_vodkadrink'] = {
		label = 'Vodka Glass',
		weight = 1,
		stack = true,
		close = true,
		description = 'A crisp and clean glass of vodka, best served chilled.'
	},

	['vu_lossantos'] = {
		label = 'Los Santos',
		weight = 1,
		stack = true,
		close = true,
		description = 'A signature city-inspired cocktail with a unique blend of flavors.'
	},

	['vu_paletobay'] = {
		label = 'Paleto Bay',
		weight = 1,
		stack = true,
		close = true,
		description = 'A tropical and smooth drink inspired by the coastal town of Paleto Bay.'
	},


	-- Cutting Table
	['vu_rawlime'] = {
		label = 'Raw Lime',
		weight = 1,
		stack = true,
		close = true,
		description = 'Raw Lime.'
	},

	['vu_slicedlime'] = {
		label = 'Sliced Lime',
		weight = 1,
		stack = true,
		close = true,
		description = 'Sliced Lime.'
	},

	['vu_rawlemon'] = {
		label = 'Raw Lemon',
		weight = 1,
		stack = true,
		close = true,
		description = 'Raw Lemon.'
	},

	['vu_slicedlemon'] = {
		label = 'Sliced Lemon',
		weight = 1,
		stack = true,
		close = true,
		description = 'Sliced Lemon.'
	},

	['vu_rawstrawberry'] = {
		label = 'Raw Strawberry',
		weight = 1,
		stack = true,
		close = true,
		description = 'Raw Strawberry.'
	},

	['vu_slicedstrawberry'] = {
		label = 'Sliced Strawberry',
		weight = 1,
		stack = true,
		close = true,
		description = 'Sliced Strawberry.'
	},

	['vu_rawmint'] = {
		label = 'Raw Mint',
		weight = 1,
		stack = true,
		close = true,
		description = 'Raw mint.'
	},

	['vu_slicedmint'] = {
		label = 'Sliced Mint',
		weight = 1,
		stack = true,
		close = true,
		description = 'Sliced mint.'
	},

	['vic10'] = {
		label = 'Vicodin 10MG',
		weight = 2,
		stack = true,
		close = true,
	},

	['vic5'] = {
		label = 'Vicodin 5MG',
		weight = 2,
		stack = true,
		close = true,
	},

	['mission_coin'] = {
		label = 'Mission Coin',
		description = "Pièces utilisées pour les contrats de rang C",
		weight = 1000,
		stack = true
	},

	['recoveredbullet'] = {
		label = 'Recovered Bullet',
		weight = 1,
		stack = true,
		close = false,
	},

	['tylenol'] = {
		label = 'Tylenol',
		weight = 1,
		stack = true,
		close = true,
		description = ""
	},

	['peptobismol'] = {
		label = 'Pepto-Bismol',
		weight = 1,
		stack = true,
		close = true,
		description = ""
	},

	['loperamide'] = {
		label = 'Loperamide',
		weight = 1,
		stack = true,
		close = true,
		description = ""
	},

	['aspirin'] = {
		label = 'Loperamide',
		weight = 1,
		stack = true,
		close = true,
		description = ""
	},

	['ibuprofen'] = {
		label = 'Ibuprofen',
		weight = 1,
		stack = true,
		close = true,
		description = ""
	},

	['dramamine'] = {
		label = 'Dramamine',
		weight = 1,
		stack = true,
		close = true,
		description = ""
	},

	['covidvaccine'] = {
		label = 'Anti-Rhum',
		weight = 1000,
		stack = true,
		close = true,
		description = "Médicament contre le Rhum."
	},

	['doxycycline'] = {
		label = 'Doxycycline',
		weight = 1,
		stack = true,
		close = true,
		description = ""
	},

	['feuillestabac'] = {
		label = 'Feuilles de Tabac',
		stack = true,
		weight = 1000,
	},

	['tabac'] = {
		label = 'Tabac',
		stack = true,
		weight = 1000,
	},

	['pommes'] = {
		label = 'Pommes',
		stack = true,
		weight = 1000,
	},

	['caissespommes'] = {
		label = 'Caisses à Pommes',
		stack = true,
		weight = 1000,
	},

	['fer'] = {
		label = 'Fer',
		stack = true,
		weight = 1000,
	},

	['ferailles'] = {
		label = 'Ferailles',
		stack = true,
		weight = 1000,
	},

	['azithromycin'] = {
		label = 'Azithromycin',
		weight = 1,
		stack = true,
		close = true,
		description = ""
	},

	['acyclovir'] = {
		label = 'Acyclovir',
		weight = 1,
		stack = true,
		close = true,
		description = ""
	},

	['bandage'] = {
		label = 'Bandage',
		weight = 1000,
		client = {
			anim = { dict = 'missheistdockssetup1clipboard@idle_a', clip = 'idle_a', flag = 49 },
			prop = { model = `prop_rolled_sock_02`, pos = vec3(-0.14, -0.14, -0.08), rot = vec3(-50.0, -50.0, 0.0) },
			disable = { move = true, car = true, combat = true },
			usetime = 10000,
		}
	},

	['xmas_gift'] = {
		label = 'Unpacked Gift',
		weight = 100,
		stack = false,
		close = true,
		consume = 0,
		server = {
			export = 'rcore_xmas.xmas_gift'
		}
	},

	['xmas_packed_gift'] = {
		label = 'Packed Gift',
		weight = 250,
		stack = false,
		close = true,
		consume = 0,
		server = {
			export = 'rcore_xmas.xmas_packed_gift',
		}
	},

	['xmas_tree'] = {
		label = 'Sapin de Noël',
		weight = 350,
		stack = true,
		close = true,
		consume = 0,
		server = {
			export = 'rcore_xmas.xmas_tree'
		}
	},

	['xmas_star'] = {
		label = 'Christmas Star',
		weight = 50,
		stack = true,
		close = true,
		consume = 0,
		export = 'rcore_xmas.xmas_star'
	},

	['xmas_decor'] = {
		label = 'Décoration de Noël',
		weight = 50,
		stack = true,
		close = true,
		consume = 0,
		export = 'rcore_xmas.xmas_decor'
	},

	['black_money'] = {
		label = 'Argent Sale',
	},

	['puff'] = {
		label = 'Puff',
		stack = false,
		weight = 1000,
	},

	['jumelle'] = {
		label = 'Jumelle',
		weight = 1000,
		stack = false,
		close = true,
		client = {
			event = "sJumelle.SortirJumelle"
		},
	},

	["ddm"] = {
		label = "Détecteur de métaux",
		weight = 1000,
		stack = true,
		close = true,
	},

	['carte_membre'] = {
		label = 'carte membre',
	},

	['cargaisond'] = {
		label = 'Cargaison de Drogues',
	},

	['burger'] = {
		label = 'Burger',
		weight = 1000,
		client = {
			status = { hunger = 200000 },
			anim = 'eating',
			prop = 'burger',
			usetime = 10000,
			notification = 'Tu manges un delicieux burger'
		},
	},

	['menuburgerxl'] = {
		label = 'Menu Burger XL',
		client = {
			status = { hunger = 700000, thirst = 700000 },
			anim = 'eating',
			prop = 'burger',
			usetime = 10000,
			notification = 'Tu manges un Menu Burger XL.'
		},
		weight = 1000,
	},

	['cola'] = {
		label = 'Cola',
		weight = 1000,
		client = {
			status = { thirst = 200000 },
			anim = { dict = 'mp_player_intdrink', clip = 'loop_bottle' },
			prop = { model = `prop_ecola_can`, pos = vec3(0.01, 0.01, 0.06), rot = vec3(5.0, 5.0, -180.5) },
			usetime = 10000,
			notification = 'Vous avez bu un Cola'
		}
	},

	['coca'] = {
		label = 'Coca-Cola',
		weight = 1000,
		client = {
			status = { thirst = 200000 },
			anim = { dict = 'mp_player_intdrink', clip = 'loop_bottle' },
			prop = { model = `prop_ecola_can`, pos = vec3(0.01, 0.01, 0.06), rot = vec3(5.0, 5.0, -180.5) },
			usetime = 10000,
			notification = 'Vous avez bu un Coca-Cola'
		}
	},

	['parachute'] = {
		label = 'Parachute',
		weight = 1000,
		stack = false,
		client = {
			anim = { dict = 'clothingshirt', clip = 'try_shirt_positive_d' },
			usetime = 1500
		}
	},

	['garbage'] = {
		label = 'String de Mme Janvier',
	},

	['skateboard'] = {
		label = 'Skateboard',
		stack = false,
		weight = 1000,
	},

	['bmx'] = {
		label = 'Bmx',
		weight = 200,
		close = false,
		stack = true,
		client = {
			event = 'bmx:use',
		},
	},

	['fireworks_box_normal'] = {
		label = 'Mortier 16 Coup',
		weight = 200,
		close = false,
		stack = true,
	},

	['fireworks_box_mega'] = {
		label = 'Mortier 100 Coup',
		weight = 200,
		close = false,
		stack = true,
	},

	['fireworks_box_ultimate'] = {
		label = 'Mortier 260 Coup',
		weight = 200,
		close = false,
		stack = true,
	},

	['fireworks_solar_flare'] = {
		label = 'Flare à la main',
		weight = 200,
		close = false,
		stack = true,
	},

	['fireworks_rocket'] = {
		label = 'Fusée',
		weight = 200,
		close = false,
		stack = true,
	},

	['fireworks_pyro_small'] = {
		label = 'Petit Pétard',
		weight = 200,
		close = false,
		stack = true,
	},

	['fireworks_pyro_medium'] = {
		label = 'Pétard Moyen',
		weight = 200,
		close = false,
		stack = true,
	},

	['fireworks_pyro_large'] = {
		label = 'Grand Pétard',
		weight = 200,
		close = false,
		stack = true,
	},

	['fireworks_pyro_mega'] = {
		label = 'Puissant Pétard',
		weight = 200,
		close = false,
		stack = true,
	},

	['fireworks_pyro_pirate'] = {
		label = 'Pyro Pétard',
		weight = 200,
		close = false,
		stack = true,
	},

	['fireworks_pyro_rug'] = {
		label = 'Pyro Mitraillettes',
		weight = 200,
		close = false,
		stack = true,
	},

	['fireworks_pyro_ruglong'] = {
		label = 'Pyro Mitraillettes Long',
		weight = 200,
		close = false,
		stack = true,
	},

	['fireworks_pyro_flare1'] = {
		label = 'Fumigène Rose',
		weight = 200,
		close = false,
		stack = true,
	},

	['fireworks_pyro_flare2'] = {
		label = 'Fumigène Rouge',
		weight = 200,
		close = false,
		stack = true,
	},

	['fireworks_pyro_flare3'] = {
		label = 'Fumigène Bleu',
		weight = 200,
		close = false,
		stack = true,
	},

	['fireworks_pyro_fontain'] = {
		label = 'Fontaine',
		weight = 200,
		close = false,
		stack = true,
	},

	['tshirt_1'] = {
		label = 'tshirt_1',
	},

	['paperbag'] = {
		label = 'Paper Bag',
		weight = 1000,
		stack = false,
		close = false,
		consume = 0
	},

	['identification'] = {
		label = 'Identification',
	},

	['panties'] = {
		label = 'Knickers',
		weight = 1000,
		consume = 0,
		client = {
			status = { thirst = -100000, stress = -25000 },
			anim = { dict = 'mp_player_intdrink', clip = 'loop_bottle' },
			prop = { model = `prop_cs_panties_02`, pos = vec3(0.03, 0.0, 0.02), rot = vec3(0.0, -13.5, -1.5) },
			usetime = 10000,
		}
	},

	['lockpick'] = {
		label = 'Kit de crochetage',
		weight = 1000,
	},

	['money'] = {
		label = 'Argent',
	},

	["cryptostick"] = {
		label = "Crypto Stick",
		weight = 1000,
		stack = false,
	},

	["phone_dongle"] = {
		label = "Phone Dongle",
		weight = 1000,
		stack = false,
	},

	["powerbank"] = {
		label = "Power Bank",
		weight = 1000,
		stack = false,
	},

	["tablette"] = {
		label = "Tablette",
		weight = 800,
		stack = false,
		close = true,
		description = "Tablette de service : police, gendarmerie, secours, justice et préfecture",
		client = {
			export = "shado_tablette.useTablet",
		}
	},

	["phone"] = {
		label = "Phone",
		weight = 1000,
		stack = false,
		consume = 0,
		client = {
			export = "lb-phone.UsePhoneItem",
			remove = function()
				TriggerEvent("lb-phone:itemRemoved")
			end,
			add = function()
				TriggerEvent("lb-phone:itemAdded")
			end
		}
	},

	['black_phone'] = {
		label = 'Black Phone',
		weight = 1000,
		stack = false,
		consume = 0,
		client = {
			export = "qs-smartphone-pro.UsePhoneItem",
			add = function(total)
				TriggerServerEvent('phone:itemAdd')
			end,

			remove = function(total)
				TriggerServerEvent('phone:itemDelete')
			end
		}
	},

	['yellow_phone'] = {
		label = 'Yellow Phone',
		weight = 1000,
		stack = false,
		consume = 0,
		client = {
			export = "qs-smartphone-pro.UsePhoneItem",
			add = function(total)
				TriggerServerEvent('phone:itemAdd')
			end,

			remove = function(total)
				TriggerServerEvent('phone:itemDelete')
			end
		}
	},

	['red_phone'] = {
		label = 'Red Phone',
		weight = 1000,
		stack = false,
		consume = 0,
		client = {
			export = "qs-smartphone-pro.UsePhoneItem",
			add = function(total)
				TriggerServerEvent('phone:itemAdd')
			end,

			remove = function(total)
				TriggerServerEvent('phone:itemDelete')
			end
		}
	},

	['green_phone'] = {
		label = 'Green Phone',
		weight = 1000,
		stack = false,
		consume = 0,
		client = {
			export = "qs-smartphone-pro.UsePhoneItem",
			add = function(total)
				TriggerServerEvent('phone:itemAdd')
			end,

			remove = function(total)
				TriggerServerEvent('phone:itemDelete')
			end
		}
	},

	['white_phone'] = {
		label = 'White Phone',
		weight = 1000,
		stack = false,
		consume = 0,
		client = {
			export = "qs-smartphone-pro.UsePhoneItem",
			add = function(total)
				TriggerServerEvent('phone:itemAdd')
			end,

			remove = function(total)
				TriggerServerEvent('phone:itemDelete')
			end
		}
	},

	['mustard'] = {
		label = 'Mustard',
		weight = 1000,
		client = {
			status = { hunger = 25000, thirst = 25000 },
			anim = { dict = 'mp_player_intdrink', clip = 'loop_bottle' },
			prop = { model = `prop_food_mustard`, pos = vec3(0.01, 0.0, -0.07), rot = vec3(1.0, 1.0, -1.5) },
			usetime = 10000,
			notification = 'You.. drank mustard'
		}
	},

	['water'] = {
		label = 'Eau',
		weight = 1000,
		client = {
			status = { thirst = 200000 },
			anim = { dict = 'mp_player_intdrink', clip = 'loop_bottle' },
			prop = { model = `prop_ld_flow_bottle`, pos = vec3(0.03, 0.03, 0.02), rot = vec3(0.0, 0.0, -1.5) },
			usetime = 10000,
			cancel = true,
			notification = 'Tu as bu de leau rafraîchissante'
		}
	},



	['biereblonde'] = {
		label = 'Bière Blonde',
		weight = 1000,
		client = {
			status = { drunk = 200000 },
			anim = { dict = 'mp_player_intdrink', clip = 'loop_bottle' },
			prop = { model = `prop_sh_beer_pissh_01`, pos = vec3(0.03, 0.03, 0.02), rot = vec3(0.0, 0.0, -1.5) },
			usetime = 10000,
			cancel = true,
			notification = 'Vous avez bu une Bière blonde'
		}
	},

	['radio'] = {
		label = 'Radio',
		weight = 1000,
		stack = false,
		allowArmed = true
	},

	['armour'] = {
		label = 'Kevlar',
		weight = 1000,
		stack = false,
		client = {
			anim = { dict = 'clothingshirt', clip = 'try_shirt_positive_d' },
			usetime = 3500
		}
	},

	['clothing'] = {
		label = 'Clothing',
		consume = 0,
	},

	['mastercard'] = {
		label = 'Mastercard',
		stack = false,
		weight = 10,
	},

	['scrapmetal'] = {
		label = 'Scrap Metal',
		weight = 1000,
	},

	['petitefrites'] = {
		label = 'Petite Frites',
		weight = 1000,
		client = {
			status = { hunger = 300000 },
			anim = { dict = 'mp_player_intdrink', clip = 'loop_bottle' },
			prop = { model = `prop_food_chips`, pos = vec3(0.03, 0.03, 0.02), rot = vec3(0.0, 0.0, -1.5) },
			usetime = 10000,
			notification = 'Vous déguster de délicieuses petite Frites.'
		},
	},

	['moyennefrites'] = {
		label = 'Moyenne Frites',
		weight = 1000,
		client = {
			status = { hunger = 400000 },
			anim = { dict = 'mp_player_intdrink', clip = 'loop_bottle' },
			prop = { model = `prop_food_chips`, pos = vec3(0.03, 0.03, 0.02), rot = vec3(0.0, 0.0, -1.5) },
			usetime = 10000,
			notification = 'Vous déguster de délicieuses moyenne Frites.'
		},
	},

	['grandefrites'] = {
		label = 'Grande Frites',
		weight = 1000,
		client = {
			status = { hunger = 400000 },
			anim = { dict = 'mp_player_intdrink', clip = 'loop_bottle' },
			prop = { model = `prop_food_chips`, pos = vec3(0.03, 0.03, 0.02), rot = vec3(0.0, 0.0, -1.5) },
			usetime = 10000,
			notification = 'Vous déguster de délicieuses grande Frites.'
		},
	},

	['gamelle'] = {
		label = 'Gamelle vide',
		weight = 1000,
		stack = true,
		close = true,
	},

	['gamelleau'] = {
		label = 'Gamelle eau',
		weight = 1000,
		stack = true,
		close = true,
	},

	['gamellecroquette'] = {
		label = 'Gamelle de croquette',
		weight = 1000,
		stack = true,
		close = true,
	},

	['toy'] = {
		label = 'Jouet Toy',
		weight = 25,
		stack = true,
		close = true,
	},

	['balle'] = {
		label = 'Jouet Balle',
		weight = 25,
		stack = true,
		close = true,
	},

	['laisse'] = {
		label = 'Laisse',
		weight = 25,
		stack = true,
		close = true,
	},

	['croquette'] = {
		label = 'Laisse',
		weight = 25,
		stack = true,
		close = true,
	},



	["brancard"] = {
		label = "Brancard",
		weight = 1000,
		stack = true,
		close = true,
	},

	["feuilledecoca"] = {
		label = "Feuille de Coca",
		weight = 1000,
		stack = true,
		close = true,
	},

	['bread'] = {
		label = 'Pain',
		weight = 1000,
		client = {
			status = { hunger = 200000 },
			anim = 'eating',
			prop = 'burger',
			usetime = 10000,
			notification = 'Tu manges un delicieux Pain'
		},
	},

	["caissepoulet"] = {
		label = "Caisse de Poulet",
		weight = 1000,
		stack = true,
		close = true,
	},

	['videorecord'] = {
		label = 'Enregistrement vidéo',
		weight = 1000,
	},


	['clatte'] = {
		label = 'Café Latte',
		weight = 1000,
		client = {
			status = { hunger = 200000 },
			anim = { dict = 'mp_player_intdrink', clip = 'loop_bottle' },
			prop = { model = `v_ret_247_noodle1`, pos = vec3(0.03, 0.03, 0.02), rot = vec3(0.0, 0.0, -1.5) },
			usetime = 10000,
			notification = 'Vous avez bu un Café Latte'
		},
	},


	["deplumagepoulets"] = {
		label = "Deplumage des Poulets",
		weight = 1000,
		stack = true,
		close = true,
	},



	["jewels"] = {
		label = "Bijoux",
		weight = 300,
		stack = true,
		close = true,
	},

	['jusdorange'] = {
		label = 'Jus de Orange',
		weight = 1000,
		client = {
			status = { hunger = 200000 },
			anim = { dict = 'mp_player_intdrink', clip = 'loop_bottle' },
			prop = { model = `prop_food_bs_juice03`, pos = vec3(0.03, 0.03, 0.02), rot = vec3(0.0, 0.0, -1.5) },
			usetime = 10000,
			notification = 'Vous avez bu un Jus de Orange'
		},
	},

	['pizza'] = {
		label = 'Pizza',
		weight = 1000,
		client = {
			status = { hunger = 200000 },
			anim = 'eating',
			prop = 'burger',
			usetime = 10000,
			notification = 'Vous mangez une Pizza'
		},
	},

	['pizza_pate'] = {
		label = 'Pate à pizza',
		weight = 1000,
	},

	['pizza_margherita'] = {
		label = 'Pizza Margherita',
		client = {
			status = { hunger = 700000, thirst = 700000 },
			anim = 'eating',
			prop = 'burger',
			usetime = 10000,
			notification = 'Tu manges une Pizza Margherita.'
		},
		weight = 1000,
	},

	['pizza_pepperoni'] = {
		label = 'Pizza Pepperoni',
		client = {
			status = { hunger = 700000, thirst = 700000 },
			anim = 'eating',
			prop = 'burger',
			usetime = 10000,
			notification = 'Tu manges une Pizza Pepperoni.'
		},
		weight = 1000,
	},

	["telhack"] = {
		label = "Boitier de Piratage",
		weight = 1000,
		stack = true,
		close = true,
	},

	["tissue"] = {
		label = "tissue",
		weight = 1000,
		stack = true,
		close = true,
	},

	["vetements"] = {
		label = "vetements",
		weight = 1000,
		stack = true,
		close = true,
	},

	['vinblancbar'] = {
		label = 'Vin Blanc',
		weight = 1000,
		client = {
			status = { drunk = 200000 },
			anim = { dict = 'mp_player_intdrink', clip = 'loop_bottle' },
			prop = { model = `prop_sh_beer_pissh_01`, pos = vec3(0.03, 0.03, 0.02), rot = vec3(0.0, 0.0, -1.5) },
			usetime = 10000,
			cancel = true,
			notification = 'Vous avez bu du Vin Blanc'
		}
	},

	['beer'] = {
		label = 'Bière',
		weight = 1000,
		client = {
			status = { thirst = 200000 },
			anim = { dict = 'mp_player_intdrink', clip = 'loop_bottle' },
			prop = { model = `prop_ecola_can`, pos = vec3(0.01, 0.01, 0.06), rot = vec3(5.0, 5.0, -180.5) },
			usetime = 10000,
			notification = 'Vous avez bu une Bière.'
		}
	},

	["branchedebeuh"] = {
		label = "Branche de Beuh",
		weight = 1000,
		stack = true,
		close = true,
	},

	["Pochondebeuh"] = {
		label = "Pochon de Beuh",
		weight = 1000,
		stack = true,
		close = true,
	},

	['biereblondebar'] = {
		label = 'Bière Blonde',
		weight = 1000,
		client = {
			status = { drunk = 200000 },
			anim = { dict = 'mp_player_intdrink', clip = 'loop_bottle' },
			prop = { model = `prop_sh_beer_pissh_01`, pos = vec3(0.03, 0.03, 0.02), rot = vec3(0.0, 0.0, -1.5) },
			usetime = 10000,
			cancel = true,
			notification = 'Vous avez bu une Bière blonde'
		}
	},

	["Branchedebeuh"] = {
		label = "Branche de Beuh",
		weight = 1000,
		stack = true,
		close = true,
	},

	["pochondebeuh"] = {
		label = "Pochon de Beuh",
		weight = 1000,
		stack = true,
		close = true,
	},

	["menotte"] = {
		label = "Menotte",
		weight = 1000,
	},

	["cles_menotte"] = {
		label = "Clé de menotte",
		weight = 1000,
	},

	["kit_meca"] = {
		label = "Kit de Réparation",
		weight = 1000,
	},

	["kit_nettoyage"] = {
		label = "Kit de Nettoyage",
		weight = 1000,
	},

	["cocaine"] = {
		label = "Cocaïne",
		weight = 1000,
	},


	["pollendecannabis"] = {
		label = "Pollen de Cannabis",
		weight = 1000,
		stack = true,
		close = true,
	},

	["resinedecannabis"] = {
		label = "Résine de Cannabis",
		weight = 1000,
		stack = true,
		close = true,
	},


	['sandwichtriangle'] = {
		label = 'Sandwich Crudités Poulet Roti',
		weight = 1000,
		client = {
			status = { hunger = 200000 },
			anim = 'eating',
			prop = 'burger',
			usetime = 10000,
			notification = 'Vous mangez un Sandwich Crudités au Poulet Roti'
		},
	},

	['croissant'] = {
		label = 'Croissant',
		weight = 1000,
		client = {
			status = { hunger = 200000 },
			anim = 'eating',
			prop = 'burger',
			usetime = 10000,
			notification = 'Vous mangez un Croissant'
		},
	},

	['painchocolat'] = {
		label = 'Pain au Chocolat',
		weight = 1000,
		client = {
			status = { hunger = 200000 },
			anim = 'eating',
			prop = 'burger',
			usetime = 10000,
			notification = 'Vous mangez un Pain au Chocolat'
		},
	},

	["pain"] = {
		label = "Pain",
		weight = 1000,
		stack = true,
		close = true,
	},

	["poissonc"] = {
		label = "Poisson clown",
		weight = 1000,
		stack = true,
		close = true,
	},

	["coffre"] = {
		label = "Coffre",
		weight = 1000,
		stack = true,
		close = true,
	},

	["cpeche"] = {
		label = "Canne à pêche",
		weight = 1000,
		stack = true,
		close = true,
	},

	["etoilem"] = {
		label = "Etoile des mers",
		weight = 1000,
		stack = true,
		close = true,
	},

	["brochet"] = {
		label = "Brochet",
		weight = 1000,
		stack = true,
		close = true,
	},

	["vmarteau"] = {
		label = "vieux marteaux",
		weight = 1000,
		stack = true,
		close = true,
	},

	["tortue"] = {
		label = "Tortue",
		weight = 1000,
		stack = true,
		close = true,
	},

	["carpe"] = {
		label = "Carpe",
		weight = 1000,
		stack = true,
		close = true,
	},

	["vcanne"] = {
		label = "vieille canne a peche",
		weight = 1000,
		stack = true,
		close = true,
	},

	["scie"] = {
		label = "Scie à métaux ",
		weight = 1000,
		stack = true,
		close = true,
	},

	["poulpe"] = {
		label = "Poulpe",
		weight = 1000,
		stack = true,
		close = true,
	},

	["bijou"] = {
		label = "Bijoux",
		weight = 1000,
		stack = true,
		close = true,
	},

	["skin"] = {
		label = "Skin",
		weight = 1000,
		stack = true,
		close = true,
	},

	["meat"] = {
		label = "Viande",
		weight = 1000,
		stack = true,
		close = true,
	},

	["cod"] = {
		label = "Cod",
		weight = 1000,
		stack = true,
		close = true,
	},

	["pike"] = {
		label = "Pike",
		weight = 1000,
		stack = true,
		close = true,
	},

	["pike_berch"] = {
		label = "pike_perch",
		weight = 1000,
		stack = true,
		close = true,
	},

	["tuna"] = {
		label = "Tuna",
		weight = 1000,
		stack = true,
		close = true,
	},

	["bream"] = {
		label = "Bream",
		weight = 1000,
		stack = true,
		close = true,
	},

	["herring"] = {
		label = "Herring",
		weight = 1000,
		stack = true,
		close = true,
	},

	["rod"] = {
		label = "Fishing rod",
		weight = 1000,
		stack = true,
		close = true,
	},

	["clip"] = {
		label = "Chargeur",
		weight = 1000,
		stack = true,
		close = true,
	},

	["yusuf"] = {
		label = "Skin arme",
		weight = 1000,
		stack = true,
		close = true,
	},

	["gold_phone"] = {
		label = "Gold Phone",
		weight = 1000,
		stack = true,
		close = true,
	},

	["greenlight_phone"] = {
		label = "Green Light Phone",
		weight = 1000,
		stack = true,
		close = true,
	},

	["green_phone"] = {
		label = "Green Phone",
		weight = 1000,
		stack = true,
		close = true,
	},

	["black_phone"] = {
		label = "Black Phone",
		weight = 1000,
		stack = true,
		close = true,
	},

	["blue_phone"] = {
		label = "Blue Phone",
		weight = 1000,
		stack = true,
		close = true,
	},

	["wet_black_phone"] = {
		label = "Wet Black Phone",
		weight = 1000,
		stack = true,
		close = true,
	},

	["wet_blue_phone"] = {
		label = "Wet Blue Phone",
		weight = 1000,
		stack = true,
		close = true,
	},

	["phone_module"] = {
		label = "Phone Module",
		weight = 1000,
		stack = true,
		close = true,
	},

	["wet_gold_phone"] = {
		label = "Wet Gold Phone",
		weight = 1000,
		stack = true,
		close = true,
	},

	["wet_greenlight_phone"] = {
		label = "Wet Green Light Phone",
		weight = 1000,
		stack = true,
		close = true,
	},

	["classic_phone"] = {
		label = "Classic Phone",
		weight = 1000,
		stack = true,
		close = true,
	},

	["wet_phone"] = {
		label = "Wet Phone",
		weight = 1000,
		stack = true,
		close = true,
	},

	["wet_pink_phone"] = {
		label = "Wet Pink Phone",
		weight = 1000,
		stack = true,
		close = true,
	},

	["wet_red_phone"] = {
		label = "Wet Red Phone",
		weight = 1000,
		stack = true,
		close = true,
	},

	["wet_white_phone"] = {
		label = "Wet White Phone",
		weight = 1000,
		stack = true,
		close = true,
	},

	["powerbank"] = {
		label = "Power Bank",
		weight = 1000,
		stack = true,
		close = true,
	},

	["red_phone"] = {
		label = "Red Phone",
		weight = 1000,
		stack = true,
		close = true,
	},

	["white_phone"] = {
		label = "White Phone",
		weight = 1000,
		stack = true,
		close = true,
	},

	["wet_green_phone"] = {
		label = "Wet Green Phone",
		weight = 1000,
		stack = true,
		close = true,
	},

	["phone_hack"] = {
		label = "Phone Hack",
		weight = 1000,
		stack = true,
		close = true,
	},

	["pink_phone"] = {
		label = "Pink Phone",
		weight = 1000,
		stack = true,
		close = true,
	},

	["wet_classic_phone"] = {
		label = "Wet Classic Phone",
		weight = 10,
		stack = true,
		close = true,
	},

	['coffee'] = {
		label = 'Café',
		weight = 1000,
		client = {
			status = { thirst = 200000 },
			anim = { dict = 'mp_player_intdrink', clip = 'loop_bottle' },
			prop = { model = `prop_ecola_can`, pos = vec3(0.01, 0.01, 0.06), rot = vec3(5.0, 5.0, -180.5) },
			usetime = 10000,
			notification = 'Vous avez bu un café.'
		}
	},

	["coffeemaker"] = {
		label = "Machine à café",
		weight = 1000,
		stack = true,
		close = true,
	},

	["telescope"] = {
		label = "Télescope",
		weight = 1000,
		stack = true,
		close = true,
	},

	["microwave"] = {
		label = "Micro-onde",
		weight = 1000,
		stack = true,
		close = true,
	},

	["tv"] = {
		label = "TV",
		weight = 1000,
		stack = true,
		close = true,
	},

	["casino_beer"] = {
		label = "Casino Beer",
		weight = 0,
		stack = true,
		close = true,
	},

	["casino_burger"] = {
		label = "Casino Burger",
		weight = 0,
		stack = true,
		close = true,
	},

	["casino_chips"] = {
		label = "Jeton Casino",
		weight = 0,
		stack = true,
		close = true,
	},

	["casino_coffee"] = {
		label = "Casino Coffee",
		weight = 0,
		stack = true,
		close = true,
	},

	["casino_coke"] = {
		label = "Casino Kofola",
		weight = 0,
		stack = true,
		close = true,
	},

	["casino_donut"] = {
		label = "Casino Donut",
		weight = 0,
		stack = true,
		close = true,
	},

	["casino_ego_chaser"] = {
		label = "Casino Ego Chaser",
		weight = 0,
		stack = true,
		close = true,
	},

	["casino_luckypotion"] = {
		label = "Casino Lucky Potion",
		weight = 0,
		stack = true,
		close = true,
	},

	["casino_psqs"] = {
		label = "Casino Ps & Qs",
		weight = 0,
		stack = true,
		close = true,
	},

	["casino_sandwitch"] = {
		label = "Casino Sandwitch",
		weight = 0,
		stack = true,
		close = true,
	},

	["casino_sprite"] = {
		label = "Casino Sprite",
		weight = 0,
		stack = true,
		close = true,
	},

	["carte_membre"] = {
		label = "Carte Membre",
		weight = 1000,
		stack = true,
		close = true,
	},

	["powerade"] = {
		label = "Powerade",
		weight = 1000,
		stack = true,
		close = true,
	},

	["stretcher"] = {
		label = "Brancard",
		weight = 1000,
		stack = true,
		close = true,
	},

	["petitsac"] = {
		label = "Petit Sac",
		weight = 1000,
		stack = true,
		close = true,
	},

	["grandsac"] = {
		label = "Grand Sac",
		weight = 1000,
		stack = true,
		close = true,
	},

	["moyensac"] = {
		label = "Sac Moyen",
		weight = 1000,
		stack = true,
		close = true,
	},

	["malette"] = {
		label = "Malette",
		weight = 1000,
		stack = true,
		close = true,
	},

	["moteur"] = {
		label = "Moteur",
		weight = 1000,
		stack = true,
		close = true,
	},

	["colis"] = {
		label = "Colis",
		weight = 1000,
		stack = true,
		close = true,
	},

	["kitreparation"] = {
		label = "Kit réparation",
		weight = 1000,
		stack = true,
		close = true,
	},

	["carton"] = {
		label = "Carton",
		weight = 1000,
		stack = true,
		close = true,
	},

	["kitnettoyage"] = {
		label = "Kit Nettoyage",
		weight = 1000,
		stack = true,
		close = true,
	},

	["hookah"] = {
		label = "Hookah",
		weight = 1000,
		stack = true,
		close = true,
	},

	["coke"] = {
		label = "Coke",
		weight = 1000,
		stack = true,
		close = true,
	},

	["feuillecoca"] = {
		label = "Feuille de Coca",
		weight = 1000,
		stack = true,
		close = true,
	},

	["Pochon de Coke"] = {
		label = "Coke",
		weight = 1000,
		stack = true,
		close = true,
	},
	["pavot"] = {
		label = "Pavot",
		weight = 1000,
		stack = true,
		close = true,
	},
	["heroine"] = {
		label = "Heroine",
		weight = 1000,
		stack = true,
		close = true,
	},
	["jumelles"] = {
		label = "Jumelles",
		weight = 1000,
		stack = true,
		close = true,
	},

	["sacbillets"] = {
		label = "Sac de Billets",
		weight = 100,
		stack = true,
		close = true,
	},

	["saucisson"] = {
		label = "Saucisson",
		weight = 1000,
		client = {
			status = { thirst = 200000 },
			anim = { dict = 'mp_player_intdrink', clip = 'loop_bottle' },
			prop = { model = `prop_ecola_can`, pos = vec3(0.01, 0.01, 0.06), rot = vec3(5.0, 5.0, -180.5) },
			usetime = 10000,
			notification = 'Vous avez mangez un Saucisson'
		},
		stack = true,
		close = true,
	},

	["ice"] = {
		label = "Glaçon",
		weight = 1000,
		stack = true,
		close = true,
	},

	["vodkafruit"] = {
		label = "Vodka-jus de fruits",
		weight = 1000,
		stack = true,
		close = true,
	},

	["jager"] = {
		label = "Jägermeister",
		weight = 1000,
		stack = true,
		close = true,
	},

	["jagerbomb"] = {
		label = "Jägerbomb",
		weight = 1000,
		stack = true,
		close = true,
	},

	["jagercerbere"] = {
		label = "Jäger Cerbère",
		weight = 1000,
		stack = true,
		close = true,
	},

	["bolchips"] = {
		label = "Bol de chips",
		weight = 1000,
		client = {
			status = { thirst = 200000 },
			anim = { dict = 'mp_player_intdrink', clip = 'loop_bottle' },
			prop = { model = `prop_ecola_can`, pos = vec3(0.01, 0.01, 0.06), rot = vec3(5.0, 5.0, -180.5) },
			usetime = 10000,
			notification = 'Vous avez manger un Bol de Chips'
		},
		stack = true,
		close = true,
	},

	["bolnoixcajou"] = {
		label = "Bol de noix de cajou",
		weight = 1000,
		stack = true,
		close = true,
	},

	["jusfruit"] = {
		label = "Jus de fruits",
		weight = 1000,
		stack = true,
		close = true,
	},

	["vodkaenergy"] = {
		label = "Vodka-energy",
		weight = 1000,
		stack = true,
		close = true,
	},

	['vodka'] = {
		label = 'Vodka',
		weight = 1000,
		client = {
			status = { drunk = 200000 },
			anim = { dict = 'mp_player_intdrink', clip = 'loop_bottle' },
			prop = { model = `prop_sh_beer_pissh_01`, pos = vec3(0.03, 0.03, 0.02), rot = vec3(0.0, 0.0, -1.5) },
			usetime = 10000,
			cancel = true,
			notification = 'Vous avez bu une Vodka'
		}
	},

	["rhum"] = {
		label = "Rhum",
		weight = 1000,
		stack = true,
		close = true,
	},

	["limonade"] = {
		label = "Limonade",
		weight = 1000,
		client = {
			status = { thirst = 200000 },
			anim = { dict = 'mp_player_intdrink', clip = 'loop_bottle' },
			prop = { model = `prop_ecola_can`, pos = vec3(0.01, 0.01, 0.06), rot = vec3(5.0, 5.0, -180.5) },
			usetime = 10000,
			notification = 'Vous avez bu un Coca-Cola'
		},
		stack = true,
		close = true,
	},

	["limonad"] = {
		label = "Limonade",
		weight = 1000,
		client = {
			status = { thirst = 200000 },
			anim = { dict = 'mp_player_intdrink', clip = 'loop_bottle' },
			prop = { model = `prop_ecola_can`, pos = vec3(0.01, 0.01, 0.06), rot = vec3(5.0, 5.0, -180.5) },
			usetime = 10000,
			notification = 'Vous avez bu un Coca-Cola'
		},
		stack = true,
		close = true,
	},

	["tequila"] = {
		label = "Tequila",
		weight = 1000,
		stack = true,
		close = true,
	},

	["rhumfruit"] = {
		label = "Rhum-jus de fruits",
		weight = 1000,
		stack = true,
		close = true,
	},

	["martini"] = {
		label = "Martini blanc",
		weight = 1000,
		stack = true,
		close = true,
	},

	["energy"] = {
		label = "Energy Drink",
		weight = 1000,
		client = {
			status = { thirst = 200000 },
			anim = { dict = 'mp_player_intdrink', clip = 'loop_bottle' },
			prop = { model = `prop_ecola_can`, pos = vec3(0.01, 0.01, 0.06), rot = vec3(5.0, 5.0, -180.5) },
			usetime = 10000,
			notification = 'Vous avez bu un Energy'
		},
		stack = true,
		close = true,
	},

	["soda"] = {
		label = "Soda",
		weight = 1000,
		stack = true,
		close = true,
	},

	["menthe"] = {
		label = "Feuille de menthe",
		weight = 1000,
		stack = true,
		close = true,
	},

	["metreshooter"] = {
		label = "Mètre de shooter",
		weight = 1000,
		stack = true,
		close = true,
	},

	["whisky"] = {
		label = "Whisky",
		weight = 1000,
		stack = true,
		close = true,
	},

	["mixapero"] = {
		label = "Mix Apéritif",
		weight = 1000,
		stack = true,
		close = true,
	},

	["mojito"] = {
		label = "Mojito",
		weight = 1000,
		client = {
			status = { thirst = 200000 },
			anim = { dict = 'mp_player_intdrink', clip = 'loop_bottle' },
			prop = { model = `prop_ecola_can`, pos = vec3(0.01, 0.01, 0.06), rot = vec3(5.0, 5.0, -180.5) },
			usetime = 10000,
			notification = 'Vous avez bu un Mojito'
		},
		stack = true,
		close = true,
	},

	["golem"] = {
		label = "Golem",
		weight = 1000,
		stack = true,
		close = true,
	},

	["teqpaf"] = {
		label = "Teq'paf",
		weight = 1000,
		stack = true,
		close = true,
	},

	["grapperaisin"] = {
		label = "Grappe de raisin",
		weight = 1000,
		stack = true,
		close = true,
	},

	["bolpistache"] = {
		label = "Bol de pistaches",
		weight = 1000,
		stack = true,
		close = true,
	},

	["bolcacahuetes"] = {
		label = "Bol de cacahuètes",
		weight = 1000,
		stack = true,
		close = true,
	},

	["drpepper"] = {
		label = "Dr. Pepper",
		weight = 1000,
		client = {
			status = { thirst = 200000 },
			anim = { dict = 'mp_player_intdrink', clip = 'loop_bottle' },
			prop = { model = `prop_ecola_can`, pos = vec3(0.01, 0.01, 0.06), rot = vec3(5.0, 5.0, -180.5) },
			usetime = 10000,
			notification = 'Vous avez bu un Dr. Pepper.'
		},
		stack = true,
		close = true,
	},

	["radar_detector"] = {
		label = "Waze",
		weight = 1000,
		stack = true,
		close = true,
	},

	['jus_raisin'] = {
		label = 'Jus de raisin',
		weight = 1000,
		client = {
			status = { thirst = 200000 },
			anim = { dict = 'mp_player_intdrink', clip = 'loop_bottle' },
			prop = { model = `prop_ld_flow_bottle`, pos = vec3(0.03, 0.03, 0.02), rot = vec3(0.0, 0.0, -1.5) },
			usetime = 10000,
			cancel = true,
			notification = 'Tu as bu du jus de raisin.'
		}
	},

	["grappe_raisin"] = {
		label = "Grappe de raisin",
		weight = 1000,
		stack = true,
		close = true,
	},

	["caisse_raisin"] = {
		label = "Caisse de raisin",
		weight = 1000,
		stack = true,
		close = true,
	},

	["telb"] = {
		label = "Nokia 8210",
		weight = 1000,
		stack = true,
		close = true,
	},

	["sachetketchup"] = {
		label = "Sachet de Ketchup",
		weight = 1000,
		stack = true,
		close = true,
	},

	["tomates"] = {
		label = "Tomate",
		weight = 1000,
		stack = true,
		close = true,
	},

	['tomates_traiter'] = {
		label = 'Tomates traitées',
		weight = 1000,
	},

	["cookie"] = {
		label = "Cookie",
		weight = 1000,
		client = {
			status = { thirst = 200000 },
			anim = { dict = 'mp_player_intdrink', clip = 'loop_bottle' },
			prop = { model = `prop_ecola_can`, pos = vec3(0.01, 0.01, 0.06), rot = vec3(5.0, 5.0, -180.5) },
			usetime = 10000,
			notification = 'Vous avez manger un Cookie.'
		},
		stack = true,
		close = true,
	},

	["hotdog"] = {
		label = "Hotdog",
		weight = 1000,
		client = {
			status = { thirst = 200000 },
			anim = { dict = 'mp_player_intdrink', clip = 'loop_bottle' },
			prop = { model = `prop_ecola_can`, pos = vec3(0.01, 0.01, 0.06), rot = vec3(5.0, 5.0, -180.5) },
			usetime = 10000,
			notification = 'Vous avez manger un Hotdog.'
		},
		stack = true,
		close = true,
	},


	["morue"] = {
		label = "Morue",
		weight = 1000,
		stack = true,
		close = true,
	},

	["sauterelles"] = {
		label = "Sauterelles",
		weight = 1000,
		stack = true,
		close = true,
	},

	["mouches"] = {
		label = "Mouches artificielles",
		weight = 1000,
		stack = true,
		close = true,
	},

	["hamecon"] = {
		label = "Hamecon",
		weight = 1000,
		stack = true,
		close = true,
	},

	["oh3"] = {
		label = "Orvis Helios 3",
		weight = 1000,
		stack = true,
		close = true,
	},

	["perche"] = {
		label = "Perche",
		weight = 1000,
		stack = true,
		close = true,
	},

	["breme"] = {
		label = "Breme",
		weight = 1000,
		stack = true,
		close = true,
	},

	["brochet "] = {
		label = "Brochet",
		weight = 1000,
		stack = true,
		close = true,
	},

	["calamars"] = {
		label = "Calamars",
		weight = 1000,
		stack = true,
		close = true,
	},

	["cannep"] = {
		label = "Canne a peche",
		weight = 1000,
		stack = true,
		close = true,
	},

	["criquets"] = {
		label = "Criquets",
		weight = 1000,
		stack = true,
		close = true,
	},

	["vers"] = {
		label = "Appats Vers",
		weight = 1000,
		stack = true,
		close = true,
	},

	["silure"] = {
		label = "Silure",
		weight = 1000,
		stack = true,
		close = true,
	},

	["moulinet"] = {
		label = "Moulinet",
		weight = 1000,
		stack = true,
		close = true,
	},

	["saumon"] = {
		label = "Saumon",
		weight = 1000,
		stack = true,
		close = true,
	},

	["gardon"] = {
		label = "Gardon",
		weight = 1000,
		stack = true,
		close = true,
	},

	["crevettes"] = {
		label = "Crevettes",
		weight = 1000,
		stack = true,
		close = true,
	},

	["kq_outfitbag"] = {
		label = "Sac",
		weight = 4,
		stack = true,
		close = true,
	},
	['porte_voiture'] = {
		label = 'Porte de voiture',
		weight = 900,
		stack = false,
		close = true,
		description = nil
	},
	['ferraille'] = {
		label = 'Ferraille',
		weight = 500,
		stack = true,
		close = true,
		description = nil
	},
	['pneu'] = {
		label = 'Pneu',
		weight = 750,
		stack = true,
		close = true,
		description = nil
	},
	['blowtorches'] = {
		label = 'Chalumeaux',
		weight = 350,
		stack = true,
		close = true,
	},

	["pochoncoke"] = {
		label = "Pochon de Coke",
		weight = 1000,
		stack = true,
		close = true,
	},

	["antique_coin"] = {
		label = "Pièce antique",
		weight = 1000,
		stack = true,
		close = true,
	},

	["vintage_wine"] = {
		label = "Vin millésimé",
		weight = 1000,
		stack = true,
		close = true,
	},

	["sapphire_earrings"] = {
		label = "Boucles d'oreilles en saphir",
		weight = 1000,
		stack = true,
		close = true,
	},

	["gold_bar"] = {
		label = "Lingot d'or",
		weight = 1000,
		stack = true,
		close = true,
	},

	["luxury_watch"] = {
		label = "Montre de luxe",
		weight = 1000,
		stack = true,
		close = true,
	},

	["gold_watch"] = {
		label = "Montre en or",
		weight = 1000,
		stack = true,
		close = true,
	},

	["silver_chain"] = {
		label = "Chaîne en argent",
		weight = 1000,
		stack = true,
		close = true,
	},

	["emerald_stone"] = {
		label = "Pierre d'émeraude",
		weight = 1000,
		stack = true,
		close = true,
	},

	["rare_painting"] = {
		label = "Peinture rare",
		weight = 1000,
		stack = true,
		close = true,
	},

	["diamond_ring"] = {
		label = "Bague en diamant",
		weight = 1000,
		stack = true,
		close = true,
	},

	["ananas"] = {
		label = "Ananas Juteux",
		weight = 1000,
		stack = true,
		close = true,
	},

	["anchois"] = {
		label = "Anchois",
		weight = 1000,
		stack = true,
		close = true,
	},

	["artichauts"] = {
		label = "Cœurs d'Artichaut",
		weight = 1000,
		stack = true,
		close = true,
	},

	["diavola"] = {
		label = "Pizza Diavola",
		weight = 1000,
		client = {
			status = { hunger = 700000, thirst = 700000 },
			anim = 'eating',
			prop = 'burger',
			usetime = 10000,
			notification = 'Tu manges une délicieuse Pizza'
		},
		stack = true,
		close = true,
	},

	["mozzarella"] = {
		label = "Mozzarella Fondante",
		weight = 1000,
		stack = true,
		close = true,
	},

	["basilic"] = {
		label = "Basilic Parfumé",
		weight = 1000,
		stack = true,
		close = true,
	},

	["epinards"] = {
		label = "Épinards de la Ferme",
		weight = 1000,
		stack = true,
		close = true,
	},

	["oignons"] = {
		label = "Oignons Croustillants",
		weight = 1000,
		stack = true,
		close = true,
	},

	["olives"] = {
		label = "Olives Noires",
		weight = 1000,
		stack = true,
		close = true,
	},

	['olives_traiter'] = {
		label = 'Olives traitées',
		weight = 1000,
	},

	["parmesan"] = {
		label = "Parmesan AOP",
		weight = 1000,
		stack = true,
		close = true,
	},

	["fontina"] = {
		label = "Fontina Fondante",
		weight = 1000,
		stack = true,
		close = true,
	},

	['fromage'] = {
		label = 'Fromage',
		weight = 1000,
	},

	['fromage_traiter'] = {
		label = 'Fromage traitées',
		weight = 1000,
	},

	["fromage_bleu"] = {
		label = "Bleu d'Auvergne",
		weight = 1000,
		stack = true,
		close = true,
	},

	["fromage_chevre"] = {
		label = "Chèvre Doux",
		weight = 1000,
		stack = true,
		close = true,
	},

	["buffalo"] = {
		label = "Pizza Buffalo",
		weight = 1000,
		client = {
			status = { hunger = 700000, thirst = 700000 },
			anim = 'eating',
			prop = 'burger',
			usetime = 10000,
			notification = 'Tu manges une délicieuse Pizza'
		},
		stack = true,
		close = true,
	},

	["calzone"] = {
		label = "Calzone",
		weight = 1000,
		client = {
			status = { hunger = 700000, thirst = 700000 },
			anim = 'eating',
			prop = 'burger',
			usetime = 10000,
			notification = 'Tu manges une délicieuse Pizza'
		},
		stack = true,
		close = true,
	},

	['sauce_tomate'] = {
		label = 'Sauce tomate',
		weight = 1000,
	},

	["poivrons"] = {
		label = "Poivrons Colorés",
		weight = 1000,
		stack = true,
		close = true,
	},

	["poulet"] = {
		label = "Poulet Rôti",
		weight = 1000,
		stack = true,
		close = true,
	},

	["carbonara"] = {
		label = "Pizza Carbonara",
		weight = 1000,
		client = {
			status = { hunger = 700000, thirst = 700000 },
			anim = 'eating',
			prop = 'burger',
			usetime = 10000,
			notification = 'Tu manges une délicieuse Pizza'
		},
		stack = true,
		close = true,
	},

	["ppepperoni"] = {
		label = "Pizza Pepperoni",
		weight = 1000,
		client = {
			status = { hunger = 700000, thirst = 700000 },
			anim = 'eating',
			prop = 'burger',
			usetime = 10000,
			notification = 'Tu manges une délicieuse Pizza'
		},
		stack = true,
		close = true,
	},

	["quatref"] = {
		label = "Pizza Quatre Fromages",
		weight = 1000,
		client = {
			status = { hunger = 700000, thirst = 700000 },
			anim = 'eating',
			prop = 'burger',
			usetime = 10000,
			notification = 'Tu manges une délicieuse Pizza'
		},
		stack = true,
		close = true,
	},

	["recette"] = {
		label = "Livre de recette",
		weight = 1000,
		stack = true,
		close = true,
	},

	["jambon"] = {
		label = "Jambon Fumé",
		weight = 1000,
		stack = true,
		close = true,
	},

	["ricotta"] = {
		label = "Ricotta Fraîche",
		weight = 1000,
		stack = true,
		close = true,
	},

	["champignons"] = {
		label = "Champignons Frais",
		weight = 1000,
		stack = true,
		close = true,
	},

	['champignons_traiter'] = {
		label = 'Champignons traitées',
		weight = 1000,
	},

	["sauce_buffalo"] = {
		label = "Sauce Buffalo Épicée",
		weight = 1000,
		stack = true,
		close = true,
	},

	["lardons"] = {
		label = "Lardons Fumés",
		weight = 1000,
		stack = true,
		close = true,
	},

	["saucisson_epice"] = {
		label = "Saucisson de Calabre",
		weight = 1000,
		stack = true,
		close = true,
	},

	["vegetarienne"] = {
		label = "Pizza Végétarienne",
		weight = 1000,
		client = {
			status = { hunger = 700000, thirst = 700000 },
			anim = 'eating',
			prop = 'burger',
			usetime = 10000,
			notification = 'Tu manges une délicieuse Pizza'
		},
		stack = true,
		close = true,
	},

	["margherita"] = {
		label = "Pizza Margherita",
		weight = 1000,
		client = {
			status = { hunger = 700000, thirst = 700000 },
			anim = 'eating',
			prop = 'burger',
			usetime = 10000,
			notification = 'Tu manges un delicieux burger'
		},
		stack = true,
		close = true,
	},

	["sicilienne"] = {
		label = "Pizza Sicilienne",
		weight = 1000,
		client = {
			status = { hunger = 700000, thirst = 700000 },
			anim = 'eating',
			prop = 'burger',
			usetime = 10000,
			notification = 'Tu manges une délicieuse Pizza'
		},
		stack = true,
		close = true,
	},

	["piments"] = {
		label = "Piments Forts",
		weight = 1000,
		stack = true,
		close = true,
	},

	["hawaienne"] = {
		label = "Pizza Hawaïenne",
		weight = 1000,
		client = {
			status = { hunger = 700000, thirst = 700000 },
			anim = 'eating',
			prop = 'burger',
			usetime = 10000,
			notification = 'Tu manges une délicieuse Pizza'
		},
		stack = true,
		close = true,
	},

	["capres"] = {
		label = "Câpres Marinées",
		weight = 1000,
		stack = true,
		close = true,
	},

	["oeuf"] = {
		label = "Œuf Fermier",
		weight = 1000,
		stack = true,
		close = true,
	},

	["creme_fraiche"] = {
		label = "Crème Fraîche Onctueuse",
		weight = 1000,
		stack = true,
		close = true,
	},

	["gorgonzola"] = {
		label = "Gorgonzola Intense",
		weight = 1000,
		stack = true,
		close = true,
	},

	["pepperoni"] = {
		label = "Pepperoni Piquant",
		weight = 1000,
		stack = true,
		close = true,
	},

	["patee"] = {
		label = "Pate à Pizza",
		weight = 1000,
		stack = true,
		close = true,
	},
	['police_scanner'] = {
		label = 'Tablette Assurance',
		weight = 1000,
		stack = true,
		close = true,
		description = 'Vérifier lassurance dun véhicule',
	},
	['drugs_ticket'] = {
		label = 'Tickets JO',
		weight = 200,
		description = "Tickets à gratter.",
		stack = true,
	},
	['goal_ticket'] = {
		label = 'Ticket Goal',
		weight = 200,
		description = "Tickets à gratter.",
		stack = true,
	},
	['jackpot_ticket'] = {
		label = 'Tickets Jackpot',
		weight = 200,
		description = "Tickets à gratter.",
		stack = true,
	},
	['bingo_ticket'] = {
		label = 'Tickets Bingo',
		weight = 200,
		description = "Tickets à gratter.",
		stack = true,
	},
	['bank_ticket'] = {
		label = 'Tickets Jackpot',
		weight = 200,
		description = "Tickets à gratter.",
		stack = true,
	},
	['drugs_ticket'] = {
		label = 'Tickets JO',
		weight = 200,
		description = "Tickets à gratter.",
		stack = true,
	},

	['spray'] = {
		label = 'Spray',
		weight = 250,
		close = true,
		consume = 0,
		client = {},
		server = {
			export = 'rcore_spray.spray',
		},
	},

	['spray_remover'] = {
		label = 'Spray Nettoyant',
		weight = 250,
		close = true,
		consume = 0,
		client = {},
		server = {
			export = 'rcore_spray.spray_remover',
		},
	},

	["weapon_paintball"] = {
		label = "Paintball",
		weight = 1000,
		stack = false, -- généralement false pour une arme
		close = true,
		client = {
			export = "ox_inventory:useWeapon", -- permet à ox de gérer l'arme
			event = "ox_inventory:useWeapon"
		}
	},

	["advancedrifle"] = {
		label = "CTAR-21",
		weight = 1000,
		stack = true,
		close = true,
	},

	["airpods"] = {
		label = "Airpords",
		weight = 1000,
		stack = true,
		close = true,
	},

	["appistol"] = {
		label = "Colt SCAMP",
		weight = 1000,
		stack = true,
		close = true,
	},

	["assaultrifle"] = {
		label = "AK 47",
		weight = 1000,
		stack = true,
		close = true,
	},

	["assaultshotgun"] = {
		label = "UTAS UTS15",
		weight = 1000,
		stack = true,
		close = true,
	},

	["assaultsmg"] = {
		label = "Magpul PDR",
		weight = 1000,
		stack = true,
		close = true,
	},

	["autoshotgun"] = {
		label = "AA12",
		weight = 1000,
		stack = true,
		close = true,
	},

	["bag"] = {
		label = "Sac",
		weight = 1000,
		stack = true,
		close = true,
	},

	["ball"] = {
		label = "ball",
		weight = 1000,
		stack = true,
		close = true,
	},

	["ball_ammo"] = {
		label = "ball_ammo",
		weight = 1000,
		stack = true,
		close = true,
	},

	["bar"] = {
		label = "Bar",
		weight = 1000,
		stack = true,
		close = true,
	},

	["bat"] = {
		label = "Baseball Bat",
		weight = 1000,
		stack = true,
		close = true,
	},

	["battleaxe"] = {
		label = "Battle Axe",
		weight = 1000,
		stack = true,
		close = true,
	},

	["biere"] = {
		label = "Bière",
		weight = 1000,
		stack = true,
		close = true,
	},

	["ble"] = {
		label = "Blé",
		weight = 1000,
		stack = true,
		close = true,
	},

	["blond_seche"] = {
		label = "Tabac Blond séché",
		weight = 1000,
		stack = true,
		close = true,
	},

	["blowpipe"] = {
		label = "Chalumeaux",
		weight = 1000,
		stack = true,
		close = true,
	},

	["bottle"] = {
		label = "Bottle",
		weight = 1000,
		stack = true,
		close = true,
	},

	["bouteille_vin"] = {
		label = "Bouteille de Vin",
		weight = 1000,
		stack = true,
		close = true,
	},

	["bouteilledechampagne"] = {
		label = "Bouteille de champagne",
		weight = 1000,
		stack = true,
		close = true,
	},

	["bouteilleV"] = {
		label = "Bouteille vide",
		weight = 1000,
		stack = true,
		close = true,
	},

	["bouteillevinblanc"] = {
		label = "Bouteille de vin blanc",
		weight = 1000,
		stack = true,
		close = true,
	},

	["bouteillevinrouge"] = {
		label = "Bouteille de vin rouge",
		weight = 1000,
		stack = true,
		close = true,
	},

	["brownie"] = {
		label = "Brownie",
		weight = 1000,
		stack = true,
		close = true,
	},

	["brun_seche"] = {
		label = "Tabac Brun séché",
		weight = 1000,
		stack = true,
		close = true,
	},

	["bullpuprifle"] = {
		label = "Type 86-S",
		weight = 1000,
		stack = true,
		close = true,
	},

	["bullpupshotgun"] = {
		label = "Kel-Tec KSG",
		weight = 1000,
		stack = true,
		close = true,
	},

	["c4_bomb"] = {
		label = "C4",
		weight = 1000,
		stack = true,
		close = true,
	},

	["cafe"] = {
		label = "Café",
		weight = 1000,
		stack = true,
		close = true,
	},

	["canneapeche"] = {
		label = "Canne a peche",
		weight = 1000,
		stack = true,
		close = true,
	},

	["caprisun"] = {
		label = "Capri Sun",
		weight = 1000,
		stack = true,
		close = true,
	},

	["capuchino"] = {
		label = "Capuchino",
		weight = 1000,
		stack = true,
		close = true,
	},

	["carbinerifle"] = {
		label = "M4A1",
		weight = 1,
		stack = true,
		close = true,
	},

	["carokit"] = {
		label = "Kit carosserie",
		weight = 1000,
		stack = true,
		close = true,
	},

	["carteidentite"] = {
		label = "Carte Indentité",
		weight = 1000,
		stack = true,
		close = true,
	},

	["cartebanque"] = {
		label = "Carte de Banque",
		weight = 1000,
		stack = true,
		close = true,
	},

	["cartebijouterie"] = {
		label = "Carte de Bijouterie",
		weight = 1000,
		stack = true,
		close = true,
	},

	["cartesim"] = {
		label = "Carte Sim",
		weight = 1000,
		stack = true,
		close = true,
	},

	["champagne"] = {
		label = "Champagne",
		weight = 1000,
		stack = true,
		close = true,
	},

	["cheescake"] = {
		label = "Cheesecake",
		weight = 1000,
		stack = true,
		close = true,
	},

	["cheeseburger"] = {
		label = "Cheese Burger",
		weight = 1000,
		stack = true,
		close = true,
	},

	["chocolatchaud"] = {
		label = "Chocolat Chaud",
		weight = 1000,
		stack = true,
		close = true,
	},

	["cigarrette"] = {
		label = "Cigarrette",
		weight = 1000,
		stack = true,
		close = true,
	},

	["classea"] = {
		label = "Billet Classe Affaire",
		weight = 1000,
		stack = true,
		close = true,
	},

	["classeeco"] = {
		label = "Billet Classe Economique",
		weight = 1000,
		stack = true,
		close = true,
	},

	["classeep"] = {
		label = "Billet Classe Economique Premium",
		weight = 1000,
		stack = true,
		close = true,
	},

	["classep"] = {
		label = "Billet Premiere Classe",
		weight = 1000,
		stack = true,
		close = true,
	},

	["coke_pooch"] = {
		label = "Pochon de coke",
		weight = 1000,
		stack = true,
		close = true,
	},

	["colis_pooch"] = {
		label = "Colis Confirmé [DOUANE]",
		weight = 1000,
		stack = true,
		close = true,
	},

	["combatmg"] = {
		label = "M249E1",
		weight = 1000,
		stack = true,
		close = true,
	},

	["combatpdw"] = {
		label = "SIG Sauer MPX",
		weight = 1000,
		stack = true,
		close = true,
	},

	["combatpistol"] = {
		label = "Sig Sauer P228",
		weight = 1000,
		stack = true,
		close = true,
	},

	["compactrifle"] = {
		label = "Micro Draco AK Pistol",
		weight = 1000,
		stack = true,
		close = true,
	},

	["crowbar"] = {
		label = "Crow Bar",
		weight = 1000,
		stack = true,
		close = true,
	},

	["cutter"] = {
		label = "Cutter",
		weight = 1000,
		stack = true,
		close = true,
	},

	["dagger"] = {
		label = "Dagger",
		weight = 1000,
		stack = true,
		close = true,
	},

	["dbshotgun"] = {
		label = "Zabala short-barreled side-by-side shotgun",
		weight = 1000,
		stack = true,
		close = true,
	},


	["desperados"] = {
		label = "Desperados",
		weight = 1000,
		stack = true,
		close = true,
	},

	["donut"] = {
		label = "Donut",
		weight = 1000,
		stack = true,
		close = true,
	},

	["dopebag"] = {
		label = "Pochon vide",
		weight = -1,
		stack = true,
		close = true,
	},

	["dorade"] = {
		label = "Dorade",
		weight = 1000,
		stack = true,
		close = true,
	},

	["doublecheese"] = {
		label = "Double Cheese",
		weight = 1000,
		stack = true,
		close = true,
	},

	['drill'] = {
		label = 'Perçeuse',
		weight = 160,
	},


	["drugscales"] = {
		label = "Balance",
		weight = -1,
		stack = true,
		close = true,
	},

	["expresso"] = {
		label = "Expresso",
		weight = 1000,
		stack = true,
		close = true,
	},

	["fabricationM"] = {
		label = "Matériaux de Fabrications",
		weight = 1000,
		stack = true,
		close = true,
	},

	["farine"] = {
		label = "Farine",
		weight = 1000,
		stack = true,
		close = true,
	},

	["fireextinguisher_ammo"] = {
		label = "fireextinguisher_ammo",
		weight = 1000,
		stack = true,
		close = true,
	},

	["fish"] = {
		label = "Poisson",
		weight = 1000,
		stack = true,
		close = true,
	},

	["fixkit"] = {
		label = "Kit réparation",
		weight = 1000,
		stack = true,
		close = true,
	},

	["flare_ammo"] = {
		label = "Flares",
		weight = 100,
		stack = true,
		close = true,
	},

	["frite"] = {
		label = "Frite",
		weight = 1000,
		stack = true,
		close = true,
	},

	["fritecru"] = {
		label = "Frites Surgélé",
		weight = 1000,
		stack = true,
		close = true,
	},

	["frites"] = {
		label = "Frites",
		weight = 1000,
		stack = true,
		close = true,
	},

	["fritesfritecru"] = {
		label = "Frites surgelé",
		weight = 1000,
		stack = true,
		close = true,
	},

	["fruitshoot"] = {
		label = "Fruit Shoot",
		weight = 1000,
		stack = true,
		close = true,
	},

	["armor"] = {
		label = "Kevlar",
		weight = 1000,
		stack = true,
		close = true,
	},

	["gallette"] = {
		label = "Gallette",
		weight = 1000,
		stack = true,
		close = true,
	},

	["gasmask"] = {
		label = "Masque à Gaz",
		weight = 1000,
		stack = true,
		close = true,
	},

	["gitanes"] = {
		label = "Gitanes",
		weight = 1000,
		stack = true,
		close = true,
	},

	["golfclub"] = {
		label = "Golf Club",
		weight = 1000,
		stack = true,
		close = true,
	},

	["gusenberg"] = {
		label = "M1928A1 Thompson SMG",
		weight = 1000,
		stack = true,
		close = true,
	},

	['hack_usb'] = {
		label = 'Hack USB',
		weight = 160,
	},
	['rope'] = {
		label = 'Rope',
		weight = 160,
	},


	["hacking_laptop"] = {
		label = "Hacking Laptop",
		weight = 1000,
		stack = true,
		close = true,
	},

	["hammer"] = {
		label = "Hammer",
		weight = 1000,
		stack = true,
		close = true,
	},

	["hatchet"] = {
		label = "hatchet",
		weight = 1000,
		stack = true,
		close = true,
	},

	["heavypistol"] = {
		label = "EWB 1911",
		weight = 1000,
		stack = true,
		close = true,
	},

	["heavyshotgun"] = {
		label = "Saiga12K",
		weight = 1000,
		stack = true,
		close = true,
	},

	["highgradefemaleseed"] = {
		label = "Graine de weed femelle +",
		weight = -1,
		stack = true,
		close = true,
	},

	["highgradefert"] = {
		label = "Engrais de haute qualité",
		weight = -1,
		stack = true,
		close = true,
	},

	["highgrademaleseed"] = {
		label = "Graine de dope mâle +",
		weight = 1000,
		stack = true,
		close = true,
	},

	["icepack"] = {
		label = "Ice Pack",
		weight = 1000,
		stack = true,
		close = true,
	},

	["ketchup"] = {
		label = "sachet de ketchup",
		weight = 1000,
		stack = true,
		close = true,
	},

	["ketchup_pooch"] = {
		label = "Caisse de ketchup",
		weight = 1000,
		stack = true,
		close = true,
	},

	["key1"] = {
		label = "Clé 1",
		weight = 1000,
		stack = true,
		close = true,
	},

	["key2"] = {
		label = "Clé 2",
		weight = 1000,
		stack = true,
		close = true,
	},

	["keys_master_key"] = {
		label = "Master Key",
		weight = 1,
		stack = true,
		close = true,
	},

	["keys_master_key_single_use"] = {
		label = "Master Key (Single Use)",
		weight = 1,
		stack = true,
		close = true,
	},

	["keys_missionrow_pd_front"] = {
		label = "Mission Row PD Key (Front)",
		weight = 1,
		stack = true,
		close = true,
	},

	["knife"] = {
		label = "Knife",
		weight = 1000,
		stack = true,
		close = true,
	},

	["knuckle"] = {
		label = "Knuckledusters",
		weight = 1000,
		stack = true,
		close = true,
	},

	["laptop"] = {
		label = "Ordinateur Portable",
		weight = 1000,
		stack = true,
		close = true,
	},

	["LaptopHack"] = {
		label = "Ordinateur Hacker",
		weight = 1000,
		stack = true,
		close = true,
	},

	["ldb"] = {
		label = "Carton Chronopost",
		weight = 1000,
		stack = true,
		close = true,
	},

	["leather_a"] = {
		label = "Cuir",
		weight = 1000,
		stack = true,
		close = true,
	},

	["lieu"] = {
		label = "Lieu",
		weight = 1000,
		stack = true,
		close = true,
	},

	["lighter"] = {
		label = "Briquet",
		weight = 1000,
		stack = true,
		close = true,
	},

	["lockpickv2"] = {
		label = "Lockpick (V2)",
		weight = 1000,
		stack = true,
		close = true,
	},

	["lowgradefemaleseed"] = {
		label = "Graine de weed femelle",
		weight = 1000,
		stack = true,
		close = true,
	},

	["lowgradefert"] = {
		label = "Engrais de basse qualité",
		weight = 1000,
		stack = true,
		close = true,
	},

	["lowgrademaleseed"] = {
		label = "Graine de weed mâle",
		weight = 1000,
		stack = true,
		close = true,
	},

	["machete"] = {
		label = "machete",
		weight = 1000,
		stack = true,
		close = true,
	},

	["machinepistol"] = {
		label = "TEC-9",
		weight = 1,
		stack = true,
		close = true,
	},

	["macro"] = {
		label = "Macro",
		weight = 1000,
		stack = true,
		close = true,
	},

	["marksmanpistol"] = {
		label = "Thompson-Center Contender G2",
		weight = 1,
		stack = true,
		close = true,
	},

	["marlboro"] = {
		label = "Marlboro",
		weight = 1000,
		stack = true,
		close = true,
	},

	["meat_a"] = {
		label = "Viande",
		weight = 1000,
		stack = true,
		close = true,
	},

	["meth"] = {
		label = "Meth",
		weight = 1000,
		stack = true,
		close = true,
	},

	["meth_pooch"] = {
		label = "Pochon de meth",
		weight = 1000,
		stack = true,
		close = true,
	},

	["mg"] = {
		label = "PKP Pecheneg",
		weight = 1,
		stack = true,
		close = true,
	},

	["mg_ammo"] = {
		label = "MG Ammo",
		weight = 1,
		stack = true,
		close = true,
	},

	["mg_clip"] = {
		label = "Chargeur de MG",
		weight = 1,
		stack = true,
		close = true,
	},

	["microsmg"] = {
		label = "Micro SMG",
		weight = 1,
		stack = true,
		close = true,
	},

	["minismg"] = {
		label = "Skorpion Vz. 61",
		weight = 1,
		stack = true,
		close = true,
	},

	["molotov"] = {
		label = "Molotov Cocktail",
		weight = 1,
		stack = true,
		close = true,
	},

	["molotov_ammo"] = {
		label = "molotov_ammo",
		weight = 1,
		stack = true,
		close = true,
	},

	["muffin"] = {
		label = "Muffin",
		weight = 1000,
		stack = true,
		close = true,
	},

	["necklace"] = {
		label = "Collier",
		weight = 1000,
		stack = true,
		close = true,
	},

	["nightstick"] = {
		label = "ASP Baton",
		weight = 1000,
		stack = true,
		close = true,
	},

	["nuggets"] = {
		label = "Nuggets",
		weight = 1000,
		stack = true,
		close = true,
	},

	["nuggetscru"] = {
		label = "Nuggets Cru",
		weight = 1000,
		stack = true,
		close = true,
	},

	["pain_chaud"] = {
		label = "Pain Chaud",
		weight = 1000,
		stack = true,
		close = true,
	},

	["painchoco"] = {
		label = "Pain au chocolat",
		weight = 1000,
		stack = true,
		close = true,
	},

	["paintinge"] = {
		label = "Paintinge",
		weight = 1000,
		stack = true,
		close = true,
	},

	["paintingf"] = {
		label = "Paintingf",
		weight = 3,
		stack = true,
		close = true,
	},

	["paintingg"] = {
		label = "Painting",
		weight = 3,
		stack = true,
		close = true,
	},

	["paintingh"] = {
		label = "Paintingh",
		weight = 3,
		stack = true,
		close = true,
	},

	["paintingi"] = {
		label = "Paintingi",
		weight = 3,
		stack = true,
		close = true,
	},

	["paintingj"] = {
		label = "Paintingj",
		weight = 3,
		stack = true,
		close = true,
	},

	["pastabox"] = {
		label = "Pasta Box",
		weight = 1000,
		stack = true,
		close = true,
	},

	["petrolcan"] = {
		label = "Petrol Can",
		weight = 1000,
		stack = true,
		close = true,
	},

	["pistol"] = {
		label = "Colt M1911",
		weight = 1,
		stack = true,
		close = true,
	},

	["pistol_ammo"] = {
		label = "Pistol Ammo",
		weight = 1,
		stack = true,
		close = true,
	},

	["pistol_clip"] = {
		label = "Chargeur de Pistolet",
		weight = 1,
		stack = true,
		close = true,
	},

	["pistol50"] = {
		label = "Desert Eagle",
		weight = 1,
		stack = true,
		close = true,
	},

	["plantpot"] = {
		label = "Pot de plante",
		weight = 1000,
		stack = true,
		close = true,
	},

	["poolcue"] = {
		label = "pool cue",
		weight = 1000,
		stack = true,
		close = true,
	},

	["potatoes"] = {
		label = "Potatoes",
		weight = 1000,
		stack = true,
		close = true,
	},

	["potatoescru"] = {
		label = "Potatoes Surgélé",
		weight = 1,
		stack = true,
		close = true,
	},

	["pouletdroifcongeler"] = {
		label = "Poulet Cru",
		weight = -1,
		stack = true,
		close = true,
	},


	["pumpshotgun"] = {
		label = "Remington 870",
		weight = 1,
		stack = true,
		close = true,
	},

	["purifiedwater"] = {
		label = "Eau purifiée",
		weight = -1,
		stack = true,
		close = true,
	},

	["raie"] = {
		label = "Raie",
		weight = 1,
		stack = true,
		close = true,
	},

	["raisin"] = {
		label = "Raisin",
		weight = 1000,
		stack = true,
		close = true,
	},

	["vintagepistol"] = {
		label = "FN Model 1910",
		weight = 1,
		stack = true,
		close = true,
	},

	["wateringcan"] = {
		label = "Arrosoir",
		weight = -1,
		stack = true,
		close = true,
	},

	["weed"] = {
		label = "Weed",
		weight = 1000,
		stack = true,
		close = true,
	},

	["weed_gofast"] = {
		label = "Weed (GoFast)",
		weight = 1,
		stack = true,
		close = true,
	},

	["coke_gofast"] = {
		label = "Coke (GoFast)",
		weight = 1,
		stack = true,
		close = true,
	},

	["meth_gofast"] = {
		label = "Meth (GoFast)",
		weight = 1,
		stack = true,
		close = true,
	},

	["crack"] = {
		label = "Crack",
		weight = 1000,
		stack = true,
		close = true,
	},

	["pochoncrack"] = {
		label = "Pochon de Crack",
		weight = 1000,
		stack = true,
		close = true,
	},

	["weed_pooch"] = {
		label = "Pochon de weed",
		weight = 1000,
		stack = true,
		close = true,
	},

	["revolver"] = {
		label = "Taurus Raging Bull",
		weight = 1,
		stack = true,
		close = true,
	},

	["rifle_ammo"] = {
		label = "Rifle Ammo",
		weight = 1,
		stack = true,
		close = true,
	},

	["rifle_clip"] = {
		label = "Chargeur de fusil assault",
		weight = 1,
		stack = true,
		close = true,
	},

	["ring"] = {
		label = "Bague",
		weight = 1000,
		stack = true,
		close = true,
	},

	["rolex"] = {
		label = "Rolex",
		weight = 1000,
		stack = true,
		close = true,
	},

	["sandwitch"] = {
		label = "Sandwitch",
		weight = 1000,
		stack = true,
		close = true,
	},

	["sardine"] = {
		label = "Sardine",
		weight = 1000,
		stack = true,
		close = true,
	},

	["sawnoffshotgun"] = {
		label = "Mossberg 500",
		weight = 1000,
		stack = true,
		close = true,
	},

	["sdb"] = {
		label = "Palette de Cartons",
		weight = 1000,
		stack = true,
		close = true,
	},

	["shotgun_ammo"] = {
		label = "Shotgun Ammo",
		weight = 1,
		stack = true,
		close = true,
	},

	["shotgun_clip"] = {
		label = "Chargeur de fusil a pompe",
		weight = 1000,
		stack = true,
		close = true,
	},

	["smg"] = {
		label = "MP5A3",
		weight = 1,
		stack = true,
		close = true,
	},

	["smg_ammo"] = {
		label = "SMG Ammo",
		weight = 1,
		stack = true,
		close = true,
	},

	["smg_clip"] = {
		label = "Chargeur de SMG",
		weight = 1,
		stack = true,
		close = true,
	},

	["smokegrenade"] = {
		label = "smoke grenade",
		weight = 1,
		stack = true,
		close = true,
	},

	["smokegrenade_ammo"] = {
		label = "smokegrenade_ammo",
		weight = 1,
		stack = true,
		close = true,
	},

	["snspistol"] = {
		label = "H&K P7",
		weight = 1,
		stack = true,
		close = true,
	},

	["specialcarbine"] = {
		label = "H&K G36C",
		weight = 1,
		stack = true,
		close = true,
	},

	["steak"] = {
		label = "Steak haché",
		weight = 1000,
		stack = true,
		close = true,
	},

	['bomb'] = {
		label = 'Bombe',
		weight = 160,
	},


	["stickybomb_ammo"] = {
		label = "stickybomb_ammo",
		weight = 1,
		stack = true,
		close = true,
	},

	["stungun"] = {
		label = "X26 Taser",
		weight = 1,
		stack = true,
		close = true,
	},

	["stungun_ammo"] = {
		label = "Stungun Ammo",
		weight = 1,
		stack = true,
		close = true,
	},

	["switchblade"] = {
		label = "Switchblade",
		weight = 1,
		stack = true,
		close = true,
	},

	["tabac_blond"] = {
		label = "Tabac Blond",
		weight = 1000,
		stack = true,
		close = true,
	},

	["tabac_brun"] = {
		label = "Tabac Brun",
		weight = 1000,
		stack = true,
		close = true,
	},

	["telephone"] = {
		label = "Téléphone",
		weight = 1,
		stack = true,
		close = true,
	},

	["thermite"] = {
		label = "Thermite",
		weight = 1,
		stack = true,
		close = true,
	},

	["thermite_bomb"] = {
		label = "Bombe",
		weight = 3,
		stack = true,
		close = true,
	},

	["thon"] = {
		label = "Thon",
		weight = 1000,
		stack = true,
		close = true,
	},

	["trimmedweed"] = {
		label = "Weed coupé",
		weight = -1,
		stack = true,
		close = true,
	},

	["truelle"] = {
		label = "Truelle",
		weight = 1000,
		stack = true,
		close = true,
	},

	["vanBottle"] = {
		label = "vanBottle",
		weight = 1000,
		stack = true,
		close = true,
	},

	["vanDiamond"] = {
		label = "vanDiamond",
		weight = 2,
		stack = true,
		close = true,
	},

	["vanNecklace"] = {
		label = "vanNecklace",
		weight = 2,
		stack = true,
		close = true,
	},

	["vanPanther"] = {
		label = "vanPanther",
		weight = 2,
		stack = true,
		close = true,
	},

	["vanPogo"] = {
		label = "vanPogo",
		weight = 2,
		stack = true,
		close = true,
	},

	["vingtnuggets"] = {
		label = "Boite de 20 Nuggets",
		weight = 1000,
		stack = true,
		close = true,
	},

	["vinnoir"] = {
		label = "Vin noir",
		weight = 1000,
		stack = true,
		close = true,
	},

	["vinrouge"] = {
		label = "Vin Rouge",
		weight = 1000,
		stack = true,
		close = true,
	},
	['boombox_white_large'] = {
		label = 'Large Boombox (White)',
		weight = 1000,
	},
	['boombox_red_large'] = {
		label = 'Large Boombox (Red)',
		weight = 1000,
	},
	['boombox_purple_large'] = {
		label = 'Large Boombox (Purple)',
		weight = 1000,
	},
	['boombox_pink_large'] = {
		label = 'Large Boombox (Pink)',
		weight = 1000,
	},
	['boombox_orange_large'] = {
		label = 'Large Boombox (Orange)',
		weight = 1000,
	},
	['boombox_green_large'] = {
		label = 'Large Boombox (Green)',
		weight = 1000,
	},
	['boombox_blue_large'] = {
		label = 'Large Boombox (Blue)',
		weight = 1000,
	},

	['boombox_white_medium'] = {
		label = 'Medium Boombox (White)',
		weight = 1000,
	},
	['boombox_red_medium'] = {
		label = 'Medium Boombox (Red)',
		weight = 1000,
	},
	['boombox_purple_medium'] = {
		label = 'Medium Boombox (Purple)',
		weight = 1000,
	},
	['boombox_pink_medium'] = {
		label = 'Medium Boombox (Pink)',
		weight = 1000,
	},
	['boombox_orange_medium'] = {
		label = 'Medium Boombox (Orange)',
		weight = 1000,
	},
	['boombox_green_medium'] = {
		label = 'Medium Boombox (Green)',
		weight = 1000,
	},
	['boombox_blue_medium'] = {
		label = 'Medium Boombox (Blue)',
		weight = 1000,
	},

	['boombox_white_small'] = {
		label = 'Small Boombox (White)',
		weight = 1000,
	},
	['boombox_red_small'] = {
		label = 'Small Boombox (Red)',
		weight = 1000,
	},
	['boombox_purple_small'] = {
		label = 'Small Boombox (Purple)',
		weight = 1000,
	},
	['boombox_pink_small'] = {
		label = 'Small Boombox (Pink)',
		weight = 1000,
	},
	['boombox_orange_small'] = {
		label = 'Small Boombox (Orange)',
		weight = 1000,
	},
	['boombox_green_small'] = {
		label = 'Small Boombox (Green)',
		weight = 1000,
	},
	['boombox_blue_small'] = {
		label = 'Small Boombox (Blue)',
		weight = 1000,
	},

	["cigarette"] = {
		label = "Cigarrette",
		weight = 1000,
		stack = true,
		close = true,
	},

	['boombox'] = {
		label = 'Boombox',
		weight = 1000,
	},

	["ancient_key"] = {
		label = "Clé ancienne",
		weight = 1000,
		stack = true,
		close = true,
	},

	["earring"] = {
		label = "Boucle d'oreille",
		weight = 1000,
		stack = true,
		close = true,
	},

	["camera"] = {
		label = "Appareil photo",
		weight = 1000,
		stack = true,
		close = true,
	},

	["canette"] = {
		label = "Canette",
		weight = 1000,
		stack = true,
		close = true,
	},

	["coin"] = {
		label = "Vieille pièce de monnaie",
		weight = 1000,
		stack = true,
		close = true,
	},

	["medal"] = {
		label = "Médaille",
		weight = 1000,
		stack = true,
		close = true,
	},

	["pocket_watch"] = {
		label = "Montre de poche",
		weight = 1000,
		stack = true,
		close = true,
	},

	["silver_ring"] = {
		label = "Bague en argent",
		weight = 1000,
		stack = true,
		close = true,
	},

	["spoon"] = {
		label = "Cuillère",
		weight = 1000,
		stack = true,
		close = true,
	},

	["cufflinks"] = {
		label = "Boutons de manchette",
		weight = 1000,
		stack = true,
		close = true,
	},

	["ddm"] = {
		label = "Détecteur de métaux",
		weight = 1000,
		stack = true,
		close = true,
	},

	["bracelet"] = {
		label = "Bracelet",
		weight = 1000,
		stack = true,
		close = true,
	},

	["coin_silver"] = {
		label = "Pièce en argent",
		weight = 1000,
		stack = true,
		close = true,
	},

	["sunglasses"] = {
		label = "Lunettes de soleil",
		weight = 1000,
		stack = true,
		close = true,
	},

	["old_ring"] = {
		label = "Vieille bague",
		weight = 1000,
		stack = true,
		close = true,
	},

	["toy_car"] = {
		label = "Voiture jouet",
		weight = 1000,
		stack = true,
		close = true,
	},

	["key"] = {
		label = "Clé",
		weight = 1,
		stack = true,
		close = true,
	},

	["compass"] = {
		label = "Boussole",
		weight = 1000,
		stack = true,
		close = true,
	},

	['tuna'] = {
		label = 'Thon',
		weight = 1000,
		stack = true,
		close = false,
	},

	['salmon'] = {
		label = 'Saumon',
		weight = 1000,
		stack = true,
		close = false,
	},

	['trout'] = {
		label = 'Truites',
		weight = 1000,
		stack = true,
		close = false,
	},

	['anchovy'] = {
		label = 'Anchois',
		weight = 1000,
		stack = true,
		close = false,
	},

	['fishbait'] = {
		label = 'Appat',
		weight = 1000,
		stack = true,
		close = false,
	},

	['fishingrod'] = {
		label = 'Canne à Pêche',
		weight = 1000,
		stack = true,
		close = true,
	},

	['copper'] = {
		label = 'Cuivre',
		weight = 1000,
		stack = true,
		close = false,
	},

	['gold'] = {
		label = 'Or',
		weight = 1000,
		stack = false,
		close = false,
	},

	['iron'] = {
		label = 'Fer',
		weight = 1000,
		stack = true,
		close = false,
	},

	['steel'] = {
		label = 'Acier',
		weight = 1000,
		stack = true,
		close = false,
	},

	['emerald'] = {
		label = 'Emeraude',
		weight = 1000,
		stack = true,
		close = false,
	},

	['pickaxe'] = {
		label = 'Pioche',
		weight = 1000,
		stack = false,
		close = false,
	},

	["diamond"] = {
		label = "Diamant",
		weight = 1000,
		stack = true,
		close = true,
	},

	["fauteuil_roulant"] = {
		label = "Fauteuil Roulant",
		weight = 1000,
		stack = true,
		close = true,
	},

	["tomate"] = {
		label = "Tomate Fraîche",
		weight = 1,
		stack = true,
		close = true,
	},

	["alive_chicken"] = {
		label = "Living chicken",
		weight = 1,
		stack = true,
		close = true,
	},

	["cannabis"] = {
		label = "Cannabis",
		weight = 3,
		stack = true,
		close = true,
	},

	["carotool"] = {
		label = "Tools",
		weight = 2,
		stack = true,
		close = true,
	},

	["clothe"] = {
		label = "Cloth",
		weight = 1,
		stack = true,
		close = true,
	},

	["cutted_wood"] = {
		label = "Cut wood",
		weight = 1,
		stack = true,
		close = true,
	},

	["essence"] = {
		label = "Gas",
		weight = 1,
		stack = true,
		close = true,
	},

	["fabric"] = {
		label = "Fabric",
		weight = 1,
		stack = true,
		close = true,
	},

	["fixtool"] = {
		label = "Repair Tools",
		weight = 2,
		stack = true,
		close = true,
	},

	["gazbottle"] = {
		label = "Gas Bottle",
		weight = 2,
		stack = true,
		close = true,
	},

	["marijuana"] = {
		label = "Marijuana",
		weight = 2,
		stack = true,
		close = true,
	},

	["packaged_chicken"] = {
		label = "Chicken fillet",
		weight = 1,
		stack = true,
		close = true,
	},

	["packaged_plank"] = {
		label = "Packaged wood",
		weight = 1,
		stack = true,
		close = true,
	},

	["petrol"] = {
		label = "Oil",
		weight = 1,
		stack = true,
		close = true,
	},

	["petrol_raffin"] = {
		label = "Processed oil",
		weight = 1,
		stack = true,
		close = true,
	},

	["slaughtered_chicken"] = {
		label = "Slaughtered chicken",
		weight = 1,
		stack = true,
		close = true,
	},

	["stone"] = {
		label = "Stone",
		weight = 1,
		stack = true,
		close = true,
	},

	["washed_stone"] = {
		label = "Washed stone",
		weight = 1,
		stack = true,
		close = true,
	},

	["wood"] = {
		label = "Wood",
		weight = 1,
		stack = true,
		close = true,
	},

	["wool"] = {
		label = "Wool",
		weight = 1,
		stack = true,
		close = true,
	},

	["basketball"] = {
		label = "Basketball",
		weight = 0,
		stack = true,
		close = true,
	},

	["wrap"] = {
		label = "Wrap",
		weight = 1,
		stack = true,
		close = true,
	},

	["wrench"] = {
		label = "wrench",
		weight = 1,
		stack = true,
		close = true,
	},

	["fanta"] = {
		label = "Fanta",
		weight = 1,
		stack = true,
		close = true,
	},

	["icetea"] = {
		label = "Ice Tea",
		weight = 1,
		stack = true,
		close = true,
	},

	["ptitwrap"] = {
		label = "Petit wrap",
		weight = -1,
		stack = true,
		close = true,
	},

	["ptwrap"] = {
		label = "Galette",
		weight = -1,
		stack = true,
		close = true,
	},

	["sprite"] = {
		label = "Sprite",
		weight = 1,
		stack = true,
		close = true,
	},

	["12v_battery"] = {
		label = "Batterie de voiture",
		weight = 1,
		stack = true,
		close = true,
	},

	["carte_banque"] = {
		label = "Carte bancaire",
		weight = 1,
		stack = true,
		close = true,
	},

	["anchois"] = {
		label = "Anchois",
		weight = 1,
		stack = true,
		close = true,
	},

	["ancient_key"] = {
		label = "Clé ancienne",
		weight = 1,
		stack = true,
		close = true,
	},

	["antique_coin"] = {
		label = "Pièce antique",
		weight = 1,
		stack = true,
		close = true,
	},

	["appistol"] = {
		label = "Colt SCAMP",
		weight = 1,
		stack = true,
		close = true,
	},

	["artichauts"] = {
		label = "Cœurs d'Artichaut",
		weight = 1,
		stack = true,
		close = true,
	},

	["bag"] = {
		label = "Sac",
		weight = 1,
		stack = true,
		close = true,
	},

	["bandage"] = {
		label = "Bandage",
		weight = 2,
		stack = true,
		close = true,
	},

	["bar"] = {
		label = "Bar",
		weight = 1,
		stack = true,
		close = true,
	},

	["basilic"] = {
		label = "Basilic Parfumé",
		weight = 1,
		stack = true,
		close = true,
	},

	["basketball"] = {
		label = "Basketball",
		weight = 0,
		stack = true,
		close = true,
	},

	["basketball_hoop"] = {
		label = "Basketball Hoop",
		weight = 0,
		stack = true,
		close = true,
	},

	["bat"] = {
		label = "Baseball Bat",
		weight = 1,
		stack = true,
		close = true,
	},

	["battleaxe"] = {
		label = "Battle Axe",
		weight = 1,
		stack = true,
		close = true,
	},

	["biere"] = {
		label = "Bière",
		weight = 1,
		stack = true,
		close = true,
	},

	["black_phone"] = {
		label = "Black Phone",
		weight = 2,
		stack = true,
		close = true,
	},

	["ble"] = {
		label = "Blé",
		weight = 1,
		stack = true,
		close = true,
	},

	["blond_seche"] = {
		label = "Tabac Blond séché",
		weight = 2,
		stack = true,
		close = true,
	},

	["blowpipe"] = {
		label = "Chalumeaux",
		weight = 1,
		stack = true,
		close = true,
	},

	["blue_phone"] = {
		label = "Blue Phone",
		weight = 2,
		stack = true,
		close = true,
	},

	["bottle"] = {
		label = "Bottle",
		weight = 1,
		stack = true,
		close = true,
	},

	["bouteille_vin"] = {
		label = "Bouteille de Vin",
		weight = 1,
		stack = true,
		close = true,
	},

	["bouteilledechampagne"] = {
		label = "Bouteille de champagne",
		weight = 1,
		stack = true,
		close = true,
	},

	["bouteilleV"] = {
		label = "Bouteille vide",
		weight = 1,
		stack = true,
		close = true,
	},

	["bouteillevinblanc"] = {
		label = "Bouteille de vin blanc",
		weight = 1,
		stack = true,
		close = true,
	},

	["bouteillevinrouge"] = {
		label = "Bouteille de vin rouge",
		weight = 1,
		stack = true,
		close = true,
	},

	["bracelet"] = {
		label = "Bracelet",
		weight = 1,
		stack = true,
		close = true,
	},

	["bread"] = {
		label = "Bread",
		weight = 1,
		stack = true,
		close = true,
	},

	["breme"] = {
		label = "Breme",
		weight = 1,
		stack = true,
		close = true,
	},

	["brochet "] = {
		label = "Brochet",
		weight = 1,
		stack = true,
		close = true,
	},

	["brownie"] = {
		label = "Brownie",
		weight = 1,
		stack = true,
		close = true,
	},

	["brun_seche"] = {
		label = "Tabac Brun séché",
		weight = 2,
		stack = true,
		close = true,
	},

	["buffalo"] = {
		label = "Pizza Buffalo",
		weight = 1,
		stack = true,
		close = true,
	},

	["bullpuprifle"] = {
		label = "Type 86-S",
		weight = 1,
		stack = true,
		close = true,
	},

	["bullpupshotgun"] = {
		label = "Kel-Tec KSG",
		weight = 1,
		stack = true,
		close = true,
	},

	["burncream"] = {
		label = "Burn Cream",
		weight = 1,
		stack = true,
		close = true,
	},

	["c4_bomb"] = {
		label = "C4",
		weight = 3,
		stack = true,
		close = true,
	},

	["calamars"] = {
		label = "Calamars",
		weight = 1,
		stack = true,
		close = true,
	},

	["calzone"] = {
		label = "Calzone",
		weight = 1,
		stack = true,
		close = true,
	},

	["camera"] = {
		label = "Appareil photo",
		weight = 1,
		stack = true,
		close = true,
	},

	["canette"] = {
		label = "Canette",
		weight = 1,
		stack = true,
		close = true,
	},

	["canneapeche"] = {
		label = "Canne a peche",
		weight = 1,
		stack = true,
		close = true,
	},

	["cannep"] = {
		label = "Canne a peche",
		weight = 1,
		stack = true,
		close = true,
	},

	["capres"] = {
		label = "Câpres Marinées",
		weight = 1,
		stack = true,
		close = true,
	},

	["caprisun"] = {
		label = "Capri Sun",
		weight = 1,
		stack = true,
		close = true,
	},

	["capuchino"] = {
		label = "Capuchino",
		weight = 1,
		stack = true,
		close = true,
	},

	["carbonara"] = {
		label = "Pizza Carbonara",
		weight = 1,
		stack = true,
		close = true,
	},

	["carokit"] = {
		label = "Kit carosserie",
		weight = 2,
		stack = true,
		close = true,
	},

	["carpe"] = {
		label = "Carpe",
		weight = 1,
		stack = true,
		close = true,
	},

	["cartebanque"] = {
		label = "Carte de Banque",
		weight = 1,
		stack = true,
		close = true,
	},

	["carteidentite"] = {
		label = "Carte Identité",
		weight = 1,
		stack = true,
		close = true,
	},

	["cartesim"] = {
		label = "Carte Sim",
		weight = 1,
		stack = true,
		close = true,
	},

	["casino_beer"] = {
		label = "Casino Beer",
		weight = 0,
		stack = true,
		close = true,
	},

	["casino_burger"] = {
		label = "Casino Burger",
		weight = 0,
		stack = true,
		close = true,
	},

	["casino_chips"] = {
		label = "Casino Chips",
		weight = 0,
		stack = true,
		close = true,
	},

	["casino_coffee"] = {
		label = "Casino Coffee",
		weight = 0,
		stack = true,
		close = true,
	},

	["casino_coke"] = {
		label = "Casino Kofola",
		weight = 0,
		stack = true,
		close = true,
	},

	["casino_donut"] = {
		label = "Casino Donut",
		weight = 0,
		stack = true,
		close = true,
	},

	["casino_ego_chaser"] = {
		label = "Casino Ego Chaser",
		weight = 0,
		stack = true,
		close = true,
	},

	["casino_luckypotion"] = {
		label = "Casino Lucky Potion",
		weight = 0,
		stack = true,
		close = true,
	},

	["casino_psqs"] = {
		label = "Casino Ps & Qs",
		weight = 0,
		stack = true,
		close = true,
	},

	["casino_sandwitch"] = {
		label = "Casino Sandwitch",
		weight = 0,
		stack = true,
		close = true,
	},

	["casino_sprite"] = {
		label = "Casino Sprite",
		weight = 0,
		stack = true,
		close = true,
	},

	["champagne"] = {
		label = "Champagne",
		weight = 1,
		stack = true,
		close = true,
	},

	["champignons"] = {
		label = "Champignons Frais",
		weight = 1,
		stack = true,
		close = true,
	},

	["cheescake"] = {
		label = "Cheesecake",
		weight = 1,
		stack = true,
		close = true,
	},

	["cheeseburger"] = {
		label = "Cheese Burger",
		weight = 1,
		stack = true,
		close = true,
	},

	["chocolatchaud"] = {
		label = "Chocolat Chaud",
		weight = 1,
		stack = true,
		close = true,
	},

	["cigarette"] = {
		label = "Cigarrette",
		weight = 1,
		stack = true,
		close = true,
	},

	["classea"] = {
		label = "Billet Classe Affaire",
		weight = 1,
		stack = true,
		close = true,
	},

	["classeeco"] = {
		label = "Billet Classe Economique",
		weight = 1,
		stack = true,
		close = true,
	},

	["classeep"] = {
		label = "Billet Classe Economique Premium",
		weight = 1,
		stack = true,
		close = true,
	},

	["classep"] = {
		label = "Billet Premiere Classe",
		weight = 1,
		stack = true,
		close = true,
	},

	["classic_phone"] = {
		label = "Classic Phone",
		weight = 3,
		stack = true,
		close = true,
	},

	["clip"] = {
		label = "Chargeur",
		weight = 1,
		stack = true,
		close = true,
	},

	["coca"] = {
		label = "Coca Cola",
		weight = 1,
		stack = true,
		close = true,
	},

	["coin"] = {
		label = "Vieille pièce de monnaie",
		weight = 1,
		stack = true,
		close = true,
	},

	["coin_silver"] = {
		label = "Pièce en argent",
		weight = 1,
		stack = true,
		close = true,
	},

	["coke"] = {
		label = "Coke",
		weight = 1,
		stack = true,
		close = true,
	},

	["coke_pooch"] = {
		label = "Pochon de coke",
		weight = 4,
		stack = true,
		close = true,
	},

	["colis"] = {
		label = "Colis",
		weight = 2,
		stack = true,
		close = true,
	},

	["colis_pooch"] = {
		label = "Colis Confirmé [DOUANE]",
		weight = 2,
		stack = true,
		close = true,
	},

	["compass"] = {
		label = "Boussole",
		weight = 1,
		stack = true,
		close = true,
	},

	["crack"] = {
		label = "Crack",
		weight = 1,
		stack = true,
		close = true,
	},

	["creme_fraiche"] = {
		label = "Crème Fraîche Onctueuse",
		weight = 1,
		stack = true,
		close = true,
	},

	["crevettes"] = {
		label = "Crevettes",
		weight = 1,
		stack = true,
		close = true,
	},

	["criquets"] = {
		label = "Criquets",
		weight = 1,
		stack = true,
		close = true,
	},

	["croissant"] = {
		label = "Croissant",
		weight = 1,
		stack = true,
		close = true,
	},

	["cufflinks"] = {
		label = "Boutons de manchette",
		weight = 1,
		stack = true,
		close = true,
	},

	["ddm"] = {
		label = "Détecteur de métaux",
		weight = 1,
		stack = true,
		close = true,
	},

	["defib"] = {
		label = "Defibrillator",
		weight = 1,
		stack = true,
		close = true,
	},

	["desperados"] = {
		label = "Desperados",
		weight = 1,
		stack = true,
		close = true,
	},

	["diamond"] = {
		label = "Diamant",
		weight = 7,
		stack = true,
		close = true,
	},

	["diamond_ring"] = {
		label = "Bague en diamant",
		weight = 1,
		stack = true,
		close = true,
	},

	["diavola"] = {
		label = "Pizza Diavola",
		weight = 1,
		stack = true,
		close = true,
	},

	["donut"] = {
		label = "Donut",
		weight = 1,
		stack = true,
		close = true,
	},

	["dopebag"] = {
		label = "Pochon vide",
		weight = -1,
		stack = true,
		close = true,
	},

	["dorade"] = {
		label = "Dorade",
		weight = 3,
		stack = true,
		close = true,
	},

	["doublecheese"] = {
		label = "Double Cheese",
		weight = 1,
		stack = true,
		close = true,
	},

	["drill"] = {
		label = "Perçeuse",
		weight = 3,
		stack = true,
		close = true,
	},

	["drpepper"] = {
		label = "Dr Pepper",
		weight = 1,
		stack = true,
		close = true,
	},

	["drugscales"] = {
		label = "Balance",
		weight = -1,
		stack = true,
		close = true,
	},

	["earring"] = {
		label = "Boucle d'oreille",
		weight = 1,
		stack = true,
		close = true,
	},

	["emerald_stone"] = {
		label = "Pierre d'émeraude",
		weight = 1,
		stack = true,
		close = true,
	},

	["energy"] = {
		label = "Monster Energy",
		weight = 1,
		stack = true,
		close = true,
	},

	["epinards"] = {
		label = "Épinards de la Ferme",
		weight = 1,
		stack = true,
		close = true,
	},

	["expresso"] = {
		label = "Expresso",
		weight = 1,
		stack = true,
		close = true,
	},

	["fabricationM"] = {
		label = "Matériaux de Fabrications",
		weight = 2,
		stack = true,
		close = true,
	},

	["fanta"] = {
		label = "Fanta",
		weight = 1,
		stack = true,
		close = true,
	},

	["farine"] = {
		label = "Farine",
		weight = 1,
		stack = true,
		close = true,
	},

	["fauteuil_roulant"] = {
		label = "Fauteuil Roulant",
		weight = 1,
		stack = true,
		close = true,
	},

	["fish"] = {
		label = "Poisson",
		weight = 1,
		stack = true,
		close = true,
	},

	["fishingrod"] = {
		label = "Canne à Peche",
		weight = 3,
		stack = true,
		close = true,
	},

	["fixkit"] = {
		label = "Kit réparation",
		weight = 3,
		stack = true,
		close = true,
	},

	["flare_ammo"] = {
		label = "Flares",
		weight = 1,
		stack = true,
		close = true,
	},

	["fontina"] = {
		label = "Fontina Fondante",
		weight = 1,
		stack = true,
		close = true,
	},

	["frite"] = {
		label = "Frite",
		weight = 1,
		stack = true,
		close = true,
	},

	["fritecru"] = {
		label = "Frites Surgelée",
		weight = 3,
		stack = true,
		close = true,
	},

	["frites"] = {
		label = "Frites",
		weight = 3,
		stack = true,
		close = true,
	},

	["fromage_bleu"] = {
		label = "Bleu d'Auvergne",
		weight = 1,
		stack = true,
		close = true,
	},

	["fromage_chevre"] = {
		label = "Chèvre Doux",
		weight = 1,
		stack = true,
		close = true,
	},

	["fruitshoot"] = {
		label = "Fruit Shoot",
		weight = 1,
		stack = true,
		close = true,
	},

	["gallette"] = {
		label = "Gallette",
		weight = 1,
		stack = true,
		close = true,
	},

	["gardon"] = {
		label = "Gardon",
		weight = 1,
		stack = true,
		close = true,
	},

	["gitanes"] = {
		label = "Gitanes",
		weight = 4,
		stack = true,
		close = true,
	},

	["gold"] = {
		label = "Or",
		weight = 4,
		stack = true,
		close = true,
	},

	["gold_bar"] = {
		label = "Lingot d'or",
		weight = 1,
		stack = true,
		close = true,
	},

	["gold_phone"] = {
		label = "Iphone 14 Or",
		weight = 3,
		stack = true,
		close = true,
	},

	["gold_watch"] = {
		label = "Montre en or",
		weight = 1,
		stack = true,
		close = true,
	},

	["gorgonzola"] = {
		label = "Gorgonzola Intense",
		weight = 1,
		stack = true,
		close = true,
	},

	["green_phone"] = {
		label = "Green Phone",
		weight = 3,
		stack = true,
		close = true,
	},

	["greenlight_phone"] = {
		label = "Green Light Phone",
		weight = 3,
		stack = true,
		close = true,
	},

	["hack_usb"] = {
		label = "Clé USB Hacker",
		weight = 1,
		stack = true,
		close = true,
	},

	["hacking_laptop"] = {
		label = "Hacking Laptop",
		weight = 1,
		stack = true,
		close = true,
	},

	["hamecon"] = {
		label = "Hamecon",
		weight = 1,
		stack = true,
		close = true,
	},

	["hammer"] = {
		label = "Hammer",
		weight = 1,
		stack = true,
		close = true,
	},

	["hatchet"] = {
		label = "hatchet",
		weight = 1,
		stack = true,
		close = true,
	},

	["hawaienne"] = {
		label = "Pizza Hawaïenne",
		weight = 1,
		stack = true,
		close = true,
	},

	["highgradefemaleseed"] = {
		label = "Graine de weed femelle +",
		weight = -1,
		stack = true,
		close = true,
	},

	["highgradefert"] = {
		label = "Engrais de haute qualité",
		weight = -1,
		stack = true,
		close = true,
	},

	["highgrademaleseed"] = {
		label = "Graine de dope mÃce +",
		weight = -1,
		stack = true,
		close = true,
	},

	["ice"] = {
		label = "Glaçon",
		weight = 1,
		stack = true,
		close = true,
	},

	["icepack"] = {
		label = "Ice Pack",
		weight = 1,
		stack = true,
		close = true,
	},

	["icetea"] = {
		label = "Ice Tea",
		weight = 1,
		stack = true,
		close = true,
	},

	["jambon"] = {
		label = "Jambon Fumé",
		weight = 1,
		stack = true,
		close = true,
	},

	["jewels"] = {
		label = "Bijoux",
		weight = 2,
		stack = true,
		close = true,
	},

	["jusdorange"] = {
		label = "Jus d'orange",
		weight = 1,
		stack = true,
		close = true,
	},

	["jusfruit"] = {
		label = "Jus de fruit",
		weight = 1,
		stack = true,
		close = true,
	},

	["ketchup"] = {
		label = "sachet de ketchup",
		weight = -1,
		stack = true,
		close = true,
	},

	["ketchup_pooch"] = {
		label = "Caisse de ketchup",
		weight = -1,
		stack = true,
		close = true,
	},

	["key"] = {
		label = "Clé",
		weight = 1,
		stack = true,
		close = true,
	},

	["key1"] = {
		label = "Clé 1",
		weight = 1,
		stack = true,
		close = true,
	},

	["key2"] = {
		label = "Clé 2",
		weight = 1,
		stack = true,
		close = true,
	},

	["knife"] = {
		label = "Knife",
		weight = 1,
		stack = true,
		close = true,
	},

	["knuckle"] = {
		label = "Knuckledusters",
		weight = 1,
		stack = true,
		close = true,
	},

	["laptop"] = {
		label = "Ordinateur Portable",
		weight = 3,
		stack = true,
		close = true,
	},

	["LaptopHack"] = {
		label = "Ordinateur Hacker",
		weight = 1,
		stack = true,
		close = true,
	},

	["lardons"] = {
		label = "Lardons Fumés",
		weight = 1,
		stack = true,
		close = true,
	},

	["ldb"] = {
		label = "Carton Chronopost",
		weight = 2,
		stack = true,
		close = true,
	},

	["leather_a"] = {
		label = "Cuir",
		weight = 1,
		stack = true,
		close = true,
	},

	["lieu"] = {
		label = "Lieu",
		weight = 1,
		stack = true,
		close = true,
	},

	["lighter"] = {
		label = "Briquet",
		weight = 1,
		stack = true,
		close = true,
	},

	["limonade"] = {
		label = "Limonade",
		weight = 1,
		stack = true,
		close = true,
	},

	["lockpick"] = {
		label = "Lockpick",
		weight = 1,
		stack = true,
		close = true,
	},

	["lowgradefemaleseed"] = {
		label = "Graine de weed femelle",
		weight = -1,
		stack = true,
		close = true,
	},

	["lowgradefert"] = {
		label = "Engrais de basse qualité",
		weight = -1,
		stack = true,
		close = true,
	},

	["lowgrademaleseed"] = {
		label = "Graine de weed mle",
		weight = -1,
		stack = true,
		close = true,
	},

	["luxury_watch"] = {
		label = "Montre de luxe",
		weight = 1,
		stack = true,
		close = true,
	},

	["margherita"] = {
		label = "Pizza Margherita",
		weight = 1,
		stack = true,
		close = true,
	},

	["marlboro"] = {
		label = "Marlboro",
		weight = 2,
		stack = true,
		close = true,
	},

	["meat_a"] = {
		label = "Viande",
		weight = 1,
		stack = true,
		close = true,
	},

	["medal"] = {
		label = "Médaille",
		weight = 1,
		stack = true,
		close = true,
	},

	["medbag"] = {
		label = "Medical Bag",
		weight = 1,
		stack = true,
		close = true,
	},

	["medikit"] = {
		label = "Medkit",
		weight = 1,
		stack = true,
		close = true,
	},

	["meth"] = {
		label = "Meth",
		weight = 1,
		stack = true,
		close = true,
	},

	["meth_pooch"] = {
		label = "Pochon de meth",
		weight = 1,
		stack = true,
		close = true,
	},

	["morue"] = {
		label = "Morue",
		weight = 1,
		stack = true,
		close = true,
	},

	["mouches"] = {
		label = "Mouches artificielles",
		weight = 1,
		stack = true,
		close = true,
	},

	["moulinet"] = {
		label = "Moulinet",
		weight = 1,
		stack = true,
		close = true,
	},

	["mozzarella"] = {
		label = "Mozzarella Fondante",
		weight = 1,
		stack = true,
		close = true,
	},

	["muffin"] = {
		label = "Muffin",
		weight = 1,
		stack = true,
		close = true,
	},

	["necklace"] = {
		label = "Collier",
		weight = 1,
		stack = true,
		close = true,
	},

	["nuggets"] = {
		label = "Nuggets",
		weight = 1,
		stack = true,
		close = true,
	},

	["nuggetscru"] = {
		label = "Nuggets Cru",
		weight = 1,
		stack = true,
		close = true,
	},

	["oeuf"] = {
		label = "Œuf Fermier",
		weight = 1,
		stack = true,
		close = true,
	},

	["oh3"] = {
		label = "Orvis Helios 3",
		weight = 1,
		stack = true,
		close = true,
	},

	["oignons"] = {
		label = "Oignons Croustillants",
		weight = 1,
		stack = true,
		close = true,
	},

	["old_ring"] = {
		label = "Vieille bague",
		weight = 1,
		stack = true,
		close = true,
	},

	["olives"] = {
		label = "Olives Noires",
		weight = 1,
		stack = true,
		close = true,
	},

	["pain_chaud"] = {
		label = "Pain Chaud",
		weight = 1,
		stack = true,
		close = true,
	},

	["painchoco"] = {
		label = "Pain au chocolat",
		weight = 1,
		stack = true,
		close = true,
	},

	["parachute"] = {
		label = "parachute",
		weight = 1,
		stack = true,
		close = true,
	},

	["parmesan"] = {
		label = "Parmesan AOP",
		weight = 1,
		stack = true,
		close = true,
	},

	["pastabox"] = {
		label = "Pasta Box",
		weight = 1,
		stack = true,
		close = true,
	},

	["patee"] = {
		label = "Pate à Pizza",
		weight = 1,
		stack = true,
		close = true,
	},

	["pepperoni"] = {
		label = "Pepperoni Piquant",
		weight = 1,
		stack = true,
		close = true,
	},

	["perche"] = {
		label = "Perche",
		weight = 1,
		stack = true,
		close = true,
	},

	["petrolcan"] = {
		label = "Petrol Can",
		weight = 1,
		stack = true,
		close = true,
	},

	["phone"] = {
		label = "Iphone 14",
		weight = 1,
		stack = true,
		close = true,
	},

	["phone_hack"] = {
		label = "Phone Hack",
		weight = 3,
		stack = true,
		close = true,
	},

	["phone_module"] = {
		label = "Phone Module",
		weight = 3,
		stack = true,
		close = true,
	},

	["piments"] = {
		label = "Piments Forts",
		weight = 1,
		stack = true,
		close = true,
	},

	["pink_phone"] = {
		label = "Iphone 14 Rose",
		weight = 3,
		stack = true,
		close = true,
	},

	["plantpot"] = {
		label = "Pot de plante",
		weight = -1,
		stack = true,
		close = true,
	},

	["pochoncrack"] = {
		label = "Pochon de Crack",
		weight = 1,
		stack = true,
		close = true,
	},

	["pocket_watch"] = {
		label = "Montre de poche",
		weight = 1,
		stack = true,
		close = true,
	},

	["poivrons"] = {
		label = "Poivrons Colorés",
		weight = 1,
		stack = true,
		close = true,
	},

	["poolcue"] = {
		label = "pool cue",
		weight = 1,
		stack = true,
		close = true,
	},

	["potatoes"] = {
		label = "Potatoes",
		weight = -1,
		stack = true,
		close = true,
	},

	["potatoescru"] = {
		label = "Potatoes Surgelée",
		weight = 1,
		stack = true,
		close = true,
	},

	["poulet"] = {
		label = "Poulet Rôti",
		weight = 1,
		stack = true,
		close = true,
	},

	["pouletdroifcongeler"] = {
		label = "Poulet Cru",
		weight = -1,
		stack = true,
		close = true,
	},

	["powerbank"] = {
		label = "Power Bank",
		weight = 4,
		stack = true,
		close = true,
	},

	["ppepperoni"] = {
		label = "Pizza Pepperoni",
		weight = 1,
		stack = true,
		close = true,
	},

	["ptitwrap"] = {
		label = "Petit wrap",
		weight = -1,
		stack = true,
		close = true,
	},

	["ptwrap"] = {
		label = "Galette",
		weight = -1,
		stack = true,
		close = true,
	},

	["purifiedwater"] = {
		label = "Eau purifiée",
		weight = -1,
		stack = true,
		close = true,
	},

	["quatref"] = {
		label = "Pizza Quatre Fromages",
		weight = 1,
		stack = true,
		close = true,
	},

	["radio"] = {
		label = "radio",
		weight = 2,
		stack = true,
		close = true,
	},

	["raie"] = {
		label = "Raie",
		weight = 1,
		stack = true,
		close = true,
	},

	["raisin"] = {
		label = "Raisin",
		weight = 1,
		stack = true,
		close = true,
	},

	["rare_painting"] = {
		label = "Peinture rare",
		weight = 1,
		stack = true,
		close = true,
	},

	["recette"] = {
		label = "Livre de recette",
		weight = 1,
		stack = true,
		close = true,
	},

	["red_phone"] = {
		label = "Red Phone",
		weight = 3,
		stack = true,
		close = true,
	},

	["revolver"] = {
		label = "Taurus Raging Bull",
		weight = 1,
		stack = true,
		close = true,
	},

	["ricotta"] = {
		label = "Ricotta Fraîche",
		weight = 1,
		stack = true,
		close = true,
	},

	["ring"] = {
		label = "Anneau",
		weight = 1,
		stack = true,
		close = true,
	},

	["rolex"] = {
		label = "Rolex",
		weight = 1,
		stack = true,
		close = true,
	},

	["sandwitch"] = {
		label = "Sandwitch",
		weight = 1,
		stack = true,
		close = true,
	},

	["sapphire_earrings"] = {
		label = "Boucles d'oreilles en saphir",
		weight = 1,
		stack = true,
		close = true,
	},

	["sardine"] = {
		label = "Sardine",
		weight = 3,
		stack = true,
		close = true,
	},

	["sauce_buffalo"] = {
		label = "Sauce Buffalo Épicée",
		weight = 1,
		stack = true,
		close = true,
	},

	["saucisson_epice"] = {
		label = "Saucisson de Calabre",
		weight = 1,
		stack = true,
		close = true,
	},

	["saumon"] = {
		label = "Saumon",
		weight = 1,
		stack = true,
		close = true,
	},

	["sauterelles"] = {
		label = "Sauterelles",
		weight = 1,
		stack = true,
		close = true,
	},

	["sdb"] = {
		label = "Palette de Cartons",
		weight = 4,
		stack = true,
		close = true,
	},

	["sicilienne"] = {
		label = "Pizza Sicilienne",
		weight = 1,
		stack = true,
		close = true,
	},

	["silure"] = {
		label = "Silure",
		weight = 1,
		stack = true,
		close = true,
	},

	["silver_chain"] = {
		label = "Chaîne en argent",
		weight = 1,
		stack = true,
		close = true,
	},

	["silver_ring"] = {
		label = "Bague en argent",
		weight = 1,
		stack = true,
		close = true,
	},

	["spoon"] = {
		label = "Cuillère",
		weight = 1,
		stack = true,
		close = true,
	},

	["sprite"] = {
		label = "Sprite",
		weight = 1,
		stack = true,
		close = true,
	},

	["steak"] = {
		label = "Steak haché",
		weight = -1,
		stack = true,
		close = true,
	},

	["stretcher"] = {
		label = "Brancard",
		weight = -1,
		stack = true,
		close = true,
	},

	["sunglasses"] = {
		label = "Lunettes de soleil",
		weight = 1,
		stack = true,
		close = true,
	},

	["switchblade"] = {
		label = "Switchblade",
		weight = 1,
		stack = true,
		close = true,
	},

	["tabac_blond"] = {
		label = "Tabac Blond",
		weight = 2,
		stack = true,
		close = true,
	},

	["tabac_brun"] = {
		label = "Tabac Brun",
		weight = 2,
		stack = true,
		close = true,
	},

	["telephone"] = {
		label = "Teléphone",
		weight = 1,
		stack = true,
		close = true,
	},

	["thon"] = {
		label = "Thon",
		weight = 1,
		stack = true,
		close = true,
	},

	["tomate"] = {
		label = "Tomate Fraîche",
		weight = 1,
		stack = true,
		close = true,
	},

	["toy_car"] = {
		label = "Voiture jouet",
		weight = 1,
		stack = true,
		close = true,
	},

	["truelle"] = {
		label = "Truelle",
		weight = 1,
		stack = true,
		close = true,
	},

	["vegetarienne"] = {
		label = "Pizza Végétarienne",
		weight = 1,
		stack = true,
		close = true,
	},

	["vers"] = {
		label = "Appats Vers",
		weight = 1,
		stack = true,
		close = true,
	},

	["vingtnuggets"] = {
		label = "Boite de 20 Nuggets",
		weight = 6,
		stack = true,
		close = true,
	},

	["vinnoir"] = {
		label = "Vin noir",
		weight = 1,
		stack = true,
		close = true,
	},

	["vinrouge"] = {
		label = "Vin Rouge",
		weight = 1,
		stack = true,
		close = true,
	},

	["vintage_wine"] = {
		label = "Vin millésimé",
		weight = 1,
		stack = true,
		close = true,
	},

	["water"] = {
		label = "Water",
		weight = 1,
		stack = true,
		close = true,
	},

	["weed"] = {
		label = "Weed",
		weight = 1,
		stack = true,
		close = true,
	},

	["weed_pooch"] = {
		label = "Pochon de weed",
		weight = 4,
		stack = true,
		close = true,
	},

	["wet_black_phone"] = {
		label = "Wet Black Phone",
		weight = 3,
		stack = true,
		close = true,
	},

	["wet_blue_phone"] = {
		label = "Wet Blue Phone",
		weight = 3,
		stack = true,
		close = true,
	},

	["wet_classic_phone"] = {
		label = "Wet Classic Phone",
		weight = 3,
		stack = true,
		close = true,
	},

	["wet_gold_phone"] = {
		label = "Wet Gold Phone",
		weight = 3,
		stack = true,
		close = true,
	},

	["wet_green_phone"] = {
		label = "Wet Green Phone",
		weight = 3,
		stack = true,
		close = true,
	},

	["wet_greenlight_phone"] = {
		label = "Wet Green Light Phone",
		weight = 3,
		stack = true,
		close = true,
	},

	["wet_phone"] = {
		label = "Wet Phone",
		weight = 3,
		stack = true,
		close = true,
	},

	["wet_pink_phone"] = {
		label = "Wet Pink Phone",
		weight = 3,
		stack = true,
		close = true,
	},

	["wet_red_phone"] = {
		label = "Wet Red Phone",
		weight = 3,
		stack = true,
		close = true,
	},

	["wet_white_phone"] = {
		label = "Wet White Phone",
		weight = 3,
		stack = true,
		close = true,
	},

	["white_phone"] = {
		label = "White Phone",
		weight = 3,
		stack = true,
		close = true,
	},

	["wrap"] = {
		label = "Wrap",
		weight = 1,
		stack = true,
		close = true,
	},

	["wrench"] = {
		label = "wrench",
		weight = 1,
		stack = true,
		close = true,
	},

	['housekey'] = {
		label = 'House Key',
		weight = 0.250,
		stack = false,
		close = true,
		consume = false,
		description = 'Your house key, do not lose it.',
		server = {
			export = 'qs-housing.useHouseKey'
		},
		consume = 0
	},

	["weed_white-widow"] = {
		label = "White Widow weed",
		weight = 150,
		stack = false,
	},

	["weed_skunk"] = {
		label = "Skunk weed",
		weight = 150,
		stack = false,
	},

	["weed_purple-haze"] = {
		label = "Purple Haze weed",
		weight = 150,
		stack = false,
	},

	["weed_og-kush"] = {
		label = "OG Kush weed",
		weight = 150,
		stack = false,
	},

	["weed_amnesia"] = {
		label = "Amnesia weed",
		weight = 150,
		stack = false,
	},

	["weed_ak47"] = {
		label = "AK47 weed",
		weight = 150,
		stack = false,
	},

	["weed_white-widow_seed"] = {
		label = "White Widow seed",
		weight = 50,
		stack = false,
	},

	["weed_skunk_seed"] = {
		label = "Skunk seed",
		weight = 50,
		stack = false,
	},

	["weed_purple-haze_seed"] = {
		label = "Purple Haze seed",
		weight = 50,
		stack = false,
	},

	["weed_og-kush_seed"] = {
		label = "OG Kush seed",
		weight = 50,
		stack = false,
	},

	["weed_amnesia_seed"] = {
		label = "Amnesia seed",
		weight = 50,
		stack = false,
	},

	["weed_ak47_seed"] = {
		label = "AK47 seed",
		weight = 50,
		stack = false,
	},

	["empty_weed_bag"] = {
		label = "Empty weed bag",
		weight = 50,
		stack = true,
	},

	["weed_nutrition"] = {
		label = "Weed nutrition",
		weight = 500,
		stack = false,
	},

	["lockpick"] = {
		label = "Kit de crochetage",
		weight = 100,
		stack = true,
	},

	["police_stormram"] = {
		label = "Police Storm Ram",
		weight = 800,
		stack = false,
	},
  
  ['pv_copy'] = {
    label = 'Copie de procès-verbal', weight = 10, stack = false, close = true,
    description = "Copie officielle d'un procès-verbal",
    client = { export = 'shado_pv.useCopy' },
},

	["stopstick"] = {
		label = "Stop Stick",
		weight = 800,
		stack = false,
		client = {
			export = "PRLF_Police2.deploySpikestrip"
		}
	}
}
