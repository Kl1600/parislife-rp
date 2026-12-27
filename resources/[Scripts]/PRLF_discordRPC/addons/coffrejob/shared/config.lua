CoffresJob = {
    {
        id = 'coffre_cardealer',
        label = 'Coffre Concessionnaire',
        job = 'cardealer',
        grades = false,
        requireDuty = false,
        coords = vector3(-54.688431, 78.047806, 75.504623),
        radius = 2.0,
        slots = 70,
        weight = 100000,
    },

    {
        id = 'coffre_prefet',
        label = 'Coffre Prefecture',
        job = 'gouv',
        grades = false,          
        requireDuty = false,     
        coords = vector3(-529.568787, -591.046021, 34.681824),
        radius = 2.0,
        slots = 70,
        weight = 100000,        -- en grammes (1 000 000 = 1000 kg)
    },

    {
        id = 'coffre_taxi',
        label = 'Coffre Taxi',
        job = 'taxi',
        grades = false,          
        requireDuty = false,     
        coords = vector3(-1254.528320, -269.359497, 43.809071),
        radius = 2.0,
        slots = 70,
        weight = 100000,        -- en grammes (1 000 000 = 1000 kg)
    },

    {
        id = 'coffre_taxii',
        label = 'Coffre Taxi (Patron)',
        job = 'taxi',
        grades = {4},          
        requireDuty = false,     
        coords = vector3(-1241.251709, -277.785522, 43.885010),
        radius = 2.0,
        slots = 70,
        weight = 100000,        -- en grammes (1 000 000 = 1000 kg)
    },

    {
        id = 'coffre_hornys',
        label = 'Coffre Hornys',
        job = 'hornys',
        grades = false,          
        requireDuty = false,     
        coords = vector3(1253.6495361328, -354.09997558594, 69.184585571289),
        radius = 2.0,
        slots = 70,
        weight = 100000,        -- en grammes (1 000 000 = 1000 kg)
    },

    {
        id = 'coffre_fruitik',
        label = 'Coffre Fruitik',
        job = 'fruitik',
        grades = false,          
        requireDuty = false,     
        coords = vector3(419.311554, 6469.350098, 28.817451),
        radius = 2.0,
        slots = 70,
        weight = 100000,        -- en grammes (1 000 000 = 1000 kg)
    },

    {
        id = 'coffre_fruitiik',
        label = 'Coffre Fruitik (Patron)',
        job = 'fruitik',
        grades = {3},          
        requireDuty = false,     
        coords = vector3(426.847595, 6478.255371, 28.822197),
        radius = 2.0,
        slots = 70,
        weight = 100000,        -- en grammes (1 000 000 = 1000 kg)
    },

    {
        id = 'coffre_metaux',
        label = 'Coffre Metaux',
        job = 'metaux',
        grades = false,          
        requireDuty = false,     
        coords = vector3(1443.259277, 6332.391602, 23.981894),
        radius = 2.0,
        slots = 70,
        weight = 100000,        -- en grammes (1 000 000 = 1000 kg)
    },

    {
        id = 'coffre_metauxx',
        label = 'Coffre Metaux (Patron)',
        job = 'metaux',
        grades = {3},          
        requireDuty = false,     
        coords = vector3(1537.280029, 6340.909180, 24.122461), 
        radius = 2.0,
        slots = 70,
        weight = 100000,        -- en grammes (1 000 000 = 1000 kg)
    },

    {
        id = 'coffre_tabac',
        label = 'Coffre Tabac',
        job = 'tabac',
        grades = false,          
        requireDuty = false,     
        coords = vector3(5330.136230, -5271.848145, 33.186378),
        radius = 2.0,
        slots = 70,
        weight = 100000,        -- en grammes (1 000 000 = 1000 kg)
    },

    {
        id = 'coffre_tabacc',
        label = 'Coffre Tabac (Patron)',
        job = 'tabac',
        grades = {3},          
        requireDuty = false,     
        coords = vector3(15325.367676, -5265.672852, 33.144562),
        radius = 2.0,
        slots = 70,
        weight = 100000,        -- en grammes (1 000 000 = 1000 kg)
    },

    {
        id = 'coffre_police',
        label = 'Coffre Police',
        job = 'police',
        grades = false,
        requireDuty = false,
        coords = vector3(470.078583, -988.894287, 35.062382),
        radius = 2.0,
        slots = 70,
        weight = 100000,
    },

    {
        id = 'coffre_policeee',
        label = 'Coffre Polieeece',
        job = 'police',
        grades = false,
        requireDuty = false, 
        coords = vector3(462.6638, -974.0265, 42.2494),
        radius = 2.0,
        slots = 70,
        weight = 100000,
    },

    {
        id = 'coffre_agentimmo',
        label = 'Coffre Agent Immo',
        job = 'realestateagent',
        grades = false,
        requireDuty = false,
        coords = vector3(-719.899353, 266.784332, 84.130516),
        radius = 2.0,
        slots = 70,
        weight = 100000,
    },

    {
        id = 'coffre_avocat',
        label = 'Coffre Avocat',
        job = 'avocat',
        grades = false,          
        requireDuty = false,     
        coords = vector3(-576.511963, -602.449158, 35.603100),
        radius = 2.0,
        slots = 70,
        weight = 100000,
    },

    {
        id = 'coffre_ltd',
        label = 'Coffre LTD',
        job = 'ltd',
        grades = false,          
        requireDuty = false,     
        coords = vector3(-705.4992, -905.238, 19.21559),
        radius = 2.0,
        slots = 70,
        weight = 300000,        -- 1 000 000 grammes = 1000 kg
    },

    {
        id = 'coffre_ltdsud',
        label = 'Coffre LTD Sud',
        job = 'ltdsud',
        grades = false,          -- true si tu veux limiter à certains grades
        requireDuty = false,     -- true si besoin d’être en service
        coords = vector3(26.5242, -1339.38, 29.49703),
        radius = 2.0,
        slots = 70,
        weight = 300000,        -- en grammes (1 000 000 = 1000 kg)
    },

    {
        id = 'coffre_pompier',
        label = 'Coffre Pompier',
        job = 'pompier',
        grades = false,          -- true si tu veux limiter par grade
        requireDuty = false,     
        coords = vector3(-685.864807, -1444.758667, 16.181839),
        radius = 2.0,
        slots = 70,
        weight = 100000,        -- en grammes (1 000 000 = 1000 kg)
    },

    {
        id = 'coffre_vigneron',
        label = 'Coffre Vigneron',
        job = 'vigne',
        grades = false,          -- true si tu veux limiter par grade
        requireDuty = false,     
        coords = vector3(-1876.695312, 2059.295898, 141.006088),
        radius = 2.0,
        slots = 70,
        weight = 100000,        -- en grammes (1 000 000 = 1000 kg)
    },


    {
        id = 'coffre_vigneboss',
        label = '(Boss) Coffre Vigneron',
        job = 'vigne',
        grades = {3},          -- true si tu veux limiter par grade
        requireDuty = false,     
        coords = vector3(-1894.859741, 2063.653809, 141.016296),
        radius = 2.0,
        slots = 70,
        weight = 100000,        -- en grammes (1 000 000 = 1000 kg)
    },

    {
        id = 'coffre_douanee',
        label = '(Directeur) Coffre Douane',
        job = 'douane',
        grades = {7},          -- true si tu veux limiter par grade
        requireDuty = false,     
        coords = vector3(1549.504028, 832.754639, 82.018005),
        radius = 2.0,
        slots = 70,
        weight = 100000,        -- en grammes (1 000 000 = 1000 kg)
    },

    {
        id = 'coffre_pompierr',
        label = '(Colonel) Coffre Pompier',
        job = 'pompier',
        grades = {15},       -- true si tu veux limiter par grade
        requireDuty = false,     
        coords = vector3(-711.033020, -1450.837524, 16.181816),
        radius = 2.0,
        slots = 70,
        weight = 100000,        -- en grammes (1 000 000 = 1000 kg)
    },

    {
        id = 'coffre_gruppe',
        label = 'Coffre Gruppe6',
        job = 'gruppe',
        grades = false,          -- true si tu veux limiter par grade
        requireDuty = false,     
        coords = vector3(-1019.483521, -1388.163574, 7.405401),
        radius = 2.0,
        slots = 70,
        weight = 100000,        -- en grammes (1 000 000 = 1000 kg)
    },

    {
        id = 'coffre_pariscustom',
        label = 'Coffre Paris Custom',
        job = 'pariscustom',
        grades = false,          -- true si tu veux restreindre par grade
        requireDuty = false,     
        coords = vector3(-345.562103, -126.353966, 39.009697),
        radius = 2.0,
        slots = 70,
        weight = 100000,        -- en grammes (1 000 000 = 1000 kg)
    },

    {
        id = 'coffre_pariiscustom',
        label = '(Patron) Coffre Paris Custom',
        job = 'pariscustom',
        grades = {3},          -- true si tu veux restreindre par grade
        requireDuty = false,     
        coords = vector3(-349.671936, -130.903870, 42.036797),
        radius = 2.0,
        slots = 70,
        weight = 100000,        -- en grammes (1 000 000 = 1000 kg)
    },

    {
        id = 'coffre_parismeca',
        label = 'Coffre Paris Meca',
        job = 'parismeca',
        grades = false,          -- true si tu veux limiter à certains grades
        requireDuty = false,     
        coords = vector3(-2207.163574, -415.625427, 13.821248),
        radius = 4.0,
        slots = 70,
        weight = 100000,        -- en grammes (1 000 000 = 1000 kg)
    },

    {
        id = 'coffre_cergymeca',
        label = 'Coffre Cergy Meca',
        job = 'cergymeca',
        grades = false,          -- true si tu veux limiter à certains grades
        requireDuty = false,     
        coords = vector3(169.442322, 6651.608398, 31.905821),
        radius = 4.0,
        slots = 70,
        weight = 100000,        -- en grammes (1 000 000 = 1000 kg)
    },

    {
        id = 'coffre_cergymecea',
        label = '(Boss) Coffre Cergy Meca',
        job = 'cergymeca',
        grades = {4},         -- true si tu veux limiter à certains grades
        requireDuty = false,     
        coords = vector3(168.947861, 6629.155273, 35.678284),
        radius = 4.0,
        slots = 70,
        weight = 100000,        -- en grammes (1 000 000 = 1000 kg)
    },

    {
        id = 'coffre_parismecaa',
        label = '(Patron) Coffre Paris Meca',
        job = 'parismeca',
        grades = {4},         
        requireDuty = false,     
        coords = vector3(-2229.060303, -374.093536, 19.663948),
        radius = 2.0,
        slots = 70,
        weight = 100000,        -- en grammes (1 000 000 = 1000 kg)
    },

    {
        id = 'coffre_pizzza',
        label = 'Coffre Pizza',
        job = 'pizza',
        grades = false,          
        requireDuty = false,     
        coords = vector3(392.241821, -820.208008, 29.382843),
        radius = 2.0,
        slots = 70,
        weight = 100000,        -- en grammes (1 000 000 = 1000 kg)
    },

    {
        id = 'coffre_bahamas',
        label = 'Coffre Bahamas',
        job = 'bahama',
        grades = false,          
        requireDuty = false,     
        coords = vector3(-1380.245850, -592.064026, 30.216484),
        radius = 2.0,
        slots = 70,
        weight = 100000,        -- en grammes (1 000 000 = 1000 kg)
    },


    {
        id = 'coffre_mumu',
        label = 'Coffre Brigade Municipale',
        job = 'municipale',
        grades = false,          
        requireDuty = false,     
        coords = vector3(58.2132, -384.7724, 41.0032),
        radius = 2.0,
        slots = 70,
        weight = 100000,        -- en grammes (1 000 000 = 1000 kg)
    },

    {
        id = 'coffre_ambulance',
        label = 'Coffre CHU',
        job = 'ambulance',
        grades = false,          
        requireDuty = false,     
        coords = vector3(-1832.296387, -341.452179, 49.464386),
        radius = 2.0,
        slots = 70,
        weight = 100000,        -- en grammes (1 000 000 = 1000 kg)
    },

    {
        id = 'coffre_burgershot',
        label = 'Coffre BurgerShot',
        job = 'burgershot',
        grades = false,          
        requireDuty = false,     
        coords = vector3(-1196.738037, -902.105286, 13.886155),
        radius = 2.0,
        slots = 70,
        weight = 100000,        -- en grammes (1 000 000 = 1000 kg)
    },

    {
        id = 'coffre_gn',
        label = '(Public) Coffre Gendarmerie',
        job = 'gn',
        grades = false,          
        requireDuty = false,     
        coords = vector3(-485.987183, 6025.904297, 34.371552),
        radius = 2.0,
        slots = 70,
        weight = 100000,        -- en grammes (1 000 000 = 1000 kg)
    },

    {
        id = 'coffre_gnn',
        label = '(Colonel) Coffre Gendarmerie',
        job = 'gn',
        grades = {22},          
        requireDuty = false,     
        coords = vector3(-453.067352, 5984.933105, 41.944839),
        radius = 2.0,
        slots = 70,
        weight = 100000,        -- en grammes (1 000 000 = 1000 kg)
    },

    {
        id = 'coffre_ltdnord',
        label = 'Coffre LTD Nord',
        job = 'ltdnord',
        grades = false,          
        requireDuty = false,     
        coords = vector3(112.172157, 6634.961426, 31.997202),
        radius = 4.0,
        slots = 70,
        weight = 100000,        -- en grammes (1 000 000 = 1000 kg)
    },

    {
        id = 'coffre_ltdnordboss',
        label = '(Boss) Coffre LTD Nord',
        job = 'ltdnord',
        grades = {4},          
        requireDuty = false,     
        coords = vector3(116.988716, 6639.449219, 31.997181),
        radius = 4.0,
        slots = 70,
        weight = 100000,        -- en grammes (1 000 000 = 1000 kg)
    },

    {
        id = 'coffre_cergymeca',
        label = 'Coffre Cergy Meca',
        job = 'cergymeca',
        grades = false,          
        requireDuty = false,     
        coords = vector3(44.392456, 6513.355469, 31.912901),
        radius = 2.0,
        slots = 70,
        weight = 100000,        -- en grammes (1 000 000 = 1000 kg)
    },

    {
        id = 'coffre_piizza',
        label = 'Coffre Pizza (Hauteur)',
        job = 'pizza',
        grades = false,          
        requireDuty = false,     
        coords = vector3(547.731384, 111.006165, 96.554291),
        radius = 2.0,
        slots = 70,
        weight = 100000,        -- en grammes (1 000 000 = 1000 kg)
    },


    {
        id = 'coffre_kebab',
        label = 'Coffre Kebab',
        job = 'kebab',
        grades = false,          
        requireDuty = false,     
        coords = vector3(-1261.157837, -1199.474243, 5.365780),
        radius = 2.0,
        slots = 70,
        weight = 100000,        -- en grammes (1 000 000 = 1000 kg)
    },

    {
        id = 'coffre_kebabb',
        label = 'Coffre Kebab (Second Emplacement)',
        job = 'kebab',
        grades = false,          
        requireDuty = false,     
        coords = vector3(-1258.223877, -1209.394287, 5.365777),
        radius = 2.0,
        slots = 70,
        weight = 100000,        -- en grammes (1 000 000 = 1000 kg)
    },

    {
        id = 'coffre_justice',
        label = 'Coffre Justice',
        job = 'justice',
        grades = false,          
        requireDuty = false,     
        coords = vector3(1779.579224, 3649.448730, 35.640591),
        radius = 2.0,
        slots = 70,
        weight = 100000,        -- en grammes (1 000 000 = 1000 kg)
    },


    {
        id = 'coffre_paradise',
        label = 'Coffre Paradise',
        job = 'paradise',
        grades = false,          
        requireDuty = false,     
        coords = vector3(-2096.747314, -619.613586, 5.430611),
        radius = 2.0,
        slots = 70,
        weight = 100000,        -- en grammes (1 000 000 = 1000 kg)
    },

    {
        id = 'coffre_paradisee',
        label = 'Coffre Paradise (Patron)',
        job = 'paradise',
        grades = false,          
        requireDuty = false,     
        coords = vector3(-2098.101807, -616.757141, 5.430609),
        radius = 2.0,
        slots = 70,
        weight = 100000,        -- en grammes (1 000 000 = 1000 kg)
    },
}

