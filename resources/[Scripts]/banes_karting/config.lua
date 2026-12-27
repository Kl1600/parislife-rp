Karting = {}

Karting.Essence = nil                                                                                             -- LegacyFuel ou np-fuel par exemple, nil si pas d'essence

Karting.LocationTime = {                                                                                          -- Les temps de location (max 6)
    10, 20, 30,
}

Karting.Position = {
    {hash = -994634286, x = -1751.67, y = 227.20, z = 64.47, a = 220.0},                                          -- Position du ped et ouvrir menu
}

Karting.PositionStop = {
    {x = -1753.05, y = 213.45, z = 64.47},                                                                        -- Position pour arreter de faire du karting
}

Karting.RetpPlayer = {
    {x = -1750.89, y = 226.13, z = 64.0},                                                                         -- Position de retour du joueur
}

Karting.PositionZone = {
    x = -1748.23, y = 165.48, z = 64.0,                                                                           -- Position du milieu de la zone, si en dehors la location s'arrete
    rayon = 62,                                                                                                   -- Rayon de la zone (taille de zone)
}

Karting.Spawn = {                                                                                                 -- Position spawn véhicule
    positionprev = vector3(727.57592773438,-2997.3076171875,-40.0),
    headingprev = 360.0,
    position = vector3(-1753.22,213.24,63.68),
    heading = 300.0
}

Karting.Liste = {
	{name = "Karting n°3", descri = "~c~Couleur du karting : ~b~Bleu", model = "kart3"},                          -- Liste des karting dans le menu
    {name = "Karting n°20", descri = "~c~Couleur du karting : ~y~Jaune", model = "kart20"},
    {name = "Karting n°26", descri = "~c~Couleur du karting : ~w~Blanc~c~ et ~o~Orange", model = "kart26"},
    {name = "Karting n°65", descri = "~c~Couleur du karting : ~r~Rouge", model = "kart65"},
    {name = "Karting n°73", descri = "~c~Couleur du karting : ~b~Bleu ~o~orangé", model = "kart73"},
}

Karting.Menu = {                                                                                                  -- Modification du menu en lui meme
    notif = "~c~Appuyez sur ~INPUT_CONTEXT~ pour ~r~demander~c~ un ~r~karting~c~.",
    notif2 = "~c~Appuyez sur ~INPUT_CONTEXT~ pour ~r~arreter~c~ la ~r~location~c~.",
    titre = "Quel karting voulez vous louez ?",
    titre2 = "Modifiez vos préférences",
    checkbox = "📝 Regarder la liste des karting",
    separator = "⬇️ ~b~Liste des karting ⬇️",
    list = "🕐 Temps de location en minute : ",
    button = "🏁 ~m~Prendre une location de ~r~",
    separator2 = "⬇️ ~b~Customisation ⬇️",
    button2 = "🔧 ~c~Demarrer le moteur",
    list2 = "🥼 Tenue de course : ",
    list3 = "💠 ~b~Couleur de la tenue : ",
    list4 = "⛑️ ~r~Couleur du casque : ",
    RightLabel = "➡️",
}

Karting.menuCreate = {                                                                                            -- information du menu
    x = 20,
    y = 20,
    dict = "Stream_Karting",
    file = "karting_ban",
}

Karting.Notif = {                                                                                                  -- Modification des notif
    ServerName = "Parislife RP",
    Categorie = "~g~Karting",
    Message = "~c~Vous avez arretez la ~r~location~c~ de ~r~Karting~c~.",
    Message2 = "~c~Vous n'avez pas assez ~r~d'argent~c~.",
    Char = "CHAR_PARISLIFE",
}

Karting.Blips = {
    name = "Karting",                                                                                             -- Nom du blips
    sprite = 531,                                                                                                 -- Sprite du blips
    color = 1,                                                                                                    -- Couleur du blips
    scale = 0.8,                                                                                                  -- Taille du blips
}

Karting.MarkerStop = {
    type = 20,                                                                                                    -- Motif du marker
    r = 255,                                                                                                      -- couleur (rouge) du marker
    g = 0,                                                                                                        -- couleur (vert) du marker
    b = 0,                                                                                                        -- couleur (bleu) du marker
    a = 255,                                                                                                      -- opacité (transparence) du marker
    scale = 0.8,                                                                                                  -- taille du marker
}




