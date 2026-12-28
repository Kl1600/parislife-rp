Concess             = {}

Concess = {
	jeveuxmarker = true, --- true = Oui | false = Non
	blipsEnable = true, --- true = Oui | false = Non

    ESXTrigger = "esx:getSharedObject",

    ColorMenuR = 11, -- Bannière couleur R
    ColorMenuG = 11, -- Bannière couleur G
    ColorMenuB = 255, -- Bannière couleur B
    ColorMenuA = 150, -- Bannière couleur A
    MenuPositionX = 0,
    MenuPositionY = 0,
}

Marker = {
	Type = 6,
	Color = {R = 0, G = 0, B = 255},
	Size =  {x = 1.0, y = 1.0, z = 1.0},
	DrawDistance = 10,
	DrawInteract = 1.5,
}

Concess.pos = {
	blips = {
		position = {x = -77.930435, y = 63.263474, z = 71.807449}
	},

	vente = { 
		position = {x = -66.938812, y = 78.249763, z = 71.720009}
	},

	catalogue = {
		vector3(-73.012405, 82.605591, 71.719971)
	},

	showroom = {
		menu = {x = -64.789841, y = 77.599197, z = 71.719971},
		show1 = {x = -67.68, y = 68.67, z = 71.09, h = 353.46},
		show2 = {x = -64.56, y = 67.09, z = 71.05, h = 353.46},
		show3 = {x = -61.71, y = 65.29, z = 71.31, h = 353.46},
	},
	
	viewvehicatalogue = {
		position = {x = -74.235016, y = 86.564316, z = 71.864006 -0.9, h = 235.275589}
	},

	posEssai = {
		position = {x = -899.62, y = -3298.74, z = 13.94, h = 58.0}
	},

	spawnvoiture = {
		position = {x = -84.1442, y = 84.9000, z = 71.1101, h = 0.3671}
	},

	-- ParislifeRP : places du parking à côté de la concession.
	-- Utilisées quand le petit garage est déjà occupé par un véhicule.
	-- Une ligne par place : vector4(x, y, z, orientation)
	parking = {
		-- vector4(0.0, 0.0, 0.0, 0.0),
	},

}

-- =====================================================================
--  NOTIFICATIONS — style « Parislife RP » de dNotif
--  Codes couleur : ~g~ vert, ~r~ rouge, ~b~ bleu, ~o~ orange, ~y~ jaune, ~s~ blanc
-- =====================================================================
ConcessNotifTime = 5000
ConcessNotifSubtitle = "Général"

if IsDuplicityVersion() then
    -- Serveur : notif à un joueur (ou -1 pour tout le monde)
    function ConcessNotifyPlayer(target, msg, subtitle, time)
        TriggerClientEvent("dNotif:SendBrandNotif", target, tostring(msg or ""),
            time or ConcessNotifTime, subtitle or ConcessNotifSubtitle)
    end
else
    -- Client : notif au joueur local
    function ConcessNotify(msg, subtitle, time)
        msg = tostring(msg or "")
        if GetResourceState("dNotif") == "started" then
            exports["dNotif"]:SendBrandNotif(msg, time or ConcessNotifTime, subtitle or ConcessNotifSubtitle)
        elseif ESX then
            ESX.ShowNotification(msg)
        end
    end
end

-- =====================================================================
--  ANTI-SPAM DE LA TOUCHE U (clés du véhicule)
-- =====================================================================
ConcessKeyCooldown = 1000      -- délai minimum entre deux appuis sur U (ms)
ConcessKeyNotifMax = 3         -- nombre max de notifs de clés...
ConcessKeyNotifWindow = 10000  -- ...sur cette durée (ms). Au-delà : plus de notif
                               -- tant que le joueur n'a pas arrêté de spammer.
