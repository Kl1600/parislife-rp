Config = {}

-- Grades wolf-admin qui peuvent poser / retirer des logos (tous les staffs par défaut).
-- Exemple pour limiter : Config.Groups = { f = true, gs = true }
Config.Groups = nil

Config.Command = 'vehlogo'
Config.DrawDistance = 35.0   -- distance à laquelle les logos sont visibles
Config.MaxPerVehicle = 6

-- Logos disponibles. Pour en ajouter un : mettre le PNG (carré, fond transparent,
-- 256x256 conseillé) dans le dossier logos/ et ajouter une ligne ici.
Config.Logos = {
    { name = 'parismeca',   label = 'Paris Meca',   file = 'logos/parismeca.png' },
    { name = 'cergymeca',   label = 'Cergy Meca',   file = 'logos/cergymeca.png' },
    { name = 'pariscustom', label = 'Paris Custom', file = 'logos/pariscustom.png' },
}
