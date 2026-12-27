-- =====================================================================
--  Quête de bienvenue Parislife RP (dans PRLF_Arrivee)
--  Accompagne le nouveau joueur pendant ~30 min, étape par étape.
--  Démarre à la fin de la vidéo d'intro.
--
--  COORDONNÉES : place-toi en jeu à l'endroit voulu et tape /quetepos
--  -> la position s'affiche dans le chat et la console F8, à copier ici.
--  Une étape « goto » sans coordonnées est passée automatiquement
--  (un avertissement s'affiche dans la console serveur).
-- =====================================================================
QueteConfig = {}

-- false = pas de quête : l'ancienne bulle « Location de véhicules » revient
QueteConfig.Enabled = true

-- =====================================================================
--  LIEUX : à remplir avec /quetepos (une seule fois, utilisés par les étapes plus bas)
--  Laisse nil si tu n'as pas encore la position : l'étape « aller à » sera passée.
-- =====================================================================
local LOUEUR      = vector3(-1038.322998, -2731.503906, 20.169231) -- location de véhicules (aéroport)
local LTD         = nil  -- un LTD proche de l'aéroport, ex : vector3(x, y, z)
local AUTOECOLE   = vector3(214.01, -1399.65, 29.69)  -- auto-école (PNJ du code, addons/driveschool)
local POLE_EMPLOI = vector3(-262.43, -905.99, 32.31)  -- conseillère Pôle Emploi (PRLF_Core)

QueteConfig.Title = "Bienvenue à Paris"

-- Le guide qui accompagne le joueur (nom affiché dans les dialogues)
QueteConfig.Guide = {
    name  = "Karim",
    role  = "Ton pote d'enfance",
}

-- Touche pour afficher / cacher le panneau (modifiable par le joueur dans Paramètres > Raccourcis > FiveM)
QueteConfig.ToggleKey = "K"

-- Le joueur peut abandonner la quête avec /passerquete (à taper 2 fois pour confirmer)
QueteConfig.AllowSkip = true

-- Notifications : dNotif « Parislife RP » si lancé, sinon notif GTA
QueteConfig.NotifSubtitle = "Quête"

-- =====================================================================
--  ÉTAPES
--  type :
--    "goto"     -> aller à un endroit (coords + radius)
--    "interact" -> aller à un endroit et appuyer sur E
--    "item"     -> avoir un objet dans l'inventaire (item + count)
--    "license"  -> avoir une licence esx_license (license = "dmv", "drive"...)
--    "earn"     -> gagner X € (liquide + banque) depuis le début de l'étape
--    "playtime" -> jouer X minutes pendant l'étape
--    "rental"   -> louer un véhicule chez le loueur (PRLF_Core, module location)
--    "job"      -> avoir un des métiers de la liste (jobs = { ... })
--    "choice"   -> choix final (deux boutons)
--
--  fallbackMinutes : pour item / license / earn / rental / job, l'étape se valide quand même
--  après X minutes de jeu (au cas où le script concerné n'est pas détectable).
--  gps : point affiché sur la carte avec itinéraire (facultatif pour item / license / earn).
--  reward : { bank = 0, money = 0, items = { { name = "bread", count = 2, label = "Pain" } } }
--  {name} dans les textes = prénom du personnage
-- =====================================================================
QueteConfig.Steps = {
    {
        id = "location",
        type = "rental",
        title = "Ton premier véhicule",
        objective = "Loue un véhicule chez le loueur, à côté de l'aéroport.",
        dialogue = "Wesh {name} ! Ça fait plaisir de te voir à Paris. Première chose : il te faut des roues. Le loueur est juste à côté de l'aéroport, je t'ai mis le GPS.",
        gps = LOUEUR,
        fallbackMinutes = 6, -- s'il ne veut pas louer, il passe quand même à la suite
        hint = "Approche-toi du loueur et appuie sur E pour louer un véhicule.",
        reward = { bank = 0 },
    },
    {
        id = "telephone",
        type = "item",
        title = "Un téléphone, c'est vital",
        objective = "Trouve-toi un téléphone : il est vendu au LTD.",
        dialogue = "Bon, maintenant il te faut un téléphone, sinon personne pourra te joindre. Passe dans un LTD, ils en vendent.",
        item = "phone",
        count = 1,
        gps = LTD,
        fallbackMinutes = 8,
        hint = "Les LTD sont indiqués sur ta carte.",
        reward = { bank = 250 },
    },
    {
        id = "autoecole",
        type = "goto",
        title = "Direction l'auto-école",
        objective = "Va à l'auto-école.",
        dialogue = "Rouler sans permis à Paris, c'est la fourrière direct. Va à l'auto-école, ils vont s'occuper de toi.",
        coords = AUTOECOLE,
        radius = 5.0,
        reward = { bank = 0 },
    },
    {
        id = "code",
        type = "license",
        title = "Le code de la route",
        objective = "Passe ton code à l'auto-école.",
        dialogue = "Commence par le code. Prends ton temps, lis bien les questions !",
        license = "dmv",      -- code (toutes catégories) donné par addons/driveschool
        gps = AUTOECOLE,
        hint = "Parle au moniteur de l'auto-école pour passer le code.",
        reward = { bank = 150 },
    },
    {
        id = "permis",
        type = "license",
        title = "L'épreuve de conduite",
        objective = "Passe l'épreuve de conduite avec l'examinateur.",
        dialogue = "Le code c'est fait, bien joué ! Maintenant l'épreuve de conduite. Respecte les limitations, l'examinateur rigole pas.",
        license = "drive",    -- permis B (voiture) donné par addons/driveschool
        gps = AUTOECOLE,
        reward = { bank = 300 },
    },
    {
        id = "poleemploi",
        type = "job",
        title = "Trouver un job",
        objective = "Va au Pôle Emploi, 3 Alta Street, et choisis un métier.",
        dialogue = "Avec ton permis, t'es prêt à bosser. Passe au Pôle Emploi, tu peux prendre un job direct : éboueur ou livreur intérimaire.",
        jobs = { "garbage", "livreur" }, -- métiers du Pôle Emploi (PRLF_Core/config/pole.lua)
        gps = POLE_EMPLOI,
        fallbackMinutes = 10,
        hint = "Parle à la conseillère (E) et choisis éboueur ou livreur intérimaire.",
        reward = { bank = 0 },
    },
    {
        id = "salaire",
        type = "earn",
        title = "Ton premier salaire",
        objective = "Gagne 300 € en travaillant.",
        dialogue = "Allez, au boulot ! Fais quelques tournées et ramène tes premiers billets.",
        amount = 300,
        hint = "Un point GPS vers ton lieu de travail t'a été donné par le Pôle Emploi.",
        fallbackMinutes = 12,
        reward = { bank = 500 },
    },
    {
        id = "camp",
        type = "choice",
        title = "Choisis ton camp",
        objective = "Paris t'ouvre ses portes. Quelle vie tu veux mener ?",
        dialogue = "Bon {name}, maintenant t'as les bases. À toi de voir quelle vie tu veux : rester dans le droit chemin… ou tenter ta chance dans l'ombre.",
        choices = {
            {
                id = "legal",
                label = "Légal",
                text = "Police, secours, entreprises… Passe au Pôle Emploi ou contacte une entreprise avec ton téléphone (app Services).",
            },
            {
                id = "illegal",
                label = "Illégal",
                text = "Les cités, les groupes, les gros coups… Fais-toi un nom dans la rue. Mais attention, la police veille.",
            },
        },
        reward = { bank = 1000 },
    },
}

-- Message de fin de quête
QueteConfig.FinishText = "Tu connais maintenant l'essentiel de Paris. Bon jeu sur Parislife, {name} !"
