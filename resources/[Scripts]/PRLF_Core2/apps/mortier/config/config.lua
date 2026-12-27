local _ENV = PRLF2_Env('mortier') -- PRLF_Core2 : environnement isolé (mortier)
-- ═══════════════════ By Sscript ═══════════════════
-- CONFIG DU MORTIER — regle tout ici. Le reste du code n'a pas besoin d'etre touche.
-- Apres CHAQUE changement dans ce fichier : restart Sscript-mortier

Config = {}

-- ═══════════ GENERAL ═══════════

-- true  = l'arme reelle est invisible, on ne voit que le prop du mortier dans la main (RP)
-- false = l'arme GTA reste visible
Config.HideWeapon = true

-- Mode reglage du prop : affiche a l'ecran la position/rotation en direct + active /mpos /mrot
-- Laisse false en jeu normal.
Config.PropDebug = false

-- Delai entre 2 tirs du mortier 8 coups (en millisecondes). 4000 = 4 secondes.
-- (ne concerne PAS le barrage 300)
Config.Cooldown = 4000

-- Portee sonore (metres) : distance a laquelle le son d'un tir des AUTRES joueurs
-- devient inaudible. Plus pres = plus fort, au dela = silence.
-- Toi, le tireur, tu entends toujours a fond.
Config.SoundRange = 180.0

-- Affiche le HUD (obus restants + Pret/Pas pret) : true = oui
Config.ShowHUD = true

-- Affiche les notifications ESX (mortier pret, vide, etc.) : true = oui
Config.UseNotifications = true


-- ═══════════ LES 2 MORTIERS ═══════════
-- Chaque bloc = une arme = un mortier. Duplique un bloc pour en creer un 3e.
Config.Weapons = {
    {
        name     = 'WEAPON_MORTIER8',    -- arme addon du mortier 8 coups (data/weapons_mortier.meta)
        maxShots = 8,                   -- nombre d'obus avant que l'arme se retire
        onEmpty  = 'remove',            -- 'remove' = retiree de l'inventaire une fois vide
        prop     = 'mortier',           -- nom du prop affiche dans la main
        propPos  = vector3(0.35, 0.0, 0.0),   -- position du prop dans la main (regle avec /mpos)
        propRot  = vector3(0.0, 0.0, 0.0),    -- rotation du prop (regle avec /mrot)
        auto     = false,               -- false = 1 obus par clic (tir normal)
    },
    {
        name     = 'WEAPON_MORTIER300X', -- arme addon du mortier 300 coups
        maxShots = 300,                 -- 300 obus, le HUD decompte de 300
        onEmpty  = 'remove',
        prop     = 'mortier300',
        propPos  = vector3(0.40, 0.0, 0.02),
        propRot  = vector3(0.0, 35.0, 0.0),
        auto     = true,                -- true = 1 seul clic lance toute la rafale (barrage)
    },
}


-- ═══════════ TRAJECTOIRE DE L'OBUS (mortier 8 coups) ═══════════
-- Le prop qui represente l'obus en vol
Config.ShellProp = 'ind_prop_firework_03'

Config.Ballistics = {
    launchSpeed   = 150.0,   -- vitesse de depart de l'obus (m/s)
    gravity       = 12.0,    -- gravite : plus haut = l'obus retombe plus vite (courbe plus cassee)
    maxFlightTime = 1000,    -- si l'obus ne touche rien, il explose apres ce temps (ms). 1000 = 1s
    upBoost       = 0.0,     -- pousse l'obus vers le haut au depart (0 = tir droit dans l'axe de visee)
}


-- ═══════════ VISEE ═══════════
-- Marqueur au sol a l'endroit vise (cercle). true = affiche
Config.AimMarker = false
Config.AimMarkerColor = { r = 255, g = 180, b = 30 }   -- couleur du marqueur (rouge, vert, bleu)


-- ═══════════ DEGATS SUR LES JOUEURS / PNJ ═══════════
-- Les degats baissent avec la distance a l'explosion :
--   <= fullRadius        -> degats MAX
--   entre les deux       -> baisse progressivement
--   au bord (radius)     -> minDamage
Config.HitPed = {
    enable      = true,     -- false = aucun degat ni chute sur les gens
    radius      = 8.0,      -- rayon total de l'effet (metres). Au dela : rien
    fullRadius  = 2.0,      -- a cette distance ou moins : degats maximum
    ragdollTime = 3000,     -- temps ou la personne reste au sol (ms). 3000 = 3s
    damage      = 0,        -- ParislifeRP : 0 = aucun degat, le mortier fait seulement tomber
    minDamage   = 0,        -- degats au bord du rayon (0 = aucun)
    canKill     = false,    -- false = ne descend jamais sous 1 PV (ne tue pas) ; true = peut tuer
    affectSelf  = true,     -- true = toi aussi tu prends les degats/chute si tu tires trop pres
}


