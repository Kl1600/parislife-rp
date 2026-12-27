RyzeConfigGF = {}

RyzeConfigGF.key = 'H'                                  -- Key for open ranking menu
RyzeConfigGF.zoneGF = {
    centre = vec3(-3281.678467, 7020.229004, 637.579163), -- The center of the circle vec3(-3281.678467, 7020.229004, 637.579163)
    rayon = 230.0,                                       -- The radius of the circle
    hauteur = 50.0,                                      -- Max Z distance from centre (vertical tolerance)
    enter = vec3(-292.5789, -883.5742, 31.0818),       -- devant la PNJ d'accueil (ParislifeRP)
    weapon = 'weapon_revolver_mk2',
    exit = vec3(-311.585297, -883.941833, 31.080629), -- Position when leaving the gunfight zone
    exitHeading = 100.5,                              -- Heading when leaving the gunfight zone 168.7501983642578
    invincibleTime = 3000,                            -- Invincibility time on respawn
    antiSpamGunfight = 1500,                          -- Dont touch this, antispam (min : 1000)
    reward = 10,                                      -- Amount of reward for a kill
    respawnTime = 100,                                -- Respawn time
}

RyzeConfigGF.SpawnPos = { -- Config spawn points (MIN : 1)
    {
        pos = vec3(-3267.128662, 6967.301270, 637.622559),
        heading = 357.0,
    },
    {
        pos = vec3(-3239.947021, 6972.543457, 637.617676),
        heading = 87.0,
    },
    {
        pos = vec3(-3267.117676, 6962.460449, 637.623291), 
        heading = 357.0,
    },
    {
        pos = vec3(-3247.366211, 6987.385254, 637.686340),
        heading = 358.0, 
    },
    {
        pos = vec3(-3261.980225, 6986.614746, 637.693726),
        heading = 267.0,
    },
    {
        pos = vec3(-3255.051025, 6990.187500, 637.714478),
        heading = 0.0,
    },
    {
        pos = vec3(-3261.048096, 6993.736328, 641.302368),
        heading = 263.0,
    },
    {
        pos = vec3(-3255.032227, 6979.814941, 641.292053),
        heading = 172.0,
    },
    {
        pos = vec3(-3255.283691, 6995.415039, 646.064941), 
        heading = 351.0, 
    },
    {
        pos = vec3(-3270.596924, 7014.179199, 637.580872),
        heading = 250.0,
    },
    {
        pos = vec3(-3244.875244, 7031.063965, 637.671265),
        heading = 143.0,
    },
    {
        pos = vec3(-3246.019531, 7049.831055, 637.622681), 
        heading = 234.0, 
    },
    {
        pos = vec3(-3220.058594, 7038.939941, 637.622559),
        heading = 143.0, 
    },
    {
        pos = vec3(-3235.592773, 7026.771973, 637.664001),
        heading = 59.0, 
    },
    { 
        pos = vec3(-3239.311279, 7025.580078, 637.653198), 
        heading = 139.0, 
    },
    {
        pos = vec3(-3241.932861, 7023.459961, 641.256653),
        heading = 132.0, 
    },
    {
        pos = vec3(-3249.829834, 7004.958496, 638.353943),
        heading = 73.0,
    },
    {
        pos = vec3(-3239.592773, 6993.637207, 637.622620),
        heading = 47.0, 
    },
    {
        pos = vec3(-3235.077393, 7002.495117, 637.622681),
        heading = 60.0, 
    },
    {
        pos = vec3(-3269.142090, 7019.880371, 637.622986),
        heading = 248.0,  
    },
}

-- ParislifeRP : PNJ d'accueil de la zone gunfight (bulle « E Zone Gunfight » au-dessus de sa tête)
RyzeConfigGF.ped = {
    enabled = true,
    model = 'a_f_y_business_02',                                  -- jeune femme élégante
    coords = vector4(-292.5789, -883.5742, 31.0818, 176.7276),
    weapon = 'weapon_revolver_mk2',                               -- arme dans les mains (celle du gunfight)
    anim = nil,                                                   -- pas de bras croisés : elle tient son arme le long du corps
    promptHeight = 1.15,                                          -- hauteur de la bulle au-dessus de la PNJ
}
