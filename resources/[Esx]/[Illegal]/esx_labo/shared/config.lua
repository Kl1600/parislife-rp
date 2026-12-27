DrugsHandler = {}

Config = Config or {}

-- Jobs autorisés à démanteler un point de blanchiment
Config.PoliceJobs = { "police", "gn", "municipale", "douane" }
-- Durée d'indisponibilité du point après un démantèlement (en heures)
Config.DismantleDurationHours = 24
-- Nombre minimum requis EN LIGNE, POUR CHACUN des jobs ci-dessus (pas un
-- total cumulé) : ex. 1 = il faut au moins 1 policier ET 1 gn ET
-- 1 municipale ET 1 douane en ligne pour pouvoir démanteler.
Config.MinPerPoliceJob = 1
-- En plus de la condition ci-dessus, nombre minimum TOTAL (tous ces jobs
-- confondus) requis en ligne pour pouvoir démanteler.
Config.MinTotalPoliceToDismantle = 15
-- Heure (heure de Paris, 24h) à partir de laquelle le démantèlement est autorisé
Config.DismantleStartHour = 20

-- Webhook Discord : log envoyé à chaque blanchiment réussi
Config.DiscordWebhookURL = "https://discord.com/api/webhooks/1551079564841852930/G7A1rI00tLgc0OZ1lhavZzHXwpyosMQbkYTjNf5G_BDYDwFOBZNzeiY2d0nDIKYvIjdJ"
-- Webhook Discord : log envoyé à chaque démantèlement de point
Config.DiscordWebhookURLDismantle = "https://discord.com/api/webhooks/1551082269912072205/mCk43ePBJofMU9D-DEstug8UgKXECvXsd4TqvmZgCkdB5viFUxE5_3AlD43aR-H9Acf-"

-- Point de blanchiment (freezone : accessible à tout joueur ayant un job2,
-- plus besoin de contrôler un territoire pour l'utiliser)
DrugsHandler.Blanchissement = {
    {
        label         = "Blanchiment d'argent",
        position      = vector3(551.185303, -2043.131226, 1.898160), -- même point que l'ancien menu illégal
        requiredMoney = 50000, -- Si tu veux rien mettre tu mets minimum 1€
        percent       = 10,    -- % prélevé au passage (30 = ex: 100 000€ sale -> 70 000€ propre)
        markerColor   = { r = 0, g = 255, b = 0 }, -- gros point vert
        markerRadius  = 3.0,
        visibleDist   = 30.0, -- distance à partir de laquelle le marker devient visible
        interactDist  = 2.0,
        animDuration  = 15000, -- durée de l'animation de blanchiment (ms)
    },
    {
        label         = "Blanchiment d'argent",
        position      = vector3(2193.312012, 5596.781250, 53.765236),
        requiredMoney = 50000,
        percent       = 10,
        markerColor   = { r = 0, g = 255, b = 0 },
        markerRadius  = 3.0,
        visibleDist   = 30.0,
        interactDist  = 2.0,
        animDuration  = 15000,
    }
}

-- Ici point (Anzor)
DrugsHandler.traitement = {
    ["Meth"] = {
        position = vector3(1033.619507, -1595.286377, 14.336441),
        heading = 87.9260, 

        requiredItem = 5, -- Require 2 bread
        item_remove = "meth",

        itemAdding = 1, -- Add 4 water and delete 2 bread
        item_add = "meth_pooch",
    },
    ["Weed"] = {
        position = vector3(1719.343506, 4765.265137, 42.002975),
        heading = 269.7787, 
        
        requiredItem = 5, -- Require 2 bread
        item_remove = "weed",

        itemAdding = 1, -- Add 4 water and delete 2 bread
        item_add = "weed_pooch",
    },
    ["Crack"] = {
        position = vector3(736.187805, -706.692993, 32.133759),
        heading = 95.1052, 
        
        requiredItem = 5, -- Require 2 bread
        item_remove = "crack",

        itemAdding = 1, -- Add 4 water and delete 2 bread
        item_add = "pochoncrack",
    },
    ["Cocaïne"] = {
        position = vector3(193.722046, -2210.926025, 6.983257),
        heading = 91.1080, 

        requiredItem = 5, -- Require 2 bread
        item_remove = "coke",

        itemAdding = 1, -- Add 4 water and delete 2 bread
        item_add = "coke_pooch",
        
    }
}