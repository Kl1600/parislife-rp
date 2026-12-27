Config = {
	Debug = true,--True pour eviter les faux kick

	Framework = "newEsx",--esx ou newEsx
	FrameworkName = "es_extended",

	Trigger = {
        TriggerESX = "esx:getSharedObject",
        TriggerPlayerLoad = "esx:playerLoaded",
		TriggerNotification = "esx:showNotification",
		TriggerAdvancedNotification = "esx:showAdvancedNotification",
		TriggerBilling = 'esx_billing:sendBill',
		TriggerJobs = "esx:setJob",
    },

	GroupAcces = {
		["_dev"] = true,
		["superadmin"] = true,
		["admin"] = true
	},

	CustomCheckInventory = false,--mettre false pour laisser le système de base et mettre true pour faire fonctionner le check inventory

	HandsupRequired = false,--mettre false si vous voulez que vous n'ayez pas besoin de lever les mains
    AnimationsHandsupList = {
        {dict = "missminuteman_1ig_2", anim = "handsup_base"},
        {dict = "mp_arresting", anim = "idle"},
    },
	
    RageUI = {
		TitleStyle = 6,
		TitleScale = 1.0,
		ScaleText = 0.33,
		MenuPose = {X = 0, Y = 25},
		ColorMenu = {Default = true, R = 0, G = 0, B = 0, A = 255},--Mettre false si vous voulez mettre une custom couleur
		Width = 0,
		MaxBoutton = 10,

		ColorButon = {
			R = 255,
			G = 255,
			B = 255,
			A = 255
		},

		Line = {
			R = 255,
			G = 255,
			B = 255,
			A = 255
		},
	},

	Marker = {
		Type = 22,
		DistViewMarker = 25,
		DistViewNotif = 2,
	
		HelpNotificationBar =  "Appuyez sur ~INPUT_CONTEXT~ pour accéder au bar",
		HelpNotificationCoffre = "Appuyez sur ~INPUT_CONTEXT~ pour accéder au coffre",
	
		Color = {
			["R"] = 255,
			["G"] = 25,
			["B"] = 150,
			["A"] = 255
		},
	},
	
	
	ItemBar = {
		["pizza"] = {
			["cola"] = {name = "cola", label = "~o~Cola", price = 20},
			["water"] = {name = "water", label = "~o~Eau", price = 20},
			["jus_raisin"] = {name = "jus_raisin", label = "~o~Jus De Raisin", price = 30},
			["biereblonde"] = {name = "biereblonde", label = "~o~Biere Blonde", price = 50},
			["petitefrites"] = {name = "petitefrites", label = "~o~Petite Frites", price = 50},
			["grandefrites"] = {name = "grandefrites", label = "~o~Grande Frites", price = 50},
			["moyennefrites"] = {name = "moyennefrites", label = "~o~Moyenne Frites", price = 50},
			["devkit_caesarsalad"] = {name = "devkit_caesarsalad", label = "~o~Assiette de Salade Cesar", price = 50},
			["devkit_cobbsalad"] = {name = "devkit_cobbsalad", label = "~o~Assiette de Cobb Salade", price = 50},
			["pizza_margherita"] = {name = "pizza_margherita", label = "~o~Pizza Margherita", price = 50},
			["devkit_filetmignon"] = {name = "devkit_filetmignon", label = "~o~Filet Mignon", price = 50},
			["devkit_lobstermac"] = {name = "devkit_lobstermac", label = "~o~Macaroni fromage", price = 50},
			["devkit_nachos"] = {name = "devkit_nachos", label = "~o~Nachos", price = 50},
			["devkit_padthai"] = {name = "devkit_padthai", label = "~o~Pattes Thai", price = 50},
			["devkit_waffles"] = {name = "devkit_waffles", label = "~o~Waffles", price = 50},
			["devkit_redvelvetcheese"] = {name = "devkit_redvelvetcheese", label = "~o~Red Velvet Cheesecake", price = 50},
			["pizza_pepperoni"] = {name = "pizza_pepperoni", label = "~o~Pizza Pepperoni", price = 50}
		},

		["kebab"] = {
			["cola"] = {name = "cola", label = "~o~Cola", price = 20},
			["water"] = {name = "water", label = "~o~Eau", price = 20},
			["jus_raisin"] = {name = "jus_raisin", label = "~o~Jus De Raisin", price = 30},
			["biereblonde"] = {name = "biereblonde", label = "~o~Biere Blonde", price = 50},
			["petitefrites"] = {name = "petitefrites", label = "~o~Petite Frites", price = 50},
			["grandefrites"] = {name = "grandefrites", label = "~o~Grande Frites", price = 50},
			["moyennefrites"] = {name = "moyennefrites", label = "~o~Moyenne Frites", price = 50},
			["devkit_caesarsalad"] = {name = "devkit_caesarsalad", label = "~o~Assiette de Salade Cesar", price = 50},
			["devkit_cobbsalad"] = {name = "devkit_cobbsalad", label = "~o~Assiette de Cobb Salade", price = 50},
			["devkit_filetmignon"] = {name = "devkit_filetmignon", label = "~o~Filet Mignon", price = 50},
			["devkit_lobstermac"] = {name = "devkit_lobstermac", label = "~o~Macaroni fromage", price = 50},
			["devkit_nachos"] = {name = "devkit_nachos", label = "~o~Nachos", price = 50},
			["devkit_padthai"] = {name = "devkit_padthai", label = "~o~Pattes Thai", price = 50},
			["devkit_redvelvetcheese"] = {name = "devkit_redvelvetcheese", label = "~o~Red Velvet Cheesecake", price = 50},
			["devkit_kebabplate"] = {name = "devkit_kebabplate", label = "~o~Assiette de Kebab", price = 50},
		},

		["hornys"] = {
			["cola"] = {name = "cola", label = "~o~Cola", price = 20},
			["water"] = {name = "water", label = "~o~Eau", price = 20},
			["jus_raisin"] = {name = "jus_raisin", label = "~o~Jus De Raisin", price = 30},
			["biereblonde"] = {name = "biereblonde", label = "~o~Biere Blonde", price = 50},
			["petitefrites"] = {name = "petitefrites", label = "~o~Petite Frites", price = 50},
			["grandefrites"] = {name = "grandefrites", label = "~o~Grande Frites", price = 50},
			["moyennefrites"] = {name = "moyennefrites", label = "~o~Moyenne Frites", price = 50},
			["burger"] = {name = "burger", label = "~o~Burger", price = 50},
			["devkit_caesarsalad"] = {name = "devkit_caesarsalad", label = "~o~Assiette de Salade Cesar", price = 50},
			["devkit_cobbsalad"] = {name = "devkit_cobbsalad", label = "~o~Assiette de Cobb Salade", price = 50},
			["devkit_chickentenders"] = {name = "devkit_chickentenders", label = "~o~Chicken Tenders", price = 50},
			["devkit_eggsbenedict"] = {name = "devkit_eggsbenedict", label = "~o~Oeufs Benedict", price = 50},
			["devkit_lobstermac"] = {name = "devkit_lobstermac", label = "~o~Macaroni fromage", price = 50},
			["devkit_nachos"] = {name = "devkit_nachos", label = "~o~Nachos", price = 50},
			["devkit_salmondish"] = {name = "devkit_salmondish", label = "~o~Saumon", price = 50},
			["devkit_waffles"] = {name = "devkit_waffles", label = "~o~Waffles", price = 50},
			["devkit_thaichicken"] = {name = "devkit_thaichicken", label = "~o~Thai Chicken", price = 50},
			["menuburgerxl"] = {name = "menuburgerxl", label = "~o~Menu Burger XL", price = 50}

		},
		["burgershot"] = {
			["coca"] = {name = "coca", label = "~o~Coca-Cola", price = 20},
			["water"] = {name = "water", label = "~o~Eau", price = 20},
			["jus_raisin"] = {name = "jus_raisin", label = "~o~Jus De Raisin", price = 30},
			["biereblonde"] = {name = "biereblonde", label = "~o~Biere Blonde", price = 50},
			["petitefrites"] = {name = "petitefrites", label = "~o~Petite Frites", price = 50},
			["grandefrites"] = {name = "grandefrites", label = "~o~Grande Frites", price = 50},
			["moyennefrites"] = {name = "moyennefrites", label = "~o~Moyenne Frites", price = 50},
			["burger"] = {name = "burger", label = "~o~Burger", price = 50},
			["devkit_caesarsalad"] = {name = "devkit_caesarsalad", label = "~o~Assiette de Salade Cesar", price = 50},
			["devkit_cobbsalad"] = {name = "devkit_cobbsalad", label = "~o~Assiette de Cobb Salade", price = 50},
			["devkit_chickentenders"] = {name = "devkit_chickentenders", label = "~o~Chicken Tenders", price = 50},
			["devkit_lobstermac"] = {name = "devkit_lobstermac", label = "~o~Macaroni fromage", price = 50},
			["devkit_salmondish"] = {name = "devkit_salmondish", label = "~o~Saumon", price = 50},
			["devkit_nachos"] = {name = "devkit_nachos", label = "~o~Nachos", price = 50},
			["devkit_waffles"] = {name = "devkit_waffles", label = "~o~Waffles", price = 50},
			["devkit_thaichicken"] = {name = "devkit_thaichicken", label = "~o~Thai Chicken", price = 50},
			["menuburgerxl"] = {name = "menuburgerxl", label = "~o~Menu Burger XL", price = 50}
		},
	},

	BLIPS_DATA = {--scale
	["pizza"] = 0.65,
	["burgershot"] = 0.65,
	["hornys"] = 0.65,
	["kebab"] = 0.65,
	},

	Notification = {
		["hornys"] = {--Ceci est un exemple, si vous ne mettez pas sa il y'aura un système de notification mais elle ne sera pas customiser donc configurer sa
			Open = {
				title = "🍔 Hornys 🍔",
				subtitle = "~b~Annonce",
				text = "Horny's Burger est actuellement ouvert. ✅\n\n🙋‍♂️ Notre équipe est prête à vous servir ! 🍟",
				char = 'CHAR_HORNYS', 
				number = 7
			},

			Close = {
				title = "🍔 Hornys 🍔",
				subtitle = "~b~Annonce",
				text = "Horny's Burger est actuellement fermer. ❌\n\n🙋‍♂️ Notre équipe sera de retour dans quelques instants ! 🍟",
				char = 'CHAR_HORNYS',
				number = 7
			},
		},
		["pizza"] = {--Ceci est un exemple, si vous ne mettez pas sa il y'aura un système de notification mais elle ne sera pas customiser donc configurer sa
		Open = {
			title = "🍕 Pizzeria 🍕",
			subtitle = "~b~Annonce",
			text = "La Pizzeria est actuellement ouvert. ✅\n\n🙋‍♂️ Notre équipe est prête à vous servir ! 🍕",
			char = 'CHAR_PROPERTY_BAR_CAFE_ROJO', 
			number = 7
		},

		Close = {
			title = "🍕 Pizzeria 🍕",
			subtitle = "~b~Annonce",
			text = "La Pizzeria est actuellement fermer. ❌\n\n🙋‍♂️ Notre équipe sera de retour dans quelques instants ! 🍕",
			char = 'CHAR_PROPERTY_BAR_CAFE_ROJO',
			number = 7
		},
	},
	["burgershot"] = {--Ceci est un exemple, si vous ne mettez pas sa il y'aura un système de notification mais elle ne sera pas customiser donc configurer sa
			Open = {
				title = "🍔 BurgerShot 🍔",
				subtitle = "~b~Annonce",
				text = "BurgerShot est actuellement ouvert. ✅\n\n🙋‍♂️ Notre équipe est prête à vous servir ! 🍟",
				char = 'CHAR_BS', 
				number = 7
			},

			Close = {
				title = "🍔 BurgerShot 🍔",
				subtitle = "~b~Annonce",
				text = "BurgerShot est actuellement fermer. ❌\n\n🙋‍♂️ Notre équipe sera de retour dans quelques instants ! 🍟",
				char = 'CHAR_BS',
				number = 7
			},
		},
	["kebab"] = {--Ceci est un exemple, si vous ne mettez pas sa il y'aura un système de notification mais elle ne sera pas customiser donc configurer sa
			Open = {
				title = "🥙 Kebab 🥙",
				subtitle = "~b~Annonce",
				text = "Le Kebab est actuellement ouvert. ✅\n\n🙋‍♂️ Notre cuisto est prêt à vous servir ! 🥙",
				char = 'CHAR_KEBAB', 
				number = 7
			},

			Close = {
				title = "🥙 Kebab 🥙",
				subtitle = "~b~Annonce",
				text = "Le Kebab est actuellement fermer. ❌\n\n🙋‍♂️ Notre équipe sera de retour dans quelques instants ! 🥙",
				char = 'CHAR_KEBAB',
				number = 7
			},
		},
	},

	Commande = {
		CommandeName = "MenuBar",
		Desc = "Interaction",
		Bind = 'F6',
		CommandOpenBar = "barbuilder",
	},
	SaveTimer = 10*60*1000,

	BlackListItem = {
		["money"] = true 
	}
}

function GetMoney(src)
	return ESX.GetPlayerFromId(src).getAccount("money").money
end

function GetBlackMoney(src)
	return ESX.GetPlayerFromId(src).getAccount("black_money").money
end

function RemoveMoney(src, priceremove)
    return ESX.GetPlayerFromId(src).removeMoney(tonumber(priceremove))
end

function AddMoney(src, amount)
	return ESX.GetPlayerFromId(src).addMoney(amount)
end

function GetPlayerItem(source)
	return --Return le trigger ou l'export du check sinon sa ne marchera pas
end