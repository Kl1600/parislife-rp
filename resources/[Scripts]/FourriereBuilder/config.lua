Config = {
    GarageGangsName = "GarageGangsV2",--mettre le nom de mon garage gangs

    ESX = "newesx", --newesx or esx (esx marche avec le TriggerESX)
    FrameworkName = "es_extended",
    
    TriggerESX = 'esx:getSharedObject',
    TriggerNotification = "esx:showNotification",
    
    CommandName = "Manage_Fourriere",
    Price = 500,
    cooldown = 5*60000,--5 min pour le cooldown

    Blips = {
        Vehicle = {
            Sprite = 67,
            Name = "Fourriere",
            Scale = 0.7,
            Colour = 0
        },
        Boat = {
            Sprite = 67,
            Name = "Fourriere | Bateau",
            Scale = 0.7,
            Colour = 0
        },
        Plane = {
            Sprite = 67,
            Name = "Fourriere | Avions & Helico",
            Scale = 0.7,
            Colour = 0
        }
    },

    Marker = {
        Distance = 20.0,
        PushEDistance = 3.0,
        MarkerType = 22,
		Scale = {x = 0.3, y = 0.3, z = 0.3},
		Color = {r = 0, g = 0, b = 255, a = 255},
		BobUpAndDown = true,
		FaceCamera = true,
		Rotate = true,
    },

    MenuETNotification = {
        ["Title"] = "Fourriere",
        ["PressEFourriere"] = "Appuyez sur ~INPUT_PICKUP~ pour ouvrir la fourrière.",
        ["BlipsOFF"] = "Blips ~r~desactivé",
        ["BlipsON"] = "Blips ~g~activé",
        ["SortieNotWork"] = "~r~La Sortie est Bloqué",
        ["NotYourVehicle"] = "~r~Ceci n'est pas votre Véhicule",
        ["NotVehicle"] = "~r~Vous ne pouvez pas rentrer ce Véhicule",
        ["Fourriere"] = "[~b~%s~s~] %s",
        ["GetOuVehicle"] = "~r~Veuillez descendre de votre véhicule.~s~",
        ["DescFourriere"] = "~g~%s€~s~ pour recuperer votre véhicule",
        ["DescFourriere2"] = "~r~Vous ne pouvez pas sortir de véhicule (cooldown)~s~",
        ["NoMoney"] = "~r~Vous n'avez pas les fonds nécéssaires.~s~",
        ["StatusVehicleGangs"] = "~r~Votre véhicule à été volé.~s~",
    },

    PermissionAllowed = {--Pour les commands
        ["license:71c02a485915c8b6669fe0f48f99cfbbe4396167"] = true, -- Iro
        ["license:2d1f158fd287cc5ec1d6783451ac122c36252e40"] = true, -- Ilyas
        ["license:6ae355ee2bdb5209a87ab51e3365cbf60e9b1dbd"] = true, -- ajoutée le 01/01
    },

    RageUI = {
		TitleStyle = 6,
		TitleScale = 1.0,
		ScaleText = 0.33,
		MenuPose = {X = 0, Y = 25},
		ColorMenu = {Default = true, R = 0, G = 0, B = 0, A = 255},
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
}

RemoveMoney = function(Player, Price)
    return ESX.GetPlayerFromId(Player).removeAccountMoney("bank", tonumber(Price))
end

GetMoney = function(Player)
    return ESX.GetPlayerFromId(Player).getAccount("bank").money
end