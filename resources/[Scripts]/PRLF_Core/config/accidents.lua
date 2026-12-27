-- =====================================================================
--  PRLF_Core : accidents de la route (module « accidents »)
--  3 niveaux (léger / moyen / lourd)
--  + compteur par véhicule : au 3e accident, les pneus éclatent et le moteur fume.
-- =====================================================================
ConfigAccidents = {}

-- ---------------------------------------------------------------------
--  Détection d'un accident (vérifiée toutes les 200 ms, conducteur uniquement)
-- ---------------------------------------------------------------------
ConfigAccidents.Detection = {
    MinSpeedDrop = 10.0,   -- perte de vitesse minimale en 200 ms, en m/s (10 m/s = 36 km/h)
    MinDamage    = 10.0,   -- dégâts minimum (carrosserie + moteur) pendant le choc
    Cooldown     = 8,      -- secondes entre deux accidents détectés
}

-- Portières : elles ne s'ouvrent qu'à partir de ce numéro d'accident (2 = jamais au 1er)
ConfigAccidents.DoorsFromAccident = 2

-- Flou / filtre d'écran pendant un accident (false = aucun)
ConfigAccidents.ScreenBlur = false

-- Secousses de caméra pendant un accident (false = aucune, même si un niveau en demande)
ConfigAccidents.CameraShake = false

-- Classes de véhicules ignorées (13 vélos, 14 bateaux, 15 hélicos, 16 avions, 21 trains)
-- https://docs.fivem.net/natives/?_0x29439776AAA00A62
ConfigAccidents.IgnoredClasses = { 13, 14, 15, 16, 21 }

-- ---------------------------------------------------------------------
--  Niveaux d'accident
--  points = perte de vitesse (m/s) + dégâts : le niveau dépend de la violence du choc
--  duration      : durée des effets (ms)
--  shakes        : nombre de secousses de caméra (0 = aucune, désactivé chez Parislife)
--  shakeIntensity: force des secousses
--  screenEffect  : filtre d'écran pendant l'accident (nil = aucun, désactivé chez Parislife)
--  blockControls : volant / accélérateur bloqués pendant l'accident (false = on peut conduire tout de suite)
--  engineDamage  : dégâts moteur ajoutés (0 = aucun)
--  deathChance   : % de chance de tomber dans le coma (conducteur et passagers, chacun son tirage)
--  airbag        : les airbags se déclenchent (poudre blanche + son)
--  windows       : vitres qui éclatent : nil = aucune, "front" = pare-brise, "all" = toutes
--  doorsOpen     : % de chance que chaque portière s'ouvre sous le choc
--  doorsBreak    : % de chance qu'une portière ouverte soit arrachée
-- ---------------------------------------------------------------------
ConfigAccidents.Levels = {
    [1] = {
        label = "léger", maxPoints = 75,
        duration = 2500, shakes = 0, shakeIntensity = 0.0, screenEffect = nil,
        blockControls = false, engineDamage = 0, deathChance = 0,
        airbag = false, windows = nil, doorsOpen = 0, doorsBreak = 0,
    },
    [2] = {
        label = "moyen", maxPoints = 140,
        duration = 7500, shakes = 0, shakeIntensity = 0.0, screenEffect = nil,
        blockControls = false, engineDamage = 150, deathChance = 0,
        airbag = true, windows = "front", doorsOpen = 25, doorsBreak = 0,
    },
    [3] = {
        label = "lourd", maxPoints = math.huge,
        duration = 15000, shakes = 0, shakeIntensity = 0.0, screenEffect = nil,
        blockControls = false, engineDamage = 300, deathChance = 10,
        airbag = true, windows = "all", doorsOpen = 70, doorsBreak = 35,
    },
}

-- ---------------------------------------------------------------------
--  Airbag et sons
-- ---------------------------------------------------------------------
ConfigAccidents.Airbag = {
    -- true : les airbags ne se déclenchent qu'au 3e accident (quand tout lâche)
    -- false : ils se déclenchent selon le niveau (airbag = true dans Levels)
    OnlyOnStrike = true,
    -- classes sans airbag : 8 motos, 13 vélos
    NoAirbagClasses = { 8, 13 },
    -- Modèle 3D d'airbag (facultatif) : GTA n'en a pas de base.
    -- Si tu streames un prop d'airbag, mets son nom ici (ex : "prop_airbag").
    -- nil = l'airbag est représenté par la poudre blanche + le son.
    Model = nil,
    ModelDuration = 20, -- secondes avant que le prop disparaisse
    Powder = true,        -- poudre blanche qui sort des airbags
    PowderInside = true,  -- les occupants la voient aussi (false = seulement les joueurs autour)
}

-- Fumée du véhicule après le 3e accident : vue par tous les joueurs à moins de Distance mètres
-- (deux effets superposés pour une fumée bien épaisse ; scale = taille)
ConfigAccidents.Smoke = {
    Enabled  = true,
    Distance = 150.0,
    LightFrom = 2, -- un peu de fumée à partir du 2e accident
    Light = {
        { asset = "core", name = "exp_grd_bzgas_smoke",   scale = 0.24, offset = vector3(0.0, 0.0, 0.1) }, -- fumée blanche
        { asset = "core", name = "ent_amb_smoke_foundry", scale = 0.22, offset = vector3(0.0, 0.0, 0.2) }, -- panache gris
    },
    -- grosse fumée au 3e accident :
    Particles = {
        { asset = "core", name = "ent_amb_smoke_foundry", scale = 0.35, offset = vector3(0.0, 0.0, 0.2) }, -- panache sombre
        { asset = "core", name = "exp_grd_bzgas_smoke",   scale = 0.25, offset = vector3(0.0, 0.0, 0.1) }, -- nuage blanc autour
    },
}

