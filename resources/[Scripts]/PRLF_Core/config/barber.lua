local _ENV = PRLF_Core.Env("barber") -- environnement isolé du module (évite les conflits de variables)

Barber = {}

-- Prix de la coupe (payé par la banque uniquement)
Barber.Price = 26
Barber.CameraShift = 0.42 -- décale le visage vers la droite de l'écran (0 = centré)
Barber.PromptDistance = 10.0
Barber.OpenDistance = 1.2

Barber.Blip = { Enabled = true, Sprite = 71, Color = 4, Scale = 0.6, Label = "Coiffeur" }

-- ---------------------------------------------------------------------
--  Mode métier (comme la base) : si des coiffeurs sont en ville, c'est
--  eux qui prennent les clients en charge. Désactivé par défaut.
-- ---------------------------------------------------------------------
Barber.JobMode = {
    Enabled = false,
    Job = "barber",                      -- nom du job ESX des coiffeurs
    AllowSelfServiceWhenNoEmployees = true, -- personne en ville = libre-service
    ServiceDistance = 3.0,               -- distance max du client
    SocietyShare = 1.0,                  -- part du prix versée au coffre « society_<job> » (0 à 1)
    LockedMessage = "Un coiffeur doit vous prendre en charge.",
}

Barber.Pos = {
    vector3(137.6372, -1708.446, 29.29204),
    vector3(1212.336, -473.4004, 66.20798),
    vector3(-33.71448, -152.1818, 57.07648),
    vector3(-1282.472, -1117.272, 6.990112),
    vector3(-813.6538, -183.1552, 37.56894),
    vector3(-278.7602, 6227.632, 31.69552),
    vector3(1931.614, 3730.442, 32.84442),
}

-- ParislifeRP : caméra du coiffeur
Barber.CameraShift    = 0.15 -- décale le visage vers la droite (menu à gauche). 0 = milieu de l'écran, 0.42 = ancien réglage (collé au bord)
Barber.CameraDistance = 0.75 -- distance de la caméra devant le perso (ancien réglage : 0.45, trop près)
