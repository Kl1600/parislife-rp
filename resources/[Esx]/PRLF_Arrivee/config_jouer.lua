-- =====================================================================
--  ParislifeRP : écran « Jouer » affiché juste avant d'apparaître en ville
--  (joueurs qui ont déjà un personnage ; les nouveaux vont direct à la création)
-- =====================================================================
ConfigJouer = {
    Enabled = true,
    ServerName = 'PARISLIFE RP',
    -- vue de fond derrière le menu : caméra fixe
    Camera = {
        coords = vector3(-472.6949, -2176.4587, 105.4117),
        heading = 322.0367,  -- direction regardée
        pitch = -12.0,       -- inclinaison : négatif = regarde vers le bas, positif = vers le haut
        fov = 60.0,
    },
    -- petite phrase en bas de l'écran, pour donner envie de revenir.
    -- {prenom}, {metier} et {grade} sont remplacés. Une phrase est tirée au hasard.
    Phrases = {
        -- après une absence d'au moins 2 jours
        comeback = {
            "Ça faisait longtemps, {prenom} ! Paris n'était pas pareil sans toi.",
            "Te revoilà {prenom} ! La ville a bougé pendant ton absence, viens voir.",
            "{prenom}, tes collègues t'attendaient. Content de te revoir !",
        },
        -- par métier (nom technique du métier ESX)
        jobs = {
            police = {
                "Les rues de Paris comptent sur toi, {grade} {prenom}.",
                "Ta brigade t'attend au commissariat, {grade}.",
                "Une nouvelle patrouille t'attend. La ville est plus sûre quand tu es là.",
            },
            gn = {
                "La Gendarmerie a besoin de toi, {grade} {prenom}.",
                "Ta brigade t'attend, {grade}. Prêt pour une nouvelle mission ?",
            },
            municipale = {
                "La Police Municipale t'attend, {grade} {prenom}.",
            },
            ambulance = {
                "Des vies sont entre tes mains aujourd'hui, {grade} {prenom}.",
                "L'hôpital compte sur toi, {prenom}. Les Parisiens aussi.",
            },
            unemployed = {
                "Ton avenir commence aujourd'hui {prenom} : le Pôle Emploi t'attend !",
                "Et si c'était aujourd'hui que tu trouvais ton métier, {prenom} ?",
            },
        },
        -- tous les autres métiers
        default = {
            "{metier} compte sur toi aujourd'hui, {prenom}.",
            "Ton équipe chez {metier} t'attend, {grade} {prenom}.",
            "Une nouvelle journée à Paris commence. À toi d'écrire ton histoire, {prenom}.",
            "Chaque jour compte : continue de faire grandir {metier}, {prenom} !",
        },
    },
    -- temps de jeu compté toutes les X minutes (et à la déconnexion)
    SaveEveryMinutes = 5,
}