-- ═══════════ DEGATS SUR LES VEHICULES ═══════════
Config.HitVehicle = {
    enable = true,     -- false = les vehicules ne reagissent pas
    radius = 5.0,      -- rayon d'effet (metres)
    force  = 10.0,     -- force qui secoue le vehicule
    alarm  = true,     -- true = declenche l'alarme du vehicule
    damage = 200,      -- degats moteur/carrosserie/reservoir
    dent   = true,     -- true = enfonce la tole (bosses visibles)
}


-- ═══════════ FEU AU SOL APRES L'EXPLOSION ═══════════
Config.ImpactFire = {
    enable   = false,     -- ParislifeRP : pas de feu au sol
    duration = 150000,    -- duree du feu (ms). 150000 = 2min30
    size     = 25,        -- taille/propagation du foyer (25 = maximum accepte par GTA)
    reignite = 12000,     -- relance le foyer toutes les X ms pour qu'il ne s'eteigne pas
    onPeds   = false,     -- true = pose aussi du feu quand l'obus touche une personne
    count    = 6,         -- nombre de foyers allumes par explosion
    spread   = 3.5,       -- rayon d'eparpillement des foyers autour de l'impact (metres)
    max      = 60,        -- limite globale de foyers (GTA refuse au dela d'environ 70)
    safeRadius = 5.0,     -- aucun foyer a moins de X metres d'un joueur (evite de bruler quelqu'un au sol)
}


-- ═══════════ FEU D'ARTIFICE (l'explosion) ═══════════
Config.FireworkAsset = 'scr_indep_fireworks'   -- pack d'effets GTA (ne pas changer sauf si tu sais)

-- false = toujours le meme effet (le 1er de la liste) ; true = effet au hasard a chaque explosion
Config.RandomFirework = false

-- Liste des effets possibles. Le 1er est celui utilise si RandomFirework = false.
Config.FireworkEffects = {
    'scr_indep_firework_trailburst_spawn',
    'scr_indep_firework_burst_spawn',
    'scr_indep_firework_starburst',
    'scr_indep_firework_fountain',
}

-- Taille de l'explosion. Plus grand = plus gros feu d'artifice.
Config.FireworkScale = 2.5

Config.Explosion = {
    camShake       = true,   -- true = fait trembler la camera a l'explosion
    camShakeAmp    = 0.6,    -- intensite du tremblement
    camShakeRange  = 60.0,   -- distance (m) au dela de laquelle on ne sent plus le tremblement
    light          = true,   -- true = flash de lumiere a l'explosion
    lightRange     = 35.0,   -- portee de la lumiere (metres)
    lightIntensity = 12.0,   -- intensite de la lumiere
    lightDuration  = 700,    -- duree du flash (ms)
    lightColor     = { r = 255, g = 210, b = 150 },   -- couleur de la lumiere (rouge, vert, bleu)
}


-- ═══════════ BARRAGE (mortier 300 coups) ═══════════
Config.Barrage = {
    -- true  = la cadence des 300 obus se cale sur la duree du son (barrage.mp4),
    --         les obus sont repartis sur toute la piste qui joue en continu.
    -- false = cadence fixe reglee par 'interval' ci-dessous.
    syncToSound = true,

    interval    = 500,     -- delai entre 2 obus (ms) — utilise SEULEMENT si syncToSound = false
    maxFlight   = 200,     -- si l'obus ne touche rien, explose apres ce temps (ms). 200 = 0.2s
    speed       = 400.0,   -- vitesse des obus du barrage. distance d'explosion = speed x (maxFlight/1000)
                           -- ex : 400 x 0.2s = 80 m

    soundEvery  = 2,       -- (mode NON-sync) un boum tous les X obus
    damageEvery = 10,      -- effet de zone (degats/chute) tous les X obus (0 = jamais)
    fireEvery   = 2,       -- feu au sol tous les X obus (0 = jamais). Independant des degats.
}
-- ═══════════════════ By Sscript ═══════════════════

PRLF2_Done('mortier') -- PRLF_Core2 : fichier chargé jusqu'au bout
