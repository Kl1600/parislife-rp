ConfigGarage = {}

ConfigGarage.MarkerDrawDistance = 7.0 -- Distance d'affichage

ConfigGarage.InteractDistance = 2.5   -- Interaction E

ConfigGarage.PromptDistance = 15.0  -- ParislifeRP : la bulle « E » se voit jusqu'à 15 m (E marche sur le point)

ConfigGarage.StoreDistance = 4.0      -- Distance garage

-- ParislifeRP : rond bleu foncé au sol sur le point de sortie (même rond que les points de farm)
-- (l'ancienne flèche : { type = 22, scale = vector3(0.3, 0.3, 0.3), color = { r = 15, g = 36, b = 99, a = 230 } })
ConfigGarage.SpawnMarker = {
    type         = 1,                                    -- cylindre aplati = rond au sol
    scale        = vector3(1.2, 1.2, 0.25),              -- diamètre, épaisseur
    color        = { r = 15, g = 36, b = 99, a = 190 },  -- bleu foncé Parislife
    zOffset      = -0.97,                                -- descend le rond au niveau du sol
    bob          = false,                                -- ne flotte pas
    faceCamera   = false,
    drawDistance = 15.0,                                 -- visible jusqu'à 15 m
}

ConfigGarage.StoreMarker = { type = 36, scale = vector3(0.9, 0.9, 0.9), color = { r = 15, g = 36, b = 99, a = 230 } } -- ParislifeRP : bleu foncé

ConfigGarage.FadeTime = 2000

-- ParislifeRP : PHOTOS DES VÉHICULES du menu garage
--   1. le plus simple : mets  <modèle>.png  dans  html/garage/assets/vehicules/  (ex. flatbed.png)
--   2. ou une adresse web dans la ligne du véhicule :  img = "https://....png"
--   3. sinon la photo officielle GTA ci-dessous (véhicules de base uniquement), puis une silhouette
-- Photo officielle GTA (%s = nom du modèle).
-- Pour un véhicule addon sans photo : ajoute  img = "https://...png"  dans sa ligne, sinon une silhouette s'affiche.
ConfigGarage.ImageUrl = "https://docs.fivem.net/vehicles/%s.webp"

--[[
	Exemple
{
        job       = "nom_du_job" ou {"job1", "job2"} pour plusieurs jobs,
        label     = "Nom affiché dans le menu",
        spawnPoint = vector4(x, y, z, heading),       -- Point de spawn par défaut des véhicules
        markerPos  = vector3(x, y, z),                 -- Position du marker "sortir véhicule"
        storePos   = vector3(x, y, z),                 -- Position du marker "ranger véhicule"
        isHeli     = false,                            -- true = applique les mods performance (hélico)
        vehicles   = {
            { label = "Nom affiché", model = "nom_modele" },
            { label = "Nom", model = "modele", spawn = vector4(...) },      -- spawn custom
            { label = "Nom", model = "modele", plate = "PLAQUE" },          -- plaque custom
            { label = "Nom", model = "modele", livery = 0, color = { primary = 0, secondary = 0 } },
        }
    }
]]

ConfigGarage.Garages = {

	--  HORNYS

	{
		job        = "hornys",
		label      = "Hornys",
		spawnPoint = vector4(1245.8331, -334.9568, 69.0823, 173.6884),
		markerPos  = vector3(1237.2872, -332.0739, 69.0821),
		storePos   = vector3(1250.0785, -334.4140, 69.0822),
		vehicles   = {
			{ label = "Hornys - Bison", model = "bison" },
		}
	},


	--  TAXI

	{
		job        = "taxi",
		label      = "Taxi",
		spawnPoint = vector4(-1236.2510, -274.6437, 37.5716, 297.9279),
		markerPos  = vector3(-1233.914062, -276.885315, 37.741440),
		storePos   = vector3(-1236.2510, -274.6437, 37.5716),
		vehicles   = {
			{ label = "TAXI75 - Rav", model = "Vivanite", spawn = vector4(-1236.2510, -274.6437, 37.5716, 297.9279), plate = "TAXI" },
		}
	},


	--  AMBULANCE (CHU)

	{
		job              = "ambulance",
		label            = "CHU",
		spawnPoint       = vector4(-1821.1965, -372.3331, 40.6691, 140.5159),
		markerPos        = vector3(-1841.96, -371.6475, 40.77042),
		storePos         = vector3(-1830.359, -382.7666, 40.68163),
		deleteStretchers = true,
		vehicles         = {
			{ label = "CHU - Ren. 1",        model = "ambulancemc5",      plate = "CHU" },
			{ label = "CHU - Ren. 2",        model = "ambulancemc6",      plate = "CHU" },
			{ label = "CHU - Ren. 3",        model = "ambulancemc7",      plate = "CHU" },
			{ label = "CHU - Ren. 4",        model = "ambulancemc13",      plate = "CHU" },
		}
	},


	--  POMPIER (BSPP)

	{
		job              = "pompier",
		label            = "BSPP",
		spawnPoint       = vector4(-705.4132, -1471.3881, 4.8433, 57.2125),
		markerPos        = vector3(-694.194580, -1463.304077, 5.877719),
		storePos         = {
			vector3(-704.858459, -1472.208984, 5.873156),
			vector3(445.159882, 195.176117, 103.2510078),
		},
		deleteStretchers = true,
		uniquePlate      = "BSPP",
		vehicles         = {
			{ label = "BSPP - 5K8 2025",   model = "spmc2" },
			{ label = "BSPP - Mekane 4",   model = "Parislife_Vhl50" }, 
			{ label = "BSPP - UN.",        model = "Parislife_Vhl22", spawn = vector4(-763.2805, -1437.5226, 5.0535, 231.9149) },
			{ label = "BSPP - SPMC.",      model = "spmc30" },
			{ label = "BSPP - SPMC 2.",    model = "spmc31" },
			{ label = "BSPP - M (N°1)",    model = "r312pomp" },
			{ label = "BSPP - FA.",        model = "cargeu",          spawn = vector4(-763.2805, -1437.5226, 5.0535, 231.9149) },
			{ label = "BSPP - E.",         model = "Parislife_Vhl43" },
			{ label = "BSPP - R.",         model = "Parislife_Vhl26" },
			{ label = "BSPP - R. 2",       model = "bpsstwo" },
			{ label = "BSPP - R. 4",       model = "bpsstwoo" },
			{ label = "BSPP - Moto.",      model = "Parislife_Vhl36" },
		}
	},


	--  PARIS CUSTOM

	{
		job        = "pariscustom",
		label      = "Paris Custom",
		spawnPoint = vector4(-364.2144, -125.9764, 38.7872, 71.1106),
		markerPos  = vector3(-359.542, -130.2299, 38.69709),
		storePos   = vector3(-363.634216, -126.412651, 38.787334),
		vehicles   = {
			{ label = "Paris.C - Remorque",   model = "flatbed",  spawn = vector4(-364.2144, -125.9764, 38.7872, 71.1106), plate = "PMECA" },
			{ label = "Paris.C - Dépanneuse", model = "towtruck", spawn = vector4(-364.2144, -125.9764, 38.7872, 71.1106), plate = "PMECA" },
		}
	},


	--  PARIS MECA

	{
		job        = "parismeca",
		label      = "Paris Meca",
		spawnPoint = vector4(1011.0573, -2509.4509, 27.7757, 85.2691),
		markerPos  = vector3(-2189.315186, -370.507172, 13.102689),
		storePos   = vector3(-2185.5903, -370.2366, 13.1756),
		vehicles   = {
			{ label = "Paris.M - Remorque",   model = "flatbed",  spawn = vector4(-2185.5903, -370.2366, 13.1756, 167.5182), plate = "PMECA" },
			{ label = "Paris.M - Dépanneuse", model = "towtruck", spawn = vector4(-2185.5903, -370.2366, 13.1756, 167.5182), plate = "PMECA" },
		}
	},


	--  AGENT IMMO

	{
		job        = "realestateagent",
		label      = "Agent Immo",
		spawnPoint = vector4(-706.3929, 280.1182, 83.7633, 355.7366),
		markerPos  = vector3(-716.8821, 273.996, 84.68497),
		storePos   = vector3(-716.4748, 281.0395, 84.53631),
		vehicles   = {
			{ label = "A.Imm - Revolter", model = "revolter" },
			{ label = "A.Imm - Pagotte III", model = "troistrois" },
		}
	},




	--  GRUPPE6

	{
		job        = "gruppe",
		label      = "Gruppe6",
		spawnPoint = vector4(-1036.5035, -1339.2679, 5.0796, 75.7227),
		markerPos  = vector3(-1042.817505, -1349.623169, 5.625782),
		storePos   = vector3(-1036.503540, -1339.267944, 5.079634),
		vehicles   = {
			{ label = "Gruppe6 - Blindé 2025", model = "stockade" },
		}
	},

	--  PIZZA
	{
		job        = "pizza",
		label      = "Pizza",
		spawnPoint = vector4(547.7877, 125.2969, 97.4251, 71.9829),
		markerPos  = vector3(542.167603, 124.031578, 97.677795),
		storePos   = vector3(552.769287, 123.628525, 97.420235),
		vehicles   = {
			{ label = "Pizza - BrioPizza", model = "briopizza" },
		}
	},


	--  AVOCAT / JUSTICE

	{
		job        = { "avocat", "justice" },
		label      = "Garage",
		spawnPoint = vector4(1743.4102, 3622.7927, 34.5750, 211.6809),
		markerPos  = vector3(1759.243774, 3634.696777, 34.903114),
		storePos   = vector3(1758.232056, 3630.158691, 34.858025),
		vehicles   = {
			{ label = "Garage - Trois", model = "troistrois" },
		}
	},


	--  JOURNALISTE

	{
		job        = "journaliste",
		label      = "Journal P.",
		spawnPoint = vector4(-1052.2955, -250.0828, 37.3877, 205.1254),
		markerPos  = vector3(-1057.467, -251.0484, 37.84114),
		storePos   = vector3(-1043.742, -246.0123, 37.83576),
		vehicles   = {
			{ label = "J.P - VHL1", model = "troistrois" },
		}
	},


    --  LTD NORD

	{
		job        = "ltdnord",
		label      = "LTD Nord",
		spawnPoint = vector4(-1052.2955, -250.0828, 37.3877, 205.1254),
		markerPos  = vector3(-1057.467, -251.0484, 37.84114),
		storePos   = vector3(-1043.742, -246.0123, 37.83576),
		vehicles   = {
			{ label = "J.P - VHL1", model = "troistrois" },
		}
	},

	--  CONCESSIONNAIRE (Ay-Luxury)

	{
		job        = "cardealer",
		label      = "Ay-Luxury",
		spawnPoint = vector4(105.2976, -146.1841, 54.3787, 69.1219),
		markerPos  = vector3(107.7445, -148.7723, 54.74884),
		storePos   = vector3(101.5769, -138.9612, 54.7483),
		vehicles   = {
			-- Ajoute tes véhicules ici
		}
	},


	--  LTD

	{
		job        = "ltd",
		label      = "LTD",
		spawnPoint = vector4(-724.2212, -913.2838, 18.7293, 90.1671),
		markerPos  = vector3(-723.9689, -910.4745, 19.29334),
		storePos   = vector3(-723.9036, -916.4382, 19.01392),
		vehicles   = {
			{ label = "LTD - Mule", model = "mule2" },
		}
	},


	--  LTD SUD

	{
		job        = "ltdsud",
		label      = "LTD Sud",
		spawnPoint = vector4(15.5639, -1351.9469, 29.0384, 179.6349),
		markerPos  = vector3(18.38452, -1345.602, 29.28883),
		storePos   = vector3(15.79653, -1340.214, 29.28883),
		vehicles   = {
			{ label = "LTD Sud - Mule", model = "mule2" },
		}
	},


	--  LTD NORD

	{
		job        = "ltdnord",
		label      = "LTD Nord",
		spawnPoint = vector4(121.7023, 6617.1943, 32.0713, 224.8938),
		markerPos  = vector3(119.814049, 6622.836914, 31.949408),
		storePos   = vector3(121.702255, 6617.194336, 32.071251),
		vehicles   = {
			{ label = "LTD Nord - Mule", model = "mule2" },
		}
	},


	--  BAHAMAS

	{
		job        = "bahama",
		label      = "Bahamas",
		spawnPoint = vector4(-1374.1554, -644.9091, 28.5025, 214.1480),
		markerPos  = vector3(-1375.797, -636.5311, 28.67376),
		storePos   = vector3(-1377.744, -639.2991, 28.67376),
		vehicles   = {
			{ label = "Bahamas - Ford Transit",   model = "fordtransitbahama", plate = "BAHA" },
			{ label = "Bahamas - Renault Master", model = "renmasterbahama",   plate = "BAHA" },
			{ label = "Bahamas - Limousine",      model = "stretch",           plate = "BAHA" },
		}
	},


	--  GOUVERNEMENT

	{
		job        = "gouv",
		label      = "Gouvernement",
		spawnPoint = vector4(-492.6219, -596.6864, 30.7026, 179.9854),
		markerPos  = vector3(-494.474548, -598.326660, 31.174473),
		storePos   = vector3(-492.6219, -596.6864, 30.7026),
		vehicles   = {
			{ label = "Gouv - One", model = "autrevl3" },
			{ label = "Gouv - Trois", model = "pe" },
		}
	},


	--  BURGERSHOT

	{
		job        = "burgershot",
		label      = "BurgerShot",
		spawnPoint = vector4(-1166.1357, -888.2769, 13.9266, 123.2870),
		markerPos  = vector3(-1165.732544, -895.799255, 14.006831),
		storePos   = vector3(-1163.948120, -891.540466, 14.116334),
		vehicles   = {
			{ label = "BurgerShot - Burrito",   model = "burrito4",        spawn = vector4(-1166.1357, -888.2769, 13.9266, 123.2870), plate = "BURGER" },
			{ label = "BurgerShot - FoodTruck", model = "voodoofoodtruck", spawn = vector4(-1166.1357, -888.2769, 13.9266, 123.2870), plate = "BURGER" },
		}
	},


	--  CERGY MECA

	{
		job        = "cergymeca",
		label      = "Cergy Méca",
		spawnPoint = vector4(154.8245, 6627.7446, 31.8386, 85.2691),
		markerPos  = vector3(158.458664, 6632.248047, 31.662159),
		storePos   = vector3(154.8245, 6627.7446, 31.8386),
		vehicles   = {
			{ label = "Cergy.M - Remorque",   model = "flatbed",  spawn = vector4(154.8245, 6627.7446, 31.8386, 134.1177) },
			{ label = "Cergy.M - Dépanneuse", model = "towtruck", spawn = vector4(154.8245, 6627.7446, 31.8386, 134.1177) },
		}
	},


	--  CERGY METAUX

	{
		job        = "metaux",
		label      = "Métaux",
		spawnPoint = vector4(1436.255493, 6348.146484, 23.985016, 205.1254),
		markerPos  = vector3(1435.059937, 6353.534180, 23.985016),
		storePos   = vector3(1451.758911, 6350.872070, 23.783146),
		vehicles   = {
			{ label = "Métaux - Camion", model = "cam6", spawn = vector4(1437.3689, 6348.3340, 23.7442, 280.5920) },
		}
	},


	--  FRUITIK

	{
		job        = "fruitik",
		label      = "Fruitik",
		spawnPoint = vector4(178.6602, 6472.5815, 31.6164, 47.8313),
		markerPos  = vector3(173.349365, 6475.094238, 31.931904),
		storePos   = vector3(171.826645, 6481.756836, 31.757391),
		vehicles   = {
			{ label = "Fruitik - Camion", model = "cam5", spawn = vector4(178.6602, 6472.5815, 31.6164, 47.8313) },
		}
	},


	--  TABAC

	{
		job        = "tabac",
		label      = "Tabac",
		spawnPoint = vector4(5325.109863, -5251.322754, 32.580940, 205.1254),
		markerPos  = vector3(5326.023926, -5259.210938, 32.565903),
		storePos   = vector3(5320.192871, -5246.981445, 32.581619),
		vehicles   = {
			{ label = "Tabac - Camion", model = "cam7", spawn = vector4(5326.8228, -5255.3291, 32.3484, 48.3460) },
		}
	},


	--  KEBAB

	{
		job        = "kebab",
		label      = "Kebab",
		spawnPoint = vector4(-1270.0934, -1212.8011, 4.6413, 130.2226),
		markerPos  = vector3(-1269.382568, -1209.577515, 5.030576),
		storePos   = vector3(-1269.377930, -1211.990479, 4.924552),
		vehicles   = {
			{ label = "Kebab - Livraison", model = "cam8", spawn = vector4(-1270.0934, -1212.8011, 4.6413, 130.2226), plate = "KEBAB" },
		}
	},


	--  VIGNE

	{
		job        = "vigne",
		label      = "Vigneron",
		spawnPoint = vector4(-1900.1002, 2035.6686, 140.6284, 161.1258),
		markerPos  = vector3(-1896.350586, 2039.650879, 140.857666),
		storePos   = vector3(-1900.100220, 2035.668579, 140.628357),
		vehicles   = {
			{ label = "Vigneron - BF", model = "bf400", spawn = vector4(-1900.1002, 2035.6686, 140.6284, 161.1258) },
			{ label = "Vigneron - Box", model = "box", spawn = vector4(-1900.1002, 2035.6686, 140.6284, 161.1258) },
		}
	},

	--  HELICO CHU

	{
		job        = "ambulance",
		label      = "CHU - Héliport",
		spawnPoint = vector4(-1867.1989, -352.6003, 58.7096, 138.9137),
		markerPos  = vector3(-1872.744507, -346.555969, 58.037510),
		storePos   = vector3(-1867.867310, -353.849152, 58.035412),
		isHeli     = true,
		vehicles   = {
			{ label = "CHU - Hélico", model = "nksvolitoems", spawn = vector4(-1867.1989, -352.6003, 58.7096, 138.9137) },
		}
	},


	--  HELICO GN

	{
		job        = "gn",
		label      = "GN - Héliport",
		spawnPoint = vector4(-484.7373, 5987.9419, 58.3330, 133.2185),
		markerPos  = vector3(-481.192200, 6002.465332, 56.190899),
		storePos   = vector3(-484.737305, 5987.941895, 58.332973),
		isHeli     = true,
		vehicles   = {
			{ label = "GN - Hélico",      model = "supervolito", spawn = vector4(-484.7373, 5987.9419, 58.3330, 133.2185) },
			{ label = "GN - Hélico GIGN", model = "909_seahawk", spawn = vector4(-484.7373, 5987.9419, 58.3330, 133.2185) },
		}
	},


	--  HELICO POMPIER (BSPP)

	{
		job        = "pompier",
		label      = "BSPP - Héliport",
		spawnPoint = vector4(469.0253, 180.4892, 125.5272, 252.2560),
		markerPos  = vector3(-784.677673, -1459.599487, 6.935382),
		storePos   = vector3(-779.6762, -1464.1754, 7.6179),
		isHeli     = true,
		vehicles   = {
			{ label = "BSPP - Hélico", model = "nksvolito", spawn = vector4(-779.6762, -1464.1754, 7.6179, 292.0011) },
		}
	},

	-- BATEAU BSPP

	
	{
		job        = "pompier",
		label      = "BSPP - Bateau",
		spawnPoint = vector4(-812.6304, -1498.5177, 0.0843, 108.2064),
		markerPos  = vector3(-806.386169, -1496.957520, 1.599680),
		storePos   = vector3(-812.6304, -1498.5177, 0.0843),
		isHeli     = true,
		vehicles   = {
			{ label = "BSPP - Bateau", model = "parislife_vhl51", spawn = vector4(-812.6304, -1498.5177, 0.0843, 108.2064) },
			{ label = "BSPP - Bateau 2", model = "dinghy", spawn = vector4(-812.6304, -1498.5177, 0.0843, 108.2064) },
		}
	},

	{
		job        = "douane",
		label      = "Douane - Hélico",
		spawnPoint = vector4(1557.8729, 863.9382, 77.4873, 242.1731),
		markerPos  = vector3(1566.224976, 856.887024, 77.503853),
		storePos   = vector3(1557.8729, 863.9382, 77.4873),
		isHeli     = true,
		vehicles   = {
			{ label = "Douane - Hélico", model = "doudounae", spawn = vector4(1557.8729, 863.9382, 77.4873, 242.1731) },
		}
	},

		{
		job        = "douane",
		label      = "Douane - Bateau",
		spawnPoint = vector4(-727.2852, -1326.6902, 0.1635, 231.9180),
		markerPos  = vector3(-720.398865, -1325.310181, 1.596289),
		storePos   = vector3(-727.2852, -1326.6902, 0.1635),
		isHeli     = true,
		vehicles   = {
			{ label = "Douane - Hélico", model = "douanemc24", spawn = vector4(-727.2852, -1326.6902, 0.1635, 231.9180) },
		}
	},
}