local _ENV = PRLF_Core.Env("boutique") -- environnement isolé du module (évite les conflits de variables)

Boutique = {}

Boutique = {

    Framework = "newEsx", -- "esx" = old-esx (with trigger) / "newEsx" = new esx (export) / "standalone" = standalone
    Extended_Name = "es_extended",
    getSharedObject = "esx:getSharedObject",
    playerLoaded = "esx:playerLoaded",
    Mysql = "oxmysql", -- "mysql-async" / "ghmattimysql" / "oxmysql" (don't forget to change in the fxmanifest)


    Name = "Parislife RP",

    -- RegisterKeyMap
    CommandActive = true,
    OpenKeyActive = true,

    CmdName = "boutique",
    DescKeyParameter = "Boutique",
    defaultMapper = "keyboard",
    KeyOpen = "F3",
    --

    GiveCmdName = "giveidboutique",

    NewArrivalCredit = 0, -- Définir le nombre de points boutique à la première connexion du joueur sur votre serveur


    TestVeh = {
        PositionStart = vector4(-899.62, -3298.74, 13.94, 58.0),
        Timer = 30,
        NotificationsStart = "~o~Vous avez 30 secondes pour tester le véhicule.",
        Notifications = {
            { time = 15, message = "~o~Il vous reste 15 secondes." },
            { time = 10, message = "~o~Il vous reste 10 secondes." },
            { time = 5,  message = "~o~Il vous reste 5 secondes." },
            { time = 0,  message = "~r~Vous avez terminé la période d'essai." },
        },
        Function = function(vehicle)
            if DoesEntityExist(vehicle) then
                SetEntityAsMissionEntity(vehicle, true, true)
                TaskWarpPedIntoVehicle(PlayerPedId(), vehicle, -1)
                SetVehicleDoorsLocked(vehicle, 4)
            end
        end,
    },

    -- Change this to your preferred format insert plate. L = letters, N = numbers.
    -- Example : (LLLLNNNN = AAAA1234)
    -- Example : (NNNNLLLL = 0000AAAA)
    -- Example : (NNLL = 00AA)
    -- look at the format of your plates in your owned_vehicles table
    PlateFormat = "LLLLNNNN",
    TableNameVehicle = "owned_vehicles", -- votre table SQL qui stock véhicule garage
    NameOfStoreColomn = "stored",        -- stored / state / the name of your column that allows the vehicle to be garaged
    ValueStored = "1",                   -- the value that puts the vehicle in the garage

    Notifications = {
        NoCoins = "~r~Vous n'avez pas assez de crédits",
        BuyVeh = "~g~Vous avez reçu un nouveau véhicule :",
        BuyWeapon = "~g~Vous avez reçu une nouvelle arme :",
        BuyMoney = "~g~Vous avez reçu :",
        GiveCredits = {
            RefuseIfYour = "~r~Vous ne pouvez pas vous transférer de crédits sur votre propre code boutique.",
            YouHaveReceive = "Vous avez reçu",
            YouHaveReceive2 = "crédit(s) de la part de",
            TransferGood = "La transaction a été effectuée.",
            TransferProblem = "La transaction n'a pas pu être effectuée.",
        }
    },

    ArmeItem = true,

    addAccountMoney = false, -- Si vous préférez utiliser un addaccountmoney que un addMoney.
    AccountName = "cash",    -- Nom de l'account ou faut ajouté l'argent
}

-- type = 'moto' : range le véhicule dans l'onglet « Motos » (sinon « Véhicules »)
Boutique.Vehicles = {
    { model = 'panabo', coins = 1000, speed = 290, seat = 5, img = 'vehicles/panabo', label = '⭐Panabo' },
    { model = 'nac', coins = 1000, speed = 250, seat = 3, img = 'vehicles/nac', label = '⭐Nac' },
    { model = 'tolb135i', coins = 1500, speed = 330, seat = 5, img = 'vehicles/tolb135i', label = '☠️Anzorus XX' },
    { model = 'tol22m5', coins = 1000, speed = 310, seat = 2, img = 'vehicles/tol22m5', label = '⭐Ubermacht Anzorus X' },
    { model = 'tolbmwm4csl', coins = 1000, speed = 310, seat = 2, img = 'vehicles/tolbmwm4csl', label = '⭐Ubermacht Anzorus 1' },
    { model = 'tolthorm4', coins = 1000, speed = 310, seat = 2, img = 'vehicles/tolthorm4', label = '⭐Ubermacht Anzorus 2' },
    { model = 'tolm2f22', coins = 1000, speed = 300, seat = 2, img = 'vehicles/tolm2f22', label = '⭐Ubermacht Cypher T3' },
    { model = 'tolt2tt', coins = 1000, speed = 300, seat = 2, img = 'vehicles/tolt2tt', label = '⭐Ubermacht Cypher T2' },
    { model = 'toli8ks', coins = 1000, speed = 300, seat = 2, img = 'vehicles/toli8ks', label = '⭐Ubermacht Cypher T1' },
    { model = 'tolsent5', coins = 1000, speed = 310, seat = 4, img = 'vehicles/tolsent5', label = '⭐Ubermacht TTS' },
    { model = 'gstsph1b', coins = 1000, speed = 290, seat = 4, img = 'vehicles/gstsph1b', label = '🔥Ubermacht Seraph SUV' },
    { model = 'gstsph1', coins = 1000, speed = 290, seat = 2, img = 'vehicles/gstsph1', label = '🔥Ubermacht Seraph Sedan' },
    { model = 'tolmi8lb', coins = 1000, speed = 290, seat = 2, img = 'vehicles/tolmi8lb', label = '🔥Ubermacht Elec' },
    { model = 'tolurus23', coins = 1000, speed = 290, seat = 4, img = 'vehicles/tolurus23', label = '🔥Toros X' },
    { model = 'tolrs6', coins = 1000, speed = 290, seat = 4, img = 'vehicles/tolrs6', label = '🔥Benefactor Sport Z' },
    { model = 'tolg6322', coins = 1000, speed = 290, seat = 4, img = 'vehicles/tolg6322', label = '🔥Benefactor 4X4' },
    { model = 'tololf7', coins = 1000, speed = 260, seat = 2, img = 'vehicles/tololf7', label = 'BF 3' },
    { model = 'tolrover', coins = 500, speed = 260, seat = 2, img = 'vehicles/tolrover', label = 'Galivanter 1' },
    { model = 'issi2', coins = 500, speed = 100, seat = 2, img = 'vehicles/issi2', label = 'Issi 2' },
    { model = 'tolr1200gsec', coins = 1500, speed = 260, seat = 2, img = 'vehicles/tolr1200gsec', label = '☠️Anzorus R SEC', type = 'moto' },
    { model = 'tol24r1300gs', coins = 1500, speed = 240, seat = 2, img = 'vehicles/tol24r1300gs', label = '☠️Anzorus R 24', type = 'moto' },
    { model = 'rectra', coins = 1000, speed = 200, seat = 2, img = 'vehicles/rectra', label = '🔥Rectra', type = 'moto' },
    { model = 'twin', coins = 1000, speed = 250, seat = 2, img = 'vehicles/twin', label = '⭐Twin', type = 'moto' },
    { model = 'tx7', coins = 1000, speed = 250, seat = 2, img = 'vehicles/tx7', label = '⭐Tx7', type = 'moto' },
    { model = 'blazer4', coins = 500, speed = 200, seat = 2, img = 'vehicles/blazer4', label = '🔥Quad', type = 'moto' },
    { model = 'maxdp', coins = 500, speed = 300, seat = 2, img = 'vehicles/maxdp', label = '🔥Max DP', type = 'moto' },
    { model = 'bati', coins = 500, speed = 500, seat = 2, img = 'vehicles/bati', label = 'Bati 801', type = 'moto' },
    { model = 'bati2', coins = 500, speed = 500, seat = 2, img = 'vehicles/bati2', label = 'Bati 801RR', type = 'moto' },
    { model = 'sanchez', coins = 500, speed = 80, seat = 2, img = 'vehicles/sanchez', label = 'Sanchez', type = 'moto' },
    { model = 'bf400', coins = 500, speed = 180, seat = 2, img = 'vehicles/bf400', label = 'BF400', type = 'moto' },
    { model = 'manana', coins = 500, speed = 100, seat = 2, img = 'vehicles/manana', label = 'Manana' },
    { model = 'jester2', coins = 500, speed = 100, seat = 2, img = 'vehicles/jester2', label = 'Jester 2' },
    { model = 'feltzer2', coins = 500, speed = 100, seat = 2, img = 'vehicles/feltzer2', label = 'Feltzer 2' },
    { model = 'cheetah', coins = 500, speed = 100, seat = 2, img = 'vehicles/cheetah', label = 'Cheetah' },
    { model = 'blista', coins = 500, speed = 100, seat = 2, img = 'vehicles/blista', label = 'Blista' },
    { model = 'baller2', coins = 500, speed = 100, seat = 4, img = 'vehicles/baller2', label = 'Baller 2' },
    { model = 'adder', coins = 500, speed = 100, seat = 2, img = 'vehicles/adder', label = 'Adder' },
    { model = 'panto', coins = 300, speed = 100, seat = 2, img = 'vehicles/panto', label = 'Panto' },
}

Boutique.Helicopters = {
    -- Civils uniquement — sans armement, sans militaire, sans police
    { model = 'maverick',     coins = 3000,  speed = 120, seat = 4, img = 'helicopters/maverick',     label = 'Maverick' },
    { model = 'frogger',      coins = 3000,  speed = 130, seat = 2, img = 'helicopters/frogger',      label = 'Frogger' },
    { model = 'buzzard2',     coins = 3000,  speed = 185, seat = 2, img = 'helicopters/buzzard2',     label = '🔥Buzzard' },
    { model = 'supervolito2', coins = 3000, speed = 180, seat = 4, img = 'helicopters/supervolito2', label = '🔥Super Volito Carbon' },
    { model = 'volatus',      coins = 3000, speed = 170, seat = 6, img = 'helicopters/volatus',      label = '⭐Volatus' },
    { model = 'swift',        coins = 3000, speed = 155, seat = 8, img = 'helicopters/swift',        label = '⭐Swift' },
}

Boutique.Weapons = {
    { label = "⭐Fusil à pompe MK-2", name = "weapon_pumpshotgun_mk2", img = "weapons/weapon_pumpshotgun_mk2", coins = 1000 },
    { label = "⭐MP5", name = "weapon_smg", img = "weapons/weapon_smg", coins = 1000 },
    { label = "⭐UZI", name = "weapon_microsmg", img = "weapons/micro-smg", coins = 1000 },
    { label = "Mini-SMG", name = "weapon_minismg", img = "weapons/minismg", coins = 700 },
    { label = "Pistolet lourd", name = "weapon_heavypistol", img = "weapons/weapon_heavypistol", coins = 700 },
    { label = "Pistolet 9MM", name = "weapon_pistol", img = "weapons/item", coins = 500 },
    { label = "Pied de biche", name = "weapon_crowbar", img = "weapons/weapon_crowbar", coins = 200 },
    { label = "Couteau", name = "weapon_knife", img = "weapons/weapon_knife", coins = 200 },
}

-- Vitrine « Exclusivités VIP » en haut de l'onglet ARMES (non achetables en GoldCoins).
-- vip = label exact du VIP dans Boutique.Tebex : le bouton ouvre sa fiche.
-- img = image dans html/boutique/img/ (sans .png)
Boutique.VipWeapons = {
    { label = "AWP Sniper",  img = "weapons/vip_awp",       vip = "VIP SECRET +" },
    { label = "M249",        img = "weapons/vip_m249",      vip = "VIP SECRET +" },
    { label = "Shotgun Shark", img = "weapons/vip_shotgunshark", vip = "VIP SECRET +" },
    { label = "Wolf Rifle",  img = "weapons/vip_wolfrifle", vip = "VIP SECRET +" },
    { label = "AK-47",       img = "weapons/vip_ak47",      vip = "VIP SECRET", note = "Dès le VIP SECRET" },
}

-- =====================================================================
--  RÉCOMPENSE DU JOUR (roue gratuite, 1 tour par jour)
--  Les chances sont relatives entre elles (weight) : plus c'est haut, plus c'est fréquent.
--  Série : en tournant plusieurs jours d'affilée, le gain du dernier jour est multiplié.
-- =====================================================================
Boutique.Daily = {
    enabled = true,
    streakDays = 7,          -- nombre de jours de la série
    streakMultiplier = 2,    -- gain multiplié le dernier jour de la série
    segments = {
        { coins = 5,   weight = 30, color = "#3b3f4a" },
        { coins = 10,  weight = 25, color = "#2f7bf5" },
        { coins = 15,  weight = 18, color = "#3b3f4a" },
        { coins = 25,  weight = 12, color = "#7c4dff" },
        { coins = 5,   weight = 30, color = "#3b3f4a" },
        { coins = 50,  weight = 7,  color = "#2f7bf5" },
        { coins = 10,  weight = 25, color = "#3b3f4a" },
        { coins = 500, weight = 1,  color = "#e0a800" },
        -- Jackpot : VIP SECRET+ (chance = pourcentage exact, ici 0.01 %)
        { vip = "secrett", label = "VIP SECRET+", img = "vipsecrett", days = 30, chance = 0.01, color = "#b3261e" },
    },

    -- Donne le VIP gagné à la roue. Mets ici l'export ou la commande de ryze_vip.
    -- Tant que c'est vide, le gain est envoyé sur Discord (webhook « coins »)
    -- et le joueur est prévenu qu'un staff va lui donner son VIP.
    -- Exemple : GiveVip = function(source, identifier, grade, days)
    --     exports.ryze_vip:AddVip(source, grade, days)
    --     return true
    -- end,
    GiveVip = nil,
}

Boutique.Money = {
    { label = "Pack Argent 500.000€", count = 500000, img = "money/money1", coins = 500 },
    { label = "Pack Argent 1.000.000€", count = 1000000, img = "money/money2", coins = 1000 },
    { label = "Pack Argent 2.500.000€", count = 2500000, img = "money/money4", coins = 2000 },
    { label = "Pack Argent 5.000.000€", count = 5000000, img = "money/money4", coins = 4000 },
}

-- VIP : ajoute duration, description = { "avantage 1", ... } et notes = { ... }
-- pour afficher le détail quand on clique sur la carte dans l'onglet VIP.
Boutique.Tebex = {
    { label = "VIP GOLD",       img = "vipgold",    price = 39,  link = "https://parisliferp.tebex.io/package/6434187",
        duration = "Pour une durée de 30 jours",
        description = {
            "100€ d'aide de l'État EN PLUS à chaque salaire.",
            "Possibilité de sauvegarder jusqu'à 40 tenues.",
            "Accès au coffre de stockage de 500 KG.",
            "Possibilité de placer 1 coffre de stockage partout dans la ville.",
            "Accès à la musique dans les véhicules (F5).",
            "Accès au WYPE (/register).",
            "Accès à la Télévision.",
            "Accès à la BoomBox.",
            "Accès à des armes blanches exclusives à l'ammunation (Katana, Dagues, Clé à molette...).",
            "Possibilité de poser 20 objets personnalisables (cadres, tapis...) permanents en extérieur.",
        },
        notes = { "Les objets restent tant que l'abonnement est actif.", "Non cumulable." },
    },
    { label = "VIP DIAMANT",    img = "vipdiamant", price = 79,  link = "https://parisliferp.tebex.io/package/6434189",
        duration = "Pour une durée de 30 jours",
        description = {
            "500.000€ offerts chaque mois.",
            "200€ d'aide de l'État EN PLUS à chaque salaire.",
            "Possibilité de sauvegarder jusqu'à 80 tenues.",
            "Assurance gratuite sur tous les véhicules.",
            "Accès au coffre de stockage de 1000 KG.",
            "Possibilité de placer 1 coffre de stockage partout dans la ville.",
            "Accès à la musique dans les véhicules (F5).",
            "Accès au WYPE (/register).",
            "Accès à la Télévision.",
            "Accès à la BoomBox.",
            "Accès à des armes blanches exclusives à l'ammunation (Katana, Dagues, Clé à molette...).",
            "Accès à des accessoires d'armes exclusifs à l'ammunation (viseur, silencieux...).",
            "Accès à des armes lourdes exclusives à l'ammunation (M4A1, MP5...).",
            "Accès à des skins & camouflages d'armes exclusifs à l'ammunation (camouflage or, nacré...).",
            "Accès à des composants d'armes exclusifs.",
            "Accès aux munitions légères et lourdes chaque jour à l'ammunation.",
            "Possibilité de poser 40 objets personnalisables (cadres, tapis...) permanents en extérieur.",
            "Accès au ticket support prioritaire.",
        },
        notes = { "Les objets restent tant que l'abonnement est actif.", "Non cumulable." },
    },
    { label = "VIP SECRET",     img = "vipsecret",  price = 199, link = "https://parisliferp.tebex.io/package/6746200",
        duration = "Pour une durée de 30 jours",
        description = {
            "Accès à l'AK-47 PERMANENTE, exclusivité à l'ammunation.",
            "1.000.000€ offerts chaque mois.",
            "400€ d'aide de l'État EN PLUS à chaque salaire.",
            "Possibilité de sauvegarder jusqu'à 200 tenues.",
            "Assurance gratuite sur tous les véhicules.",
            "Accès au coffre de stockage de 5000 KG.",
            "Possibilité de placer 1 coffre de stockage partout dans la ville.",
            "Réduction de -15% sur l'ensemble des factures (Concessionnaire, Mécano), automatique.",
            "Accès prioritaire aux événements.",
            "Un grade VIP Secret sur Discord (4 salons supplémentaires réservés).",
            "Accès aux salons de discussion Discord réservés aux RSA SECRET.",
            "Accès à la musique dans les véhicules (F5).",
            "Accès au WYPE (/register).",
            "Accès à la Télévision.",
            "Accès à la BoomBox.",
            "Accès à des armes blanches exclusives à l'ammunation (Katana, Dagues, Clé à molette...).",
            "Accès à des accessoires d'armes exclusifs à l'ammunation (viseur, silencieux...).",
            "Accès aux armes lourdes exclusives à l'ammunation (M4A1, MP5...).",
            "Accès aux skins & camouflages d'armes exclusifs à l'ammunation (camouflage or, nacré...).",
            "Accès à des composants d'armes exclusifs.",
            "Accès aux munitions légères et lourdes chaque jour à l'ammunation.",
            "Possibilité de poser 80 objets personnalisables (cadres, tapis...) permanents en extérieur.",
            "Accès au ticket support prioritaire.",
        },
    },
    { label = "VIP SECRET +",   img = "vipsecrett",  price = 299, link = "https://parisliferp.tebex.io/package/6835478",
        duration = "Pour une durée de 30 jours",
        description = {
            "Accès aux armes PERMANENTES AWP SNIPER, WOLF RIFLE, M249, SHOTGUN SHARK et AK-47, exclusivités à l'ammunation.",
            "Accès au SNS PISTOL PERMANENT, exclusivité à l'ammunation.",
            "2.000.000€ offerts chaque mois.",
            "500€ d'aide de l'État EN PLUS à chaque salaire.",
            "Possibilité de sauvegarder jusqu'à 250 tenues.",
            "Assurance gratuite sur tous les véhicules.",
            "Accès au coffre de stockage de 9000 KG.",
            "Possibilité de placer 1 coffre de stockage partout dans la ville.",
            "Réduction de -15% sur l'ensemble des factures (Concessionnaire, Mécano), automatique.",
            "Accès prioritaire aux événements.",
            "Un grade VIP Secret + sur Discord (4 salons supplémentaires réservés).",
            "Accès aux salons de discussion Discord réservés aux RSA SECRET +.",
            "Accès à la musique dans les véhicules (F5).",
            "Accès au WYPE (/registre).",
            "Accès à la Télévision.",
            "Accès à la BoomBox.",
            "Accès à des armes blanches exclusives à l'ammunation (Katana, Dagues, Clé à molette...).",
            "Accès à des accessoires d'armes exclusifs à l'ammunation (viseur, silencieux...).",
            "Accès aux armes lourdes exclusives à l'ammunation (M4A1, MP5...).",
            "Accès à des skins & camouflages d'armes exclusifs à l'ammunation (camouflage or, nacré...).",
            "Accès à des composants d'armes exclusifs.",
            "Accès aux munitions légères et lourdes chaque jour à l'ammunation.",
            "Possibilité de poser 80 objets personnalisables (cadres, tapis...) permanents en extérieur.",
            "Accès au ticket support prioritaire.",
        },
        notes = { "Les objets restent tant que l'abonnement est actif.", "Non cumulable." },
    },
    { label = "200 GoldCoins",  img = "coins",      price = 20,  link = "https://parisliferp.tebex.io/package/6254249" },
    { label = "300 GoldCoins",  img = "coins",      price = 30,  link = "https://parisliferp.tebex.io/package/6254251" },
    { label = "400 GoldCoins",  img = "coins",      price = 30,  link = "https://parisliferp.tebex.io/package/6284812" },
    { label = "500 GoldCoins",  img = "coins",      price = 40,  link = "https://parisliferp.tebex.io/package/6284815" },
    { label = "600 GoldCoins",  img = "coins",      price = 50,  link = "https://parisliferp.tebex.io/package/6284816" },
    { label = "700 GoldCoins",  img = "coins",      price = 70,  link = "https://parisliferp.tebex.io/package/6284817" },
    { label = "1000 GoldCoins", img = "coins",      price = 100, link = "https://parisliferp.tebex.io/package/6284820" },
    { label = "2500 GoldCoins", img = "coins",      price = 200, link = "https://parisliferp.tebex.io/package/6284823" },
}

-- Onglet "NOUVEAUTÉS" affiché dans la boutique : chaque entrée référence un
-- objet déjà défini plus haut via son "type" (vehicle / helicopter / weapon /
-- money / case) et son "index" (position dans Boutique.Vehicles,
-- Boutique.Weapons, etc — en comptant à partir de 1, comme d'habitude en Lua).
-- Rien n'est dupliqué : label, image et prix sont repris automatiquement
-- depuis la table d'origine au moment de l'envoi au NUI.
Boutique.NewItems = {
    { type = "vehicle", index = 1 },
    { type = "vehicle", index = 2 },
    { type = "vehicle", index = 3 },
    { type = "vehicle", index = 23 },
    { type = "vehicle", index = 19 },
    { type = "vehicle", index = 20 },
    { type = "vehicle", index = 21 },
    { type = "vehicle", index = 22 },
    { type = "vehicle", index = 3 },
    { type = "weapon",  index = 3 },
}

-------------- Type of loot --------------

-- "Vehicle" --
-- "Weapon" --
-- "Coin" --
-- "Money" --
-- "Item" --

-- Les gains avec unique = true sont gagnable qu'une seul fois et caisse remboursé si le joueur re tombe dessus.

Boutique.Cases = {

}