Karting.nbTenue = { -- ne pas toucher (sauf si connaitre)
    1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12, 13, 14,
}

--tenue : 
-- Tee shirt 1 = 15
-- Torse 1 = 227 (full couleur) 254 (full couleur) 270
-- Jambes 1 = 91 (full couleur) 99 (full couleur)  101
-- Chaussure 1 =  64 (full couleur) 74
-- Casque 1 = 50 (noir) 62 (full couleur) 82 (full couleur)

-- tenue 1 : vert
Karting.Tenue1 = {                                                                                         -- Tenue a custom   
    {bags_1 = 0, bags_2 = 0,
    tshirt_1 = 15, tshirt_2 = 2,
    torso_1 = 227, torso_2 = 0,
    arms = 16,
    pants_1 = 91, pants_2 = 0,
    shoes_1 = 64, shoes_2 = 0,
    mask_1 = 0, mask_2 = 0,
    bproof_1 = 0,
    chain_1 = 0,
    helmet_1 = 82, helmet_2 = 14},
}

-- tenue 2 : bleu clair (flow air)
Karting.Tenue2 = {  
    {bags_1 = 0, bags_2 = 0,
    tshirt_1 = 15, tshirt_2 = 2,
    torso_1 = 227, torso_2 = 1,
    arms = 16,
    pants_1 = 91, pants_2 = 1,
    shoes_1 = 64, shoes_2 = 1,
    mask_1 = 0, mask_2 = 0,
    bproof_1 = 0,
    chain_1 = 0,
    helmet_1 = 128, helmet_2 = 0},
}

-- tenue 3 : bleuc blanc rouge (go postal)
Karting.Tenue3 = {  
    {bags_1 = 0, bags_2 = 0,
    tshirt_1 = 15, tshirt_2 = 2,
    torso_1 = 227, torso_2 = 2,
    arms = 16,
    pants_1 = 91, pants_2 = 2,
    shoes_1 = 64, shoes_2 = 2,
    mask_1 = 0, mask_2 = 0,
    bproof_1 = 0,
    chain_1 = 0,
    helmet_1 = 82, helmet_2 = 13},
}

-- tenue 4 : noir rouge orange (junk energy drink)
Karting.Tenue4 = {  
    {bags_1 = 0, bags_2 = 0,
    tshirt_1 = 15, tshirt_2 = 2,
    torso_1 = 227, torso_2 = 3,
    arms = 16,
    pants_1 = 91, pants_2 = 3,
    shoes_1 = 64, shoes_2 = 3,
    mask_1 = 0, mask_2 = 0,
    bproof_1 = 0,
    chain_1 = 0,
    helmet_1 = 82, helmet_2 = 12},
}

-- tenue 5 : noir or (kronos)
Karting.Tenue5 = {  
    {bags_1 = 0, bags_2 = 0,
    tshirt_1 = 15, tshirt_2 = 2,
    torso_1 = 227, torso_2 = 4,
    arms = 16,
    pants_1 = 91, pants_2 = 4,
    shoes_1 = 64, shoes_2 = 4,
    mask_1 = 0, mask_2 = 0,
    bproof_1 = 0,
    chain_1 = 0,
    helmet_1 = 82, helmet_2 = 18},
}

-- tenue 6 : noir rose (me TV)
Karting.Tenue6 = {  
    {bags_1 = 0, bags_2 = 0,
    tshirt_1 = 15, tshirt_2 = 2,
    torso_1 = 227, torso_2 = 5,
    arms = 16,
    pants_1 = 91, pants_2 = 5,
    shoes_1 = 64, shoes_2 = 5,
    mask_1 = 0, mask_2 = 0,
    bproof_1 = 0,
    chain_1 = 0,
    helmet_1 = 82, helmet_2 = 9},
}

