-- ============================================================
--  GUIDE D'ARRIVÉE
--  Après la création du personnage et le spawn, une bulle
--  « Location de véhicules » avec la distance s'affiche
--  au-dessus de la destination.
-- ============================================================
GuideConfig = {
    Enabled = true,

    -- Point d'arrivée
    Destination = vector3(-1038.322998, -2731.503906, 20.169231),

    ShowGpsRoute = true,    -- itinéraire GPS sur la mini-map (false pour l'enlever)
    ReachRadius = 3.5,      -- distance à laquelle le joueur est considéré comme arrivé (m)
    StartRadius = 400.0,    -- le guide démarre quand le joueur est à moins de X m de l'arrivée
    Timeout = 10 * 60,      -- le guide s'arrête après X secondes

    -- Bulle au-dessus de l'arrivée (même style que le prompt de PRLF_Loc)
    Prompt = {
        title     = "Location de véhicules",
        subtitle  = "Rends-toi ici",
        height    = 2.2,    -- hauteur de la bulle au-dessus du point (m)
        hideUnder = 15.0,   -- cache la bulle à moins de X m : le prompt « E » de PRLF_Loc prend le relais
    },

    -- Notifications dNotif « Parislife RP » (logo + sous-titre), comme PRLF_Core / esx_shop
    Notif = {
        time     = 5000,         -- durée d'affichage (ms)
        subtitle = "Bienvenue",  -- sous-titre sous le logo
    },

    Messages = {
        arrived = "Tu es arrivé. Parle au loueur pour prendre ton premier véhicule.",
    },

    -- ========================================================
    --  ÉCRAN D'ACCUEIL (s'affiche au spawn, avant le guide)
    -- ========================================================
    -- ========================================================
    --  TUTO D'ARRIVÉE (s'affiche au spawn, avant le guide)
    --  Une étape = une photo en fond (html/img/), un titre, un texte et une voix facultative.
    --  {name} est remplacé par le prénom du personnage.
    -- ========================================================
    Welcome = {
        Enabled = true,

        -- ====================================================
        --  VIDÉO D'INTRO (remplace les étapes ci-dessous quand « file » est rempli)
        --  Se lance juste après la création du personnage, en plein écran,
        --  impossible à passer. Le cadeau est donné à la fin de la vidéo.
        --  Format : .mp4 (H.264), comme l'écran de chargement. Si le .mp4 ne se lit pas,
        --  la copie .webm (« fallback ») est lue à la place.
        -- ====================================================
        Video = {
            file     = "video/intro.mp4",
            fallback = nil, -- ex. "video/intro.webm" si tu ajoutes une copie .webm
            volume = 0.8, -- 0.0 à 1.0
            -- Sous-titres : { from = secondes, to = secondes, text = "..." }
            -- (temps calés sur les pauses de la voix : ajuste « from / to » si un sous-titre est en avance ou en retard)
            subtitles = {
                { from = 0.8,  to = 2.6,  text = "Paris…" },
                { from = 2.9,  to = 4.7,  text = "Une ville qui ne dort jamais." },
                { from = 4.8,  to = 5.9,  text = "Ici, chaque choix compte." },
                { from = 5.9,  to = 7.3,  text = "Chaque rencontre peut tout changer." },
                { from = 7.3,  to = 12.4, text = "Deviens policier, ambulancier, mécanicien… ou monte ta propre entreprise." },
                { from = 12.5, to = 14.6, text = "Tu préfères l'ombre ?" },
                { from = 14.6, to = 19.5, text = "Rejoins une cité, impose ton groupe, revendique et prends le contrôle dans ce monde." },
                { from = 19.5, to = 23.7, text = "Braquages. Go fast. Courses-poursuites dans les rues de la capitale." },
                { from = 23.7, to = 27.6, text = "Ton nom peut devenir une légende… ou tomber dans l'oubli." },
                { from = 27.6, to = 30.6, text = "Tout commence maintenant et écris ton histoire." },
            },
        },

        steps = {
            {
                image = "img/bienvenue.jpg",
                tag   = "Bienvenue",
                voice = "sounds/bienvenue.mp3",
                title = "Bienvenue sur Parislife, {name} !",
                text  = "Ton aventure commence ici. Paris est à toi : construis ta vie, ton business et ta réputation. Voici quelques conseils pour bien démarrer.",
            },
            {
                image = "img/location.jpg",
                voice = "sounds/location.mp3",
                tag   = "Étape 1",
                title = "Loue ton premier véhicule",
                text  = "Juste à côté de l'aéroport, le loueur te propose voitures, scooters et bateaux. Approche-toi de lui et appuie sur E pour louer ton premier véhicule.",
                tip   = "Une bulle à l'écran te guidera jusqu'à lui dès la fin du tuto.",
            },
            {
                image = "img/autoecole.jpg",
                voice = "sounds/autoecole.mp3",
                tag   = "Étape 2",
                title = "Passe ton permis à l'auto-école",
                text  = "Rends-toi à l'auto-école ECF pour passer ton code, puis l'épreuve de conduite avec l'examinateur. Avec ton permis en poche, tu pourras rouler en toute légalité.",
                tip   = "L'auto-école est indiquée sur ta carte.",
            },
            {
                image = "img/pole.jpg",
                voice = "sounds/pole.mp3",
                tag   = "Étape 3",
                title = "Trouve ton premier travail",
                text  = "Au Pôle Emploi, au 3 Alta Street, choisis ton premier métier sans candidature : éboueur ou livreur intérimaire. Idéal pour gagner tes premiers euros. Plus tard, monte ton entreprise, reprends une cité ou rejoins un groupe.",
                tip   = "Le Pôle Emploi est indiqué sur ta carte.",
            },
            {
                image = "img/bienvenue.jpg",
                voice = "sounds/fin.mp3",
                tag   = "C'est parti",
                title = "Bon jeu sur Parislife !",
                text  = "Tu as toutes les cartes en main. Respecte les autres joueurs, fais vivre ton personnage et surtout, amuse-toi bien. Toute l'équipe te souhaite un excellent jeu !",
                gift  = true, -- affiche le cadeau de bienvenue sur cette étape
            },
        },

        -- Discord affiché à la dernière étape (laisser vide pour masquer)
        discord = "discord.gg/parislife",

        button = "Commencer à jouer",

        -- Voix : ajoute  voice = "sounds/xxx.mp3"  sur une étape pour qu'une voix soit lue
        -- (fichiers dans html/sounds/, en .mp3 ou .ogg). La voix s'arrête quand on change d'étape.
        voiceVolume = 0.6, -- 0.0 à 1.0 (ParislifeRP : les voix sont maintenant toutes au même niveau)
    },

    -- ========================================================
    --  PROTECTION DES NOUVEAUX JOUEURS
    --  Un nouveau joueur ne peut ni frapper ni tirer (poings, armes blanches, armes à feu)
    --  pendant X minutes de JEU (le temps ne passe pas s'il est déconnecté).
    -- ========================================================
    NoFight = {
        Enabled = true,
        Minutes = 30,
        Messages = {
            blocked = "Tu ne peux pas frapper ni tirer pour le moment : tu es encore nouveau en ville (encore %d min).",
            ended   = "Ta période de nouveau joueur est terminée : tu peux maintenant te défendre.",
        },
    },


    -- ========================================================
    --  CADEAU DE BIENVENUE
    --  Donné UNE SEULE FOIS par personnage, à la fin du tuto
    --  (même s'il clique sur « Passer le tuto »).
    --  Vérifie que les noms d'objets existent dans ton inventaire !
    -- ========================================================
    Gift = {
        Enabled = true,
        money = 0,            -- argent liquide ESX classique (0 pour rien)
        -- argent donné en OBJET « money » (montant au hasard entre min et max)
        moneyItem = { name = 'money', label = 'Argent', min = 5000, max = 9999 },
        bank  = 0,            -- argent en banque (0 pour rien)
        items = {
            { name = 'bread', label = 'Pain',  count = 5 },
            { name = 'water', label = 'Eau',   count = 5 },
        },
        title = "Ton cadeau de bienvenue",
        message = "Ton cadeau de bienvenue a été ajouté : %s",
    },

    -- /guidetest (guide seul) et /welcometest (accueil + guide) pour tester
    DevCommands = false,
}
