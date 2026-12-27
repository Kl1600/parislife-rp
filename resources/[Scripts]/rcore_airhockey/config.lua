Config = {
    -- send paddle position to your opponent every 33ms (30x/s)
    -- lower the value for faster sync sync between paddles
    PositionSendRate = 33,
    -- maximum time the puck can stay on one side in ms
    PenaltyTime = 10000,
    -- block these while playing
    RestrictedControls = {37, 157, 159, 160, 161, 162, 163, 164, 165, 158, 101, 337, 53, 54, 47, 140, 141, 263, 264,
                          142, 143, 24, 257, 44, 282, 283, 284, 285, 69, 70, 114, 99, 100, 102, 22, 74, 68, 25, 36, 345,
                          346, 347, 91, 92},
    BounceStrength = 0.05, -- camera bounce effect
    DrawTableScore = true, -- draw actual match score for viewers on top tables
    Framework = 0, -- 0: Standalone (no bets), 1: ESX, 2: QBCore
    EnableBets = true,
    MinBet = 1000,
    MaxBet = 10000,
    BetType = 2, -- 1: Choose the lower stake for both (P1 choose 1k, P2 choose 2k, stake will be 1k for both), 2: both can set their own stakes
    WinMultiplier = 2, -- winner gets 2x the stake
    SpawnDistance = 30.0,
    UIFontID = 0, -- fontId (used in menus)
    UIFontName = nil, -- name of the font (used in scaleforms and notifications)
    NotifySystem = 1, -- 1: native notify, 2: okokNotify, 3: esx_notify, 4: qb_notify, 5: ox_notify
    -- Enable rcore_stats? (https://store.rcore.cz/package/6273968)
    Rcore_Stats = GetResourceState("rcore_stats") ~= "missing"
}

Objects = {{
    pos = vector3(-1635.939453, -1052.837891, 12.148856),
    heading = 318.0
}, {
    pos = vector3(-1634.047485, -1054.425537, 12.148856),
    heading = 318.0
}}

Translation = {
MATCH_SETTINGS = "Paramètres du match",
SLOW = "Lent",
MEDIUM = "Moyen",
FAST = "Rapide",
PUCK_SPEED = "Vitesse du palet",
PUCK_SPEED_DESC = "La vitesse maximale du palet.",
MAX_SCORE = "Score maximum",
MAX_SCORE_DESC = "Le match se terminera lorsque quelqu'un atteindra ce nombre de buts.",
START = "Démarrer",
START_DESC = "Appuyez ici pour enregistrer les règles et commencer le match.",
LATENCY_HIGH = "Il semble que votre latence (%s) soit trop élevée. Votre expérience de jeu ne sera pas optimale.",
LATENCY_NORMAL = "Votre latence est de %s",
END_WINNER = "gagnant.",
END_LOSER = "perdant.",
END_STATS_SAVES = "%s arrêts",
END_STATS_SHOTS = "%s tirs au but",
END_STATS_GOALS = "%s buts",
END_STATS_PLAYER = "%s m parcourus par le joueur",
END_STATS_PUCK = "%s m parcourus par le palet",
END_STATS_TITLE = "Air Hockey",
TIMERBAR_PENALTY = "PÉNALITÉ",
WAITING_FOR_OP = "En attente de l'adversaire.",
TABLE_USED = "Cette table de Air Hockey est déjà utilisée par quelqu'un.",
NOT_CLOSE_ENOGUH = "Il semble que vous ne soyez pas assez proche. Reculez et réessayez.",
NOT_ENOUGH_PLAYERS = "Pour commencer une partie de Air Hockey, demandez à un autre joueur de s'approcher de la table.",
WAITING_FOR_OP_TO_JOIN = "En attente que votre adversaire rejoigne le match.",
PRESS_TO_PLAY = "Appuyez sur ~INPUT_CONTEXT~ pour jouer au Air Hockey.",
MATCH_CANCELLED = "Match annulé",
MATCH_CANCELLED_DESC = "L’un de vous s’est déconnecté ou a annulé le match.",
STARTING = "En attente des joueurs...",
WAITING_FOR_HOST = "%s modifie les règles",
PRESS_TO_CONFIRM_BET = "Appuyez sur Entrée pour confirmer le pari de %s sur votre victoire",
READY = "Prêt",
READY_DESC = "Appuyez sur Entrée si vous êtes prêt à jouer.",
WAITING_FOR_OP_READY = "Veuillez attendre que votre adversaire confirme qu’il est prêt.",
BETTINGS_CAPT = "Paris",
BETTINGS_INFOPANEL = "MISE : %s",
BETTING_ACC = "Compte",
BETTING_STAKE = "Mise",
BETTINGS_USE_ACC_DESC = "Utiliser le compte '%s' pour payer la mise. Maximum : %s",
-- Update 1.1.0
PADDLE_SKIN = "Skin de la raquette",
PADDLE_SKIN_DESC = "Choisissez le skin de votre raquette.",
PUCK_SKIN = "Skin du palet",
PUCK_SKIN_DESC = "Choisissez le skin du palet.",
COLOR_BLUE = "Bleu",
COLOR_GREEN = "Vert",
COLOR_RED = "Rouge",
COLOR_ORANGE = "Orange",
COLOR_GRAY = "Gris",
COLOR_PURPLE = "Violet",
COLOR_PINK = "Rose",
COLOR_BLACK = "Noir",
    
    Get = function(key)
        return Translation[key] or "Missing Translation: " .. key
    end
}
