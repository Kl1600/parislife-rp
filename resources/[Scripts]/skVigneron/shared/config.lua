Config = {} 
Config.vESX = "new" -- old: Si vous utilisez TriggerEvent('esx:getSharedObject') / new: si vous utilisez "exports["es_extended"]:getSharedObject()"
Config.Notif = "OX" -- "ESX" ou "OX" our "OKOK"
Config.RecolteOxTarget = false 


Config.Job = {
    name = "vigne",
    label = "Vigneron",
    event = "skVigneron",
    plate = "VIGNE",
    color = "#800080"
}

Config.SalaireMax = 200 -- Salaire maximum que le patron peut définir pour le salaire 
Config.VenteSociety = 50 -- Argent reçu par unité de caisse de raisin vendu pour la société
Config.VenteJoueur = 50 -- Argent reçu par unité de caisse de raisin vendu pour l'employé (0 = désactivé)
Config.MarkerFarm = 1

Config.Blips = {
    Modele = 85,
    Taille = 0.7,
    Couleur = 4,
    Text = "Vigneron"
}

Config.State = { 
    Coffre = true, 
    Vestiaire = true, 
    Garage = false, 
    Gestion = true,
    Recolte = true, 
    TraitementRun = true,  
    TraitementCivil = true,
    Vente = true 
}

Config.Time = { -- Configuration des temps en secondes
    Recolte = 5, 
    CaisseRaisin = 5,
    JusRaisin = 5, 
    Vente = 5,
}

Config.Run = {
    Recolte = 2, -- Nombre de grappe de raisin lors d'une récolte
    TraitementCaisseRaisin = {
        remove = 2, -- Nombre de grappe de raisin retirer lors du traitement 
        add = 1 -- Nombre de caisse de raisin ajouter lors du traitement 
    },
    TraitementJusRaisin = {
        remove = 3, -- Nombre de grappe de raisin retirer lors du traitement 
        add = 1-- Nombre de jus de raisin ajouter lors du traitement 
    },
    Vente = 2 -- Nombre de caisse de raisin vendu lors de la vente
}

Config.Item = { 
    Recolte = "grappe_raisin", -- Item donné lors de la récolte
    CaisseRaisin = "caisse_raisin", -- Item donné lors du traitement run  
    JusRaisin = "jus_raisin"  -- Item donné lors du traitement civil
}

Config.Garage = { -- Liste des véhicules 
{ Label = "Caracara", Modele = "caracara2", GradeRequit = 0 },
}

Config.JusRaisin  = { -- esx_basicneeds necessaire
    Consommable = true, -- Si vous souhaitez que le jus de raisin sois consommable
    Faim = 5, -- Pourcentage ajouter a la faim 
    Soif = 10 --Pourcentage ajouter a la soif
}

Config.Coffre = { -- ox_inventory necessaire 
    slots = 50, -- Slots maximum dans le coffre
    weight = 500000, -- Pois maximum dans le coffre
    minGrade = 2, -- Grade requis pour accéder au coffre 
}

sendFacture = function(player, job, raison, montant) -- Fonction utilisée pour l'envoi des factures si vous ne possédez pas le script skFactureV2
    TriggerServerEvent('esx_billing:sendBill', GetPlayerServerId(player), 'society_'..job, "Vigneron", montant, true)
end 

