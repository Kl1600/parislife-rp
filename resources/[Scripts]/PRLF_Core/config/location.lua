ConfigLoc = {}

ConfigLoc.DrawDistance = 20.0
ConfigLoc.PromptDistance = 15.0
ConfigLoc.OpenDistance = 2.0
ConfigLoc.HelpText = "Appuyez sur ~INPUT_CONTEXT~ pour accéder au service de location"

ConfigLoc.Catalogue = {
    Voitures = {
        { label = "Nwingo", name = "nwingo", price = 200 },
        { label = "Tlio", name = "tlio", price = 300 },
        { label = "Pagotte IV", name = "pse", price = 800 },
    },
    Motos = {
        { label = "Faggio", name = "faggio", price = 100 },
    },
    Bateaux = {
        { label = "Dinghy", name = "dinghy3",   price = 400 },
        { label = "JetSki", name = "seashark", price = 400 },
    }
}

ConfigLoc.Locations = {
    [1] = {
        label    = "Location Aeroport",
        blip     = { coords = vec3(-1038.8961, -2730.2029, 20.2144), sprite = 326, scale = 0.7, color = 3, name = "Location" },
        ped      = { model = "a_m_m_business_01", pos = vec4(-1038.136963, -2730.139160, 20.169271 - 0.9, 150.1953125) },
        interact = { coords = vec3(-1038.136963, -2730.139160, 20.169271) },
        spawn    = { coords = vector3(-1037.265137, -2727.716309, 19.558928), heading = 239.9613 },
    },
    [2] = {
        label    = "Location Véhicule Parking Central",
        blip     = { coords = vec3(-346.713776, -876.796997, 31.071430), sprite = 326, scale = 0.7, color = 3, name = "Location" },
        ped      = { model = "a_m_m_business_01", pos = vec4(-346.713776, -876.796997, 31.071430 - 0.99, 170.9964141845703) },
        interact = { coords = vec3(-346.713776, -876.796997, 31.071430) },
        spawn    = { coords = vector3(-343.4742, -875.2701, 30.3986), heading = 167.8096 },
    },
    [3] = {
        label    = "Location Bateau",
        IsBoat   = true,
        blip     = { coords = vec3(-284.034454, 6624.982910, 7.258187), sprite = 410, scale = 0.7, color = 3, name = "Location Bateaux" },
        ped      = { model = "a_m_m_business_01", pos = vec4(-283.442627, 6625.366699, 7.203512 - 0.9, 313.5635) },
        interact = { coords = vec3(-284.034454, 6624.982910, 7.258187) },
        spawn    = { coords = vector3(-290.9063, 6621.6758, -0.0428), heading = 46.48891448974609 },
    },
}