ConfigAccidents.Sounds = {
    Enabled  = true,
    Distance = 30.0,   -- les joueurs à moins de 30 m entendent l'accident
    Airbag   = { file = "accidents/airbag.ogg", volume = 0.3 },
    Glass    = { file = "accidents/glass.ogg",  volume = 0.15 },
}

-- ---------------------------------------------------------------------
--  Compteur d'accidents par véhicule
-- ---------------------------------------------------------------------
ConfigAccidents.Strikes = {
    Enabled       = true,
    Limit         = 3,        -- au 3e accident...
    BurstTyres    = true,     -- ...les roues sautent d'un coup
    -- "roues" : les roues quittent la voiture (ni pneu ni jante dessus), la voiture tombe sur le châssis
    -- "jante" : seul le caoutchouc disparaît, la voiture roule sur les jantes
    TyreMode      = "roues",
    OpenHood      = true,     -- le capot s'ouvre au 3e accident
    WheelsFlyOff  = true,     -- true : les roues se détachent et roulent au sol / false : elles disparaissent
    -- sans roues, le véhicule est posé « ventre au sol » et figé (sinon il passe à travers le sol)
    -- SinkFactor : de combien il descend, en fraction du rayon de roue (0.4 = 40 %). Ajuste si besoin :
    -- plus petit = il flotte un peu, plus grand = il s'enfonce un peu.
    SinkFactor    = 0.4,
    EngineHealth  = 250.0,    -- ...et le moteur passe à 250 / 1000 : il fume (sous 0 il prendrait feu)

    -- 3e accident EN ROULANT : les pneus pètent, la voiture glisse sur ses jantes, puis tout lâche
    Slide = {
        Enabled    = true,
        minSpeed   = 4.0,   -- vitesse mini pour glisser, en m/s (4 m/s ≈ 15 km/h) ; en dessous : tout casse d'un coup
        tyreDelay  = 120,   -- ms entre deux pneus qui pètent
        kick       = 1.0,   -- force qui fait partir la voiture de travers (0 = glisse tout droit)
        stopSpeed  = 1.5,   -- les roues sautent quand la voiture est presque arrêtée (m/s)...
        maxTime    = 4000,  -- ...ou au bout de 4 s maximum
        wheelDelay = 120,   -- ms entre deux roues qui sautent
    },

    -- Le véhicule lâche PETIT À PETIT après le 3e accident (false = tout casse d'un coup)
    Progressive   = false,
    -- Déroulé (at = secondes après l'accident). Actions :
    --   smoke   : le moteur se met à fumer        tyre    : un pneu éclate (ordre au hasard)
    --   sputter : le moteur tousse et cale         engine  : le moteur lâche, plus moyen d'avancer
    --   wheels  : les roues se détachent une par une (delay = ms entre deux roues), puis le véhicule se pose au sol
    Sequence = {
        { at = 0.0,  action = "smoke", engine = 390.0, message = "Ton moteur fume… ton véhicule est en train de lâcher !" },
        { at = 2.0,  action = "tyre" },
        { at = 4.5,  action = "tyre" },
        { at = 6.0,  action = "sputter" },
        { at = 7.0,  action = "tyre" },
        { at = 9.5,  action = "tyre" },
        { at = 12.0, action = "engine", message = "Le moteur a lâché." },
        { at = 14.0, action = "wheels", delay = 450 },
    },
    CountLevels   = { [1] = true, [2] = true, [3] = true }, -- niveaux qui comptent (tous par défaut)
    ResetOnRepair = true,     -- compteur remis à zéro quand le véhicule est réparé (moteur + carrosserie à 100 %)
    WarnBeforeLimit = true,   -- prévient le conducteur à l'avant-dernier accident
}

-- ---------------------------------------------------------------------
--  Messages (dNotif « Parislife RP » si lancé, sinon notif GTA)
-- ---------------------------------------------------------------------
-- Staff qui peut utiliser « Casser le véhicule » (menu contextuel > Staff de wolf-admin)
-- Grades wolf-admin (mêmes que ceux qui voient le sous-menu Staff). La permission ACE
-- « prlf.accidents.admin » marche aussi.
ConfigAccidents.AdminGroups = { m = true, gm = true, gs = true, cm = true, mtnoir = true, f = true }

-- Notifications pendant les accidents (false = aucune notif)
ConfigAccidents.Notifications = false
ConfigAccidents.NotifSubtitle = "Accident"
ConfigAccidents.Messages = {
    accident = "Accident %s ! Ton véhicule a subi %d accident(s).",
    warning  = "Attention : au prochain accident, ton véhicule risque de lâcher.",
    broken   = "Ton véhicule est à bout : les roues ont lâché et le moteur fume. Appelle un mécano !",
    coma     = "Le choc était trop violent…",
}
