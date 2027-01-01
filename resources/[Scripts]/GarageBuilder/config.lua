Config = {
    ESX = "newesx", --newesx or esx (esx marche avec le TriggerESX)
    FrameworkName = "es_extended",
    FourriereBuilderName = "FourriereBuilder",
    BlipsOnVehicle = false,--Si vous ne voulez pas de blips pour vos véhicule mettez false.

    TriggerESX = 'esx:getSharedObject',
    TriggerNotify = 'esx:showNotification',

    CommandName = "Manage_Garage",
    Visualiser = true,
    AfficherListe = true,--Mettre en liste pour trier les véhicules.
    FreezePlayer = true,--mettre false pour enlever le freeze

    Blips = {
        Vehicle = {
            Sprite = 50,
            Name = "Garage",
            Scale = 0.7,
            Colour = 0
        },
        Boat = {
            Sprite = 356,
            Name = "Garage | Bateau",
            Scale = 0.7,
            Colour = 0
        },
        Plane = {
            Sprite = 359,
            Name = "Garage | Avions & Helico",
            Scale = 0.7,
            Colour = 0
        },
        VehiclePerso = {
            Sprite = 225,
            Name = "Véhicule personnel",
            Scale = 0.7,
            Colour = 0
        }
    },

    Position = {
        PositionVehicule = vector3(228.8, -994.08, -99),
        PositionVehiculeHeading = 152,
        PositionVehiculeCam = vector3(228.47, -1002.39, -98),
        PositionVehiculeCamHeading = 0
    },

    MarkerGarage = {
        Distance = 20.0,
        PushEDistance = 3.0,
        MarkerType = 1,
		Scale = {x = 1.0, y = 1.0, z = 1.0},
		Color = {r = 0, g = 255, b = 0, a = 255},
		BobUpAndDown = false,
		FaceCamera = true,
		Rotate = false,
    },

    MarkerDeleteGarage = {
        Distance = 20.0,
        PushEDistance = 3.0,
		MarkerType = 1,
		Scale = {x = 1.5, y = 1.5, z = 1.0},
		Color = {r = 255, g = 0, b = 0, a = 255},
		BobUpAndDown = false,
		FaceCamera = true,
		Rotate = false,
    },

    MenuETNotification = {
        ["Title"] = "",
        ["PressEGarage"] = "Appuyez sur ~INPUT_PICKUP~ pour ouvrir le menu garage.",
        ["PressEDelete"] = "Appuyez sur ~INPUT_PICKUP~ pour ranger votre véhicule.",
        ["GetOuVehicle"] = "~r~Veuillez descendre de votre véhicule.~s~",
        ["VehicleInGarage"] = "Votre véhicule a bien été ranger.",
        ["YouNotInVehicle"] = "~r~Vous n'êtes pas dans un Véhicule",
        ["BlipsOFF"] = "Blips ~r~desactivé",
        ["BlipsON"] = "Blips ~g~activé",
        ["SortieNotWork"] = "~r~La Sortie est Bloqué",
        ["NotYourVehicle"] = "~r~Ceci n'est pas votre Véhicule",
        ["Garage"] = "[~b~%s~s~] %s",
        ["Error1"] = "~r~Vous ne pouvez pas rentrer ce Véhicule",
        ["Trier"] = "Trier par :",
        ["Trier1"] = "Garage",
        ["Trier2"] = "Fourrière"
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
	}
}