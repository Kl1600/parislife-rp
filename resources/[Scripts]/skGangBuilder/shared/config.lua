Config = {} 

Config.vESX = "new" --old: Si vous utilisez TriggerEvent('esx:getSharedObject') / new: si vous utilisez "exports["es_extended"]:getSharedObject()"
Config.MoneyForCraftWeapon = "money" -- Type d'argent utilisé pour le création d'une arme 
Config.ItemMenotte = nil -- Nom de l'item requis pour menotter (nil = désactivé)
Config.Bind = "F7" -- Touche du menu gang
Config.Notif = "ESX" -- "ESX" ou "OX" our "OKOK"
Config.NameCommand = "builder" -- Commande pour ouvrir le builder

Config.UseBlips = false -- Si vous souhaitez utilisé les blips pour les gangs

Config.PropsMenotte = { -- Clothe pour les menottes (PV_COMP_TEEF)
    Male = 41, 
    Female = 25
}

Config.StateInteract = {
    Fouiller = false, 
    Menotter = false, 
    Escorter = false, 
    Recruter = false 
}


Config.State = {
    Garage = true, 
    Rangement = true,
    Vestiaire = false, 
    Coffre = true, 
    Boss = true,
    F7 = true
}

Config.Coffre = {
    slots = 50, -- Slots maximum dans un coffre 
    maxWeight = 500000 -- Capacité maximum dans un coffre 
}

Config.Garage = { -- Custom sur le véhicule (nil = désactivé)
    Fenetre = 1, -- Couleur des fenetres (0: Sans teinte, 1: Teinte noir)
    Engine = 4, -- Niveaux du Moteur
    Frein = 4, -- Niveaux des Freins
    Transmission = 4, -- Niveaux des Transmission 
    Suspension = 3, -- Niveaux des Suspension
    Turbo = true, -- Activation du Turbo
}

Config.Time = {
    Tenue = 3, -- Temps pour mettre une tenue via le vestiaire (secondes)
    CraftWeapon = 10, -- Temps de création d'une arme (secondes)
    Blanchiment = 0.5 -- Temps pour blanchir 1000$ (secondes) 
}

Config.Admin = { -- Groupe d'acces au builder
    "superadmin",
    "admin"
}

Config.Webhook = { 
    Link = "", --Webhook pour les logs 
    FuseauHoraire = (1 * 3600) - (2 * 60), --Décalage horaire (1 = heure / 2 = minutes)
    Color = 0 --Couleur des logs (en decimal)
}

Config.Table = { -- NE PAS TOUCHER 
    double = true,
    job = "jobs2", 
    grade = "job2_grades",
    job_name = "job2_name",
    gradeDefault = "unemployed2"
}

Config.qsInventory = { 
    saveClothe = false 
}

Config.Features = {  
    ClassicCoffre = false, 
    SkinGrade = false,
    FouilleCMD = nil
}
