local _ENV = PRLF_Core.Env("ltd") -- environnement isolé du module (évite les conflits de variables)

Config = Config or {}

-- Prix de revente (facturation des produits depuis la tablette F6 / le menu contextuel)
-- « Sell » sur chaque article = prix officiel de revente.
-- Article sans « Sell » : prix fournisseur × LtdMarge.
Config.LtdMarge = 1.5

-- Produits vendus au magasin mais absents du stock fournisseur (facturables quand même)
Config.LtdExtraSell = {
    { Name = 'Menu',            Sell = 300 },
    { Name = 'Flare à la main', Sell = 400 },
    { Name = 'Petit Pétard',    Sell = 100 },
    { Name = 'Pétard Moyen',    Sell = 110 },
    { Name = 'Grand Pétard',    Sell = 120 },
    { Name = 'Pyro Pétard',     Sell = 150 },
}

Config.rLTD = {
    ["ltd"] = {
        BlipLTD = true,      -- Affichage du blip (true = oui, false = non)

        BlipLTDId = 52,      -- Id du blip voir: https://wiki.gtanet.work/index.php?title=Blips
        BlipLTDTaille = 0.7, -- Taille du blip
        BlipLTDCouleur = 7,  -- Couleur du blip voir: https://wiki.gtanet.work/index.php?title=Blips
        BlipLTDRange = true, -- Garder le blip sur la map (true = désactiver, false = activé)
        BlipLTDName = "LTD Centre",

        MarkerType = 1,                                        -- Pour voir les différents type de marker: https://docs.fivem.net/docs/game-references/markers/
        MarkerSizeLargeur = 0.9,                               -- Largeur du marker
        MarkerSizeEpaisseur = 0.9,                             -- Épaisseur du marker
        MarkerSizeHauteur = 0.9,                               -- Hauteur du marker
        MarkerDistance = 7.0,                                  -- Distane de visibiliter du marker (1.0 = 1 mètre)
        MarkerColorR = 149,                                    -- Voir pour les couleurs RGB: https://www.google.com/search?q=html+color+picker&rlz=1C1GCEA_enFR965FR965&oq=html+color+&aqs=chrome.2.69i59j0i131i433i512j0i512l5j69i60.3367j0j7&sourceid=chrome&ie=UTF-8
        MarkerColorG = 12,                                     -- Voir pour les couleurs RGB: https://www.google.com/search?q=html+color+picker&rlz=1C1GCEA_enFR965FR965&oq=html+color+&aqs=chrome.2.69i59j0i131i433i512j0i512l5j69i60.3367j0j7&sourceid=chrome&ie=UTF-8
        MarkerColorB = 205,                                    -- Voir pour les couleurs RGB: https://www.google.com/search?q=html+color+picker&rlz=1C1GCEA_enFR965FR965&oq=html+color+&aqs=chrome.2.69i59j0i131i433i512j0i512l5j69i60.3367j0j7&sourceid=chrome&ie=UTF-8
        MarkerOpacite = 180,                                   -- Opacité du marker (min: 0, max: 255)
        MarkerSaute = false,                                   -- Si le marker saute (true = oui, false = non)
        MarkerTourne = false,                                  -- Si le marker tourne (true = oui, false = non)

        Text = "Appuyer sur [E] pour accèder au fournisseur!", -- Text écris lors de l'approche du blip voir: https://discord.gg/dkHFBkBBPZ Channel couleur pour changer la couleur du texte
        TextCoffre = "Appuyer sur [E] pour accèder au coffre!",
        TextBoss = "Appuyer sur [E] pour accèder au action ~p~patron!",

        StockItem = {
            { Name = 'Cola',                     Item = 'Cola',                   Price = 10, Sell = 50,   Limit = 100, Taked = 0 },
            { Name = 'Cigarette',                Item = 'cigarette',              Price = 10, Sell = 50,   Limit = 100, Taked = 0 },
            { Name = 'Kit de Réparation',        Item = 'kit_meca',               Price = 300, Sell = 600,  Limit = 200, Taked = 0 },
            { Name = 'Skateboard',               Item = 'skateboard',             Price = 1000, Sell = 2000, Limit = 100, Taked = 0 },
            { Name = 'BMX',                      Item = 'bmx',                    Price = 1000, Sell = 2000, Limit = 50,  Taked = 0 },
            { Name = 'Détécteur de Métaux',      Item = 'ddm',                    Price = 100, Sell = 400,  Limit = 50,  Taked = 0 },
            { Name = 'Canne à Pêche',            Item = 'fishingrod',             Price = 50, Sell = 200,   Limit = 50,  Taked = 0 },
            { Name = 'Appat',                    Item = 'fishbait',               Price = 40, Sell = 70,   Limit = 400, Taked = 0 },
            { Name = 'Téléphone',                Item = 'phone',                  Price = 400, Sell = 600,  Limit = 100, Taked = 0 },
            { Name = 'Tablette',                 Item = 'tablette',               Price = 600, Sell = 900,  Limit = 100, Taked = 0 },
            { Name = 'Jumelles',                 Item = 'binoculars',             Price = 100, Sell = 300,  Limit = 100, Taked = 0 },
            { Name = 'Bloc-Notes',               Item = 'notepad',                Price = 100, Sell = 200,  Limit = 100, Taked = 0 },
            { Name = 'Assiette de Salade Cesar', Item = 'devkit_caesarsalad',     Price = 50, Sell = 250,   Limit = 50,  Taked = 0 },
            { Name = 'Assiette de Cobb Salade',  Item = 'devkit_cobbsalad',       Price = 50, Sell = 250,   Limit = 50,  Taked = 0 },
            { Name = 'Spray',                    Item = 'spray',                  Price = 500, Sell = 800,  Limit = 20,  Taked = 0 },
            { Name = 'Nettoyant de Spray',       Item = 'spray_remover',          Price = 350, Sell = 500,  Limit = 100, Taked = 0 },
            { Name = 'Mortier 16 Coup',          Item = 'fireworks_box_normal',   Price = 1500, Sell = 2500, Limit = 100, Taked = 0 },
            { Name = 'Fusée',                    Item = 'fireworks_rocket',       Price = 100, Sell = 200,  Limit = 100, Taked = 0 },
            { Name = 'Puissant Pétard',          Item = 'fireworks_pyro_mega',    Price = 200, Sell = 500,  Limit = 100, Taked = 0 },
            { Name = 'Pyro Mitraillette Long',   Item = 'fireworks_pyro_ruglong', Price = 150, Sell = 300,  Limit = 100, Taked = 0 },
            { Name = 'Fumigène Rose',            Item = 'fireworks_pyro_flare1',  Price = 250, Sell = 500,  Limit = 100, Taked = 0 },
            { Name = 'Fumigène Rouge',           Item = 'fireworks_pyro_flare2',  Price = 250, Sell = 500,  Limit = 100, Taked = 0 },
            { Name = 'Fumigène Bleu',            Item = 'fireworks_pyro_flare3',  Price = 250, Sell = 500,  Limit = 100, Taked = 0 },

            { Name = 'Ticket Bronze',            Item = 'ticket_bronze',          Price = 100, Sell = 150,  Limit = 50,  Taked = 0 },
            { Name = 'Ticket Argent',            Item = 'ticket_argent',          Price = 200, Sell = 350,  Limit = 50,  Taked = 0 },
            { Name = 'Ticket Or',                Item = 'ticket_or',              Price = 500, Sell = 750,  Limit = 50,  Taked = 0 },
            { Name = 'Ticket Diamant',           Item = 'ticket_diamant',         Price = 1000, Sell = 1500, Limit = 50,  Taked = 0 },
        },

        CharNotif = "CHAR_STRAWBERRY",
        lang = {
            title_f6 = "LTD Centre 24/7",
            title_sendBilling = 'Banque Regionale ~g~ltd centre',
            sub_sendBilling = 'Facture envoyée : ',

            notif_title = 'LTD Centre 🏪',
            notif_recruit = 'Le LTD 24/7 recrute ! 🏪\n\n🙋‍♂️ Rendez-vous dans notre magasin pour plus d\'informations.',
            notif_close =
            'Le LTD 24/7 est actuellement ~r~fermé ~s~. ❌\n\n🙋‍♂️ Nos vendeurs seront de retour dans quelques instants ',
            notif_open = 'Le LTD 24/7 est actuellement ~g~ouvert ~s~. ✅\n\n🙋‍♂️ Nos vendeurs nous attendent !',
        },

        Positions = {
            Stock = {
                vector3(2747.998535, 3472.999512, 55.673161)
            },
            Historique = {
                vector3(-709.203552, -904.250916, 19.215588)
            },
        }
    },
    ["ltdsud"] = {
        BlipLTD = true,      -- Affichage du blip (true = oui, false = non)

        BlipLTDId = 52,      -- Id du blip voir: https://wiki.gtanet.work/index.php?title=Blips
        BlipLTDTaille = 0.7, -- Taille du blip
        BlipLTDCouleur = 7,  -- Couleur du blip voir: https://wiki.gtanet.work/index.php?title=Blips
        BlipLTDRange = true, -- Garder le blip sur la map (true = désactiver, false = activé)
        BlipLTDName = "LTD Centre",

        MarkerType = 1,                                        -- Pour voir les différents type de marker: https://docs.fivem.net/docs/game-references/markers/
        MarkerSizeLargeur = 0.9,                               -- Largeur du marker
        MarkerSizeEpaisseur = 0.9,                             -- Épaisseur du marker
        MarkerSizeHauteur = 0.9,                               -- Hauteur du marker
        MarkerDistance = 7.0,                                  -- Distane de visibiliter du marker (1.0 = 1 mètre)
        MarkerColorR = 149,                                    -- Voir pour les couleurs RGB: https://www.google.com/search?q=html+color+picker&rlz=1C1GCEA_enFR965FR965&oq=html+color+&aqs=chrome.2.69i59j0i131i433i512j0i512l5j69i60.3367j0j7&sourceid=chrome&ie=UTF-8
        MarkerColorG = 12,                                     -- Voir pour les couleurs RGB: https://www.google.com/search?q=html+color+picker&rlz=1C1GCEA_enFR965FR965&oq=html+color+&aqs=chrome.2.69i59j0i131i433i512j0i512l5j69i60.3367j0j7&sourceid=chrome&ie=UTF-8
        MarkerColorB = 205,                                    -- Voir pour les couleurs RGB: https://www.google.com/search?q=html+color+picker&rlz=1C1GCEA_enFR965FR965&oq=html+color+&aqs=chrome.2.69i59j0i131i433i512j0i512l5j69i60.3367j0j7&sourceid=chrome&ie=UTF-8
        MarkerOpacite = 180,                                   -- Opacité du marker (min: 0, max: 255)
        MarkerSaute = false,                                   -- Si le marker saute (true = oui, false = non)
        MarkerTourne = false,                                  -- Si le marker tourne (true = oui, false = non)

        Text = "Appuyer sur [E] pour accèder au fournisseur!", -- Text écris lors de l'approche du blip voir: https://discord.gg/dkHFBkBBPZ Channel couleur pour changer la couleur du texte
        TextCoffre = "Appuyer sur [E] pour accèder au coffre !",
        TextBoss = "Appuyer sur [E] pour accèder au action patron !",

        StockItem = {
            { Name = '⭐ Cola', Item = 'Cola', Price = 10, Sell = 50, Limit = 100, Taked = 0 },
            { Name = '⭐ Cigarette', Item = 'cigarette', Price = 10, Sell = 50, Limit = 100, Taked = 0 },
            { Name = '⭐ Kit de Réparation', Item = 'kit_meca', Price = 300, Sell = 600, Limit = 200, Taked = 0 },
            { Name = '⭐ Skateboard', Item = 'skateboard', Price = 1000, Sell = 2000, Limit = 100, Taked = 0 },
            { Name = '⭐ BMX', Item = 'bmx', Price = 1000, Sell = 2000, Limit = 50, Taked = 0 },
            { Name = '⭐ Détécteur de Métaux', Item = 'ddm', Price = 100, Sell = 400, Limit = 50, Taked = 0 },
            { Name = '⭐ Canne à Pêche', Item = 'fishingrod', Price = 50, Sell = 200, Limit = 50, Taked = 0 },
            { Name = '⭐ Appat', Item = 'fishbait', Price = 40, Sell = 70, Limit = 400, Taked = 0 },
            { Name = '⭐ Téléphone', Item = 'phone', Price = 400, Sell = 600, Limit = 100, Taked = 0 },
            { Name = '⭐ Tablette', Item = 'tablette', Price = 600, Sell = 900, Limit = 100, Taked = 0 },
            { Name = '⭐ Jumelles', Item = 'binoculars', Price = 100, Sell = 300, Limit = 100, Taked = 0 },
            { Name = '⭐ Bloc-Notes', Item = 'notepad', Price = 100, Sell = 200, Limit = 100, Taked = 0 },
            { Name = '⭐ Assiette de Salade Cesar', Item = 'devkit_caesarsalad', Price = 50, Sell = 250, Limit = 50, Taked = 0 },
            { Name = '⭐ Assiette de Cobb Salade', Item = 'devkit_cobbsalad', Price = 50, Sell = 250, Limit = 50, Taked = 0 },
            { Name = '⭐ Spray', Item = 'spray', Price = 500, Sell = 800, Limit = 20, Taked = 0 },
            { Name = '⭐ Nettoyant de Spray', Item = 'spray_remover', Price = 350, Sell = 500, Limit = 100, Taked = 0 },
            { Name = '⭐ Mortier 16 Coup', Item = 'fireworks_box_normal', Price = 1500, Sell = 2500, Limit = 100, Taked = 0 },
            { Name = '⭐ Fusée', Item = 'fireworks_rocket', Price = 100, Sell = 200, Limit = 100, Taked = 0 },
            { Name = '⭐ Puissant Pétard', Item = 'fireworks_pyro_mega', Price = 200, Sell = 500, Limit = 100, Taked = 0 },
            { Name = '⭐ Pyro Mitraillette Long', Item = 'fireworks_pyro_ruglong', Price = 150, Sell = 300, Limit = 100, Taked = 0 },
            { Name = '⭐ Fumigène Rose', Item = 'fireworks_pyro_flare1', Price = 250, Sell = 500, Limit = 100, Taked = 0 },
            { Name = '⭐ Fumigène Rouge', Item = 'fireworks_pyro_flare2', Price = 250, Sell = 500, Limit = 100, Taked = 0 },
            { Name = '⭐ Fumigène Bleu', Item = 'fireworks_pyro_flare3', Price = 250, Sell = 500, Limit = 100, Taked = 0 },

            { Name = '⭐ Ticket Bronze', Item = 'ticket_bronze', Price = 100, Sell = 150, Limit = 50, Taked = 0 },
            { Name = '⭐ Ticket Argent', Item = 'ticket_argent', Price = 200, Sell = 350, Limit = 50, Taked = 0 },
            { Name = '⭐ Ticket Or', Item = 'ticket_or', Price = 500, Sell = 750, Limit = 50, Taked = 0 },
            { Name = '⭐ Ticket Diamant', Item = 'ticket_diamant', Price = 1000, Sell = 1500, Limit = 50, Taked = 0 },
        },

        CharNotif = "CHAR_STRAWBERRY2",
        lang = {
            title_f6 = "LTD Sud",
            title_sendBilling = 'Banque Regionale ~g~ltd Sud',
            sub_sendBilling = 'Facture envoyée : ',

            notif_title = 'LTD Sud 🏪',
            notif_recruit = 'Le LTD Sud recrute ! 🏪\n\n🙋‍♂️ Rendez-vous dans notre magasin pour plus d\'informations.',
            notif_close =
            'Le LTD Sud est actuellement ~r~fermé ~s~. ❌\n\n🙋‍♂️ Nos vendeurs seront de retour dans quelques instants ',
            notif_open = 'Le LTD Sud est actuellement ~g~ouvert ~s~. ✅\n\n🙋‍♂️ Nos vendeurs nous attendent !',
        },

        Positions = {
            Stock = {
                vector3(2747.998535, 3472.999512, 55.673161)
            },
            Historique = {
                vector3(30.771528, -1340.169800, 29.497025)
            },
        }
    },
    ["ltdnord"] = {
        BlipLTD = true,      -- Affichage du blip (true = oui, false = non)

        BlipLTDId = 52,      -- Id du blip voir: https://wiki.gtanet.work/index.php?title=Blips
        BlipLTDTaille = 0.7, -- Taille du blip
        BlipLTDCouleur = 7,  -- Couleur du blip voir: https://wiki.gtanet.work/index.php?title=Blips
        BlipLTDRange = true, -- Garder le blip sur la map (true = désactiver, false = activé)
        BlipLTDName = "LTD Nord",

        MarkerType = 1,                                               -- Pour voir les différents type de marker: https://docs.fivem.net/docs/game-references/markers/
        MarkerSizeLargeur = 0.9,                                      -- Largeur du marker
        MarkerSizeEpaisseur = 0.9,                                    -- Épaisseur du marker
        MarkerSizeHauteur = 0.9,                                      -- Hauteur du marker
        MarkerDistance = 7.0,                                         -- Distane de visibiliter du marker (1.0 = 1 mètre)
        MarkerColorR = 149,                                           -- Voir pour les couleurs RGB: https://www.google.com/search?q=html+color+picker&rlz=1C1GCEA_enFR965FR965&oq=html+color+&aqs=chrome.2.69i59j0i131i433i512j0i512l5j69i60.3367j0j7&sourceid=chrome&ie=UTF-8
        MarkerColorG = 12,                                            -- Voir pour les couleurs RGB: https://www.google.com/search?q=html+color+picker&rlz=1C1GCEA_enFR965FR965&oq=html+color+&aqs=chrome.2.69i59j0i131i433i512j0i512l5j69i60.3367j0j7&sourceid=chrome&ie=UTF-8
        MarkerColorB = 205,                                           -- Voir pour les couleurs RGB: https://www.google.com/search?q=html+color+picker&rlz=1C1GCEA_enFR965FR965&oq=html+color+&aqs=chrome.2.69i59j0i131i433i512j0i512l5j69i60.3367j0j7&sourceid=chrome&ie=UTF-8
        MarkerOpacite = 180,                                          -- Opacité du marker (min: 0, max: 255)
        MarkerSaute = false,                                          -- Si le marker saute (true = oui, false = non)
        MarkerTourne = false,                                         -- Si le marker tourne (true = oui, false = non)

        Text = "Appuyer sur ~p~[E] ~s~pour accèder au ~p~stock ~s~!", -- Text écris lors de l'approche du blip voir: https://discord.gg/dkHFBkBBPZ Channel couleur pour changer la couleur du texte
        TextCoffre = "Appuyer sur ~p~[E] ~s~pour accèder au ~p~coffre ~s~!",
        TextBoss = "Appuyer sur ~p~[E] ~s~pour accèder au action ~p~patron ~s~!",

        StockItem = {
            { Name = '⭐ Cola', Item = 'Cola', Price = 10, Sell = 50, Limit = 100, Taked = 0 },
            { Name = '⭐ Cigarette', Item = 'cigarette', Price = 10, Sell = 50, Limit = 100, Taked = 0 },
            { Name = '⭐ Kit de Réparation', Item = 'kit_meca', Price = 300, Sell = 600, Limit = 200, Taked = 0 },
            { Name = '⭐ Skateboard', Item = 'skateboard', Price = 1000, Sell = 2000, Limit = 100, Taked = 0 },
            { Name = '⭐ BMX', Item = 'bmx', Price = 1000, Sell = 2000, Limit = 50, Taked = 0 },
            { Name = '⭐ Détécteur de Métaux', Item = 'ddm', Price = 100, Sell = 400, Limit = 50, Taked = 0 },
            { Name = '⭐ Canne à Pêche', Item = 'fishingrod', Price = 50, Sell = 200, Limit = 50, Taked = 0 },
            { Name = '⭐ Appat', Item = 'fishbait', Price = 40, Sell = 70, Limit = 400, Taked = 0 },
            { Name = '⭐ Radio', Item = 'radio', Price = 100, Limit = 400, Taked = 0 },
            { Name = '⭐ Téléphone', Item = 'phone', Price = 400, Sell = 600, Limit = 100, Taked = 0 },
            { Name = '⭐ Tablette', Item = 'tablette', Price = 600, Sell = 900, Limit = 100, Taked = 0 },
            { Name = '⭐ Jumelles', Item = 'binoculars', Price = 100, Sell = 300, Limit = 100, Taked = 0 },
            { Name = '⭐ Bloc-Notes', Item = 'notepad', Price = 100, Sell = 200, Limit = 100, Taked = 0 },
            { Name = '⭐ Assiette de Salade Cesar', Item = 'devkit_caesarsalad', Price = 50, Sell = 250, Limit = 50, Taked = 0 },
            { Name = '⭐ Assiette de Cobb Salade', Item = 'devkit_cobbsalad', Price = 50, Sell = 250, Limit = 50, Taked = 0 },
            { Name = '⭐ Spray', Item = 'spray', Price = 500, Sell = 800, Limit = 20, Taked = 0 },
            { Name = '⭐ Nettoyant de Spray', Item = 'spray_remover', Price = 350, Sell = 500, Limit = 100, Taked = 0 },
            { Name = '⭐ Mortier 16 Coup', Item = 'fireworks_box_normal', Price = 1500, Sell = 2500, Limit = 100, Taked = 0 },
            { Name = '⭐ Fusée', Item = 'fireworks_rocket', Price = 100, Sell = 200, Limit = 100, Taked = 0 },
            { Name = '⭐ Puissant Pétard', Item = 'fireworks_pyro_mega', Price = 200, Sell = 500, Limit = 100, Taked = 0 },
            { Name = '⭐ Pyro Mitraillette Long', Item = 'fireworks_pyro_ruglong', Price = 150, Sell = 300, Limit = 100, Taked = 0 },
            { Name = '⭐ Fumigène Rose', Item = 'fireworks_pyro_flare1', Price = 250, Sell = 500, Limit = 100, Taked = 0 },
            { Name = '⭐ Fumigène Rouge', Item = 'fireworks_pyro_flare2', Price = 250, Sell = 500, Limit = 100, Taked = 0 },
            { Name = '⭐ Fumigène Bleu', Item = 'fireworks_pyro_flare3', Price = 250, Sell = 500, Limit = 100, Taked = 0 },

            { Name = '⭐ Ticket Bronze', Item = 'ticket_bronze', Price = 100, Sell = 150, Limit = 50, Taked = 0 },
            { Name = '⭐ Ticket Argent', Item = 'ticket_argent', Price = 200, Sell = 350, Limit = 50, Taked = 0 },
            { Name = '⭐ Ticket Or', Item = 'ticket_or', Price = 500, Sell = 750, Limit = 50, Taked = 0 },
            { Name = '⭐ Ticket Diamant', Item = 'ticket_diamant', Price = 1000, Sell = 1500, Limit = 50, Taked = 0 },
        },

        CharNotif = "CHAR_STRAWBERRY2",
        lang = {
            title_f6 = "LTD Nord",
            title_sendBilling = 'Banque Regionale ~g~ltd Nord',
            sub_sendBilling = 'Facture envoyée : ',

            notif_title = 'LTD Nord 🏪',
            notif_recruit = 'Le LTD Nord recrute ! 🏪\n\n🙋‍♂️ Rendez-vous dans notre magasin pour plus d\'informations.',
            notif_close =
            'Le LTD Nord est actuellement ~r~fermé ~s~. ❌\n\n🙋‍♂️ Nos vendeurs seront de retour dans quelques instants ',
            notif_open = 'Le LTD Nord est actuellement ~g~ouvert ~s~. ✅\n\n🙋‍♂️ Nos vendeurs nous attendent !',
        },

        Positions = {
            Stock = {
                vector3(2747.998535, 3472.999512, 55.673161)
            },
            Historique = {
                vector3(112.727791, 6632.483398, 31.997187)
            },
        }
    }
}
