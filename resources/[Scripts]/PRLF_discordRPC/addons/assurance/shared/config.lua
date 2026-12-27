Assurance = {}

Assurance.AllowedJobs = {
    'police', 
    'gn',
    'municipale',
}

Assurance.Blip = {
    enabled = true, -- true pour activer le blip, false pour le désactiver
    coords = vector3(-14.961470, 6557.806641, 33.240444), 
    sprite = 1,  -- Modifier selon le sprite souhaité
    scale = 0.7, -- Modifier l'échelle si nécessaire
    color = 3,   -- Modifier la couleur si nécessaire
    label = "Assurance"  -- Nom du blip
}

Assurance.Menu = {
    position = vector3(-14.961470, 6557.806641, 33.240444),
    mainTitle = "[E] - Assurance de voiture",
    mainIcon = "fa-solid fa-shield-alt",
    categories = {    
        {
            type = 'vehicle',
            label = 'Assurer mon véhicule',
            icon = 'fa-solid fa-car',
            enabled = true,
            subMenuOptions = {
                {title = 'Assurance - 15 Jours', price = 1500, description = 'Prix: 1500€', duration = 15}, -- "duration = 15" corresponds à 15 jours
                {title = 'Assurance - 30 Jours', price = 3000, description = 'Prix: 3000€', duration = 30},
                {title = 'Assurance - 45 Jours', price = 4000, description = 'Prix: 4000€', duration = 45},
            }
        },
    }
}

Assurance.Ped = {
    enabled = true, -- true pour activer le PED, false pour le désactiveg
    model = 'a_m_m_business_01',
    coords = vector4(-14.961470, 6557.806641, 33.240444-0.9, -50), -- x, y, z, et heading inclus
}