-- tenue 7 : gris blanc rouge (pendulus)
Karting.Tenue7 = {  
    {bags_1 = 0, bags_2 = 0,
    tshirt_1 = 15, tshirt_2 = 2,
    torso_1 = 227, torso_2 = 6,
    arms = 16,
    pants_1 = 91, pants_2 = 6,
    shoes_1 = 64, shoes_2 = 6,
    mask_1 = 0, mask_2 = 0,
    bproof_1 = 0,
    chain_1 = 0,
    helmet_1 = 82, helmet_2 = 7},
}

-- tenue 8 : blanc rouge bleu (redwood)
Karting.Tenue8 = {  
    {bags_1 = 0, bags_2 = 0,
    tshirt_1 = 15, tshirt_2 = 2,
    torso_1 = 227, torso_2 = 7,
    arms = 16,
    pants_1 = 91, pants_2 = 7,
    shoes_1 = 64, shoes_2 = 11,
    mask_1 = 0, mask_2 = 0,
    bproof_1 = 0,
    chain_1 = 0,
    helmet_1 = 82, helmet_2 = 13},
}

-- tenue 9 : rouge (jackal racing)
Karting.Tenue9 = {  
    {bags_1 = 0, bags_2 = 0,
    tshirt_1 = 15, tshirt_2 = 2,
    torso_1 = 227, torso_2 = 8,
    arms = 16,
    pants_1 = 91, pants_2 = 8,
    shoes_1 = 64, shoes_2 = 8,
    mask_1 = 0, mask_2 = 0,
    bproof_1 = 0,
    chain_1 = 0,
    helmet_1 = 82, helmet_2 = 3},
}

-- tenue 10 : bleu (bank of liberty)
Karting.Tenue10 = {  
    {bags_1 = 0, bags_2 = 0,
    tshirt_1 = 15, tshirt_2 = 2,
    torso_1 = 227, torso_2 = 9,
    arms = 16,
    pants_1 = 91, pants_2 = 9,
    shoes_1 = 64, shoes_2 = 9,
    mask_1 = 0, mask_2 = 0,
    bproof_1 = 0,
    chain_1 = 0,
    helmet_1 = 82, helmet_2 = 5},
}

-- tenue 11 : bleu rouge (jackal racing)
Karting.Tenue11 = {  
    {bags_1 = 0, bags_2 = 0,
    tshirt_1 = 15, tshirt_2 = 2,
    torso_1 = 227, torso_2 = 10,
    arms = 16,
    pants_1 = 91, pants_2 = 10,
    shoes_1 = 64, shoes_2 = 10,
    mask_1 = 0, mask_2 = 0,
    bproof_1 = 0,
    chain_1 = 0,
    helmet_1 = 82, helmet_2 = 1},
}

-- tenue 12 : bleu clair (shark benefactor)
Karting.Tenue12 = {  
    {bags_1 = 0, bags_2 = 0,
    tshirt_1 = 15, tshirt_2 = 2,
    torso_1 = 227, torso_2 = 11,
    arms = 16,
    pants_1 = 91, pants_2 = 11,
    shoes_1 = 74, shoes_2 = 0,
    mask_1 = 0, mask_2 = 0,
    bproof_1 = 0,
    chain_1 = 0,
    helmet_1 = 82, helmet_2 = 11},
}

-- tenue 13 : vert (sprunk)
Karting.Tenue13 = {  
    {bags_1 = 0, bags_2 = 0,
    tshirt_1 = 15, tshirt_2 = 2,
    torso_1 = 227, torso_2 = 12,
    arms = 16,
    pants_1 = 91, pants_2 = 12,
    shoes_1 = 64, shoes_2 = 12,
    mask_1 = 0, mask_2 = 0,
    bproof_1 = 0,
    chain_1 = 0,
    helmet_1 = 82, helmet_2 = 23},
}

-- tenue 14 : rouge (tinkle)
Karting.Tenue14 = {  
    {bags_1 = 0, bags_2 = 0,
    tshirt_1 = 15, tshirt_2 = 2,
    torso_1 = 227, torso_2 = 13,
    arms = 16,
    pants_1 = 91, pants_2 = 13,
    shoes_1 = 64, shoes_2 = 7,
    mask_1 = 0, mask_2 = 0,
    bproof_1 = 0,
    chain_1 = 0,
    helmet_1 = 82, helmet_2 = 12},
}