Config.Position = { 
    Garage = { -- Position du menu, spawn du véhicule et rangement du véhicule pour le garage
        Menu = vector4(-1891.8489990234, 2039.8050537109, 140.88781738281, 339.03430175781),
        SpawnCar = vector4(-1895.8403320313, 2034.1284179688, 140.74154663086, 160.55805969238),
        Rangement = vector3(-1902.0970458984, 2029.6075439453, 140.74035644531)
    },
    Vigne = { -- Récolte utilisé pour les runs
        vector4(-1859.5260009766, 2097.6228027344, 138.77857971191, 25.02321434021),
        vector4(-1850.9996337891, 2101.5244140625, 138.59420776367, 32.142604827881),
        vector4(-1846.1560058594, 2103.7961425781, 138.65286254883, 29.312099456787),
        vector4(-1840.0482177734, 2106.8491210938, 138.14381408691, 11.288148880005),
        vector4(-1833.4877929688, 2109.8310546875, 136.85235595703, 11.848518371582),
        vector4(-1827.1517333984, 2112.82421875, 135.22300720215, 20.974018096924),
        vector4(-1820.162109375, 2116.078125, 133.5813293457, 15.747997283936),
        vector4(-1813.8129882813, 2119.080078125, 132.27255249023, 15.591376304626),
        vector4(-1807.1197509766, 2122.0087890625, 130.98440551758, 26.906112670898),
        vector4(-1801.2248535156, 2124.8002929688, 130.42402648926, 30.103773117065),
        vector4(-1793.5910644531, 2128.3840332031, 130.23426818848, 5.3132085800171),
        vector4(-1785.232421875, 2132.3359375, 130.3794708252, 23.780607223511)
    },
    Blips = vector3(-1889.888671875, 2046.5113525391, 140.87171936035), -- Position du blips vigneron (nil = désactivé)
    Vestiaire = vector4(-1887.3391113281, 2069.9409179688, 145.5736541748, 342.53076171875), -- Position du vestiaire pour les employés
    Gestion = vector4(-1897.712, 2067.45, 141.0208, 150.25106811523), -- Positition de la gestion d'entreprise     vector3(-1897.712, 2067.45, 141.0208)
    Coffre = vector4(-1876.639, 2059.917, 141.006, 159.53034973145), -- Position du coffre de l'entreprise       vector3(-1876.639, 2059.917, 141.006)
    TraitementCaisseRaisin = vector3(-54.919456481934, 1913.00390625, 195.36134338379), -- Traitement utilisé pour les runs
    TraitementJusRaisin = vector3(811.33605957031, 2179.4020996094, 52.38102722168), -- Traitement utilisé pour la vente au civils
    Vente = vector3(-169.0167388916, -34.758628845215, 52.443359375) -- Vente utilisé pour les runs
}

Config.Vestiaire = { -- Configuration des tenues
    {
        Label = "Tenue 1", -- Nom de la tenue
        GradeRequit = 1, -- Grade requis pour mettre la tenue
        Variations = {
            male = { -- Skin pour les hommes
                ['bags_1'] = 128, ['bags_2'] = 0,
                ['tshirt_1'] = 15, ['tshirt_2'] = 0,
                ['torso_1'] = 304, ['torso_2'] = 9,
                ['arms'] = 108,  ['arms_2'] = 0,
                ['pants_1'] = 170, ['pants_2'] = 9,
                ['shoes_1'] = 109, ['shoes_2'] = 0,
                ['mask_1'] = 207, ['mask_2'] = 6,
                ['bproof_1'] = 120,
                ['chain_1'] = 0, ['chain_2'] = 0,
                ['helmet_1'] = -1, ['helmet_2'] = 0, 
            },
            female = { -- Skin pour les femmes
                ['bags_1'] = 128, ['bags_2'] = 0,
                ['tshirt_1'] = 15, ['tshirt_2'] = 0,
                ['torso_1'] = 304, ['torso_2'] = 9,
                ['arms'] = 108,  ['arms_2'] = 0,
                ['pants_1'] = 170, ['pants_2'] = 9,
                ['shoes_1'] = 109, ['shoes_2'] = 0,
                ['mask_1'] = 207, ['mask_2'] = 6,
                ['bproof_1'] = 120,
                ['chain_1'] = 0, ['chain_2'] = 0,
                ['helmet_1'] = -1, ['helmet_2'] = 0, 
            }
        },
    },
    {
        Label = "Tenue 2",
        GradeRequit = 2,
        Variations = {
            male = {
                ['bags_1'] = 42, ['bags_2'] = 0,
                ['tshirt_1'] = 15, ['tshirt_2'] = 0,
                ['torso_1'] = 2, ['torso_2'] = 9,
                ['arms'] = 1,  ['arms_2'] = 0,
                ['pants_1'] = 100, ['pants_2'] = 9,
                ['shoes_1'] = 1, ['shoes_2'] = 0,
                ['mask_1'] = 235, ['mask_2'] = 6,
                ['bproof_1'] = 120,
                ['chain_1'] = 0, ['chain_2'] = 0,
                ['helmet_1'] = -1, ['helmet_2'] = 0,
            },
        },
    },
}

Config.Text = {
    ["item:recolte"] = "grappes",
    ["ox_target:label"] = "Récolter du Raisin",
    ["f6:pos:recolte"] = "Récolte - Raisin",
    ["f6:pos:traitement1"] = "Traitement - Caisse de raisin",
    ["f6:pos:traitement2"] = "Traitement - Jus de raisin",
    ["f6:pos:vente"] = "Vente - Caisse de raisin",
    ["f6:pos:notif:traitement1"] = "Caisse de raisin",
    ["f6:pos:notif:traitement2"] = "Jus de raisin",

    ["textui:recolte"] = "[E] - Récolter",
    ["textui:traitement1"] = "[E] - Traitement (Caisse)",
    ["textui:traitement2"] = "[E] - Traitement (Jus)",
    ["textui:vente"] = "[E] - Vendre"
}

Config.qsInventory = { 
    saveClothe = true 
}