-- =====================================================================
--  PRLF_Core : messages privés Discord personnels + bonus de retour (module « retour »)
--  Utilise le bot Discord du dashboard (server.cfg : set prlf_discord_bot_token "...")
--  Un joueur peut se désinscrire des messages privés en jeu : /mp off  (et /mp on)
-- =====================================================================
ConfigRetour = {
    ServerName  = 'Parislife RP',
    GuildId     = '1185677572768542791',             -- ID de ton serveur Discord (liens vers les patch-notes)
    NameStyle   = 'rp',          -- {name} dans les messages : 'rp' = prénom et nom RP, 'pseudo' = pseudo FiveM
    ConnectLink = 'https://cfx.re/join/e6e3j4m',      -- lien de connexion directe (avec https://)
    DiscordLink = 'https://discord.gg/parislife',     -- invitation Discord
    Image       = 'https://i.imgur.com/2NFDocG.png',  -- bannière des messages (URL d'image), facultatif
    Color       = 1052771,     -- bleu Parislife

    -- ===== Limites (Discord surveille les bots qui envoient beaucoup de MP) =====
    Limits = {
        MaxPerDay    = 700,    -- tous messages confondus, par jour (fils privés : rester sous ~800, Discord limite à ~1000 fils actifs)
        MaxPerWeek   = 2,      -- par joueur et par semaine (le message de bienvenue ne compte pas)
        DelaySeconds = 6,      -- pause entre deux messages
        Hours        = { 13, 23 }, -- messages programmés entre 13 h et 23 h (22.5 = 22 h 30)
        -- Durée de vie d'un message en attente (en heures). Passé ce délai, il est supprimé
        -- au lieu d'être envoyé en retard. 0 = jamais supprimé.
        ExpireHours = {
            default   = 48,
            event     = 1,     -- annonce d'événement (30 min avant)
            cityfull  = 2,     -- « la ville est pleine »
            happyhour = 3,
            jobcall   = 6, groupcall = 6,
            streak    = 6,     -- rappel de série (le soir même)
            giveaway  = 24, recap = 24, feedback = 72,
            welcome   = 0,     -- message de bienvenue : jamais supprimé
            newbieq   = 96,    -- question aux nouveaux non revenus
        },
        -- Priorités (plus le chiffre est grand, plus le message passe tôt dans la file).
        -- À partir de UrgentMin, le message est « urgent » et peut utiliser les places réservées.
        Priority = {
            default = 40,
            welcome = 100, event = 90, cityfull = 85, jobcall = 80, groupcall = 80,
            happyhour = 75, streak = 70,
            newbie = 60, giveaway = 60, newbieq = 55, anniversary = 50, referral = 50, squad = 50,
            orgidle = 50, company = 50, jobmotiv = 45, milestone = 40, recap = 40,
            absence = 30, feedback = 30, afkpromo = 30, bills = 20,
            missions = 20, missionsrem = 20, update = 15,
        },
        UrgentMin = 70,
        -- Joueur absent du Discord du serveur : plus aucun message (et ça ne compte plus dans la limite du jour)
        -- jusqu'à ce qu'il revienne. Revérifié à sa prochaine connexion en jeu, et au plus tard tous les X jours.
        AbsentRecheckDays = 7,
        -- Places gardées chaque jour pour les messages urgents (événements, ville pleine, appels…).
        -- Les autres messages s'arrêtent à MaxPerDay - Reserve. Après ReserveUntil (heure), la réserve est libérée.
        Reserve = 150,
        ReserveUntil = 21.5,
    },

    OptOutCommand = 'mp',      -- /mp off  /mp on

    -- ===== Salon « 🎁・tes-infos-et-cadeaux » : messages perso dans un fil privé par joueur =====
    -- Le message est posté dans un FIL PRIVÉ du joueur dans ce salon, avec une mention :
    -- il reçoit la notification, et lui seul (+ le staff) voit son fil. Un seul fil par joueur, réutilisé.
    -- Salon : les joueurs peuvent VOIR le salon, mais pas y écrire ni créer de fils.
    -- Le bot doit avoir : Voir le salon, Envoyer des messages, Créer des fils privés,
    --                     Envoyer des messages dans les fils, Gérer les fils.
    Infos = {
        Enabled    = true,
        ChannelId  = '1565673446631940282', -- salon 🎁・tes-infos-et-cadeaux
        ThreadName = '🎁 Pour {name}', -- nom du fil privé ({name} = nom RP)
        Always     = true,             -- true = toujours dans le salon (plus de MP du tout)
    },

    -- ===== Anti-cheaters : à qui on n'écrit JAMAIS =====
    Exclusions = {
        TxAdminBans = true,     -- joueurs bannis par txAdmin (bans en cours, pas les bans levés ou expirés)
        -- fichier des bans de txAdmin, lu au démarrage pour reprendre les bans déjà existants
        -- (vide = recherche automatique dans les emplacements habituels)
        TxPlayersDB = '',       -- ex. 'C:/FXServer/txData/default/data/playersDB.json'
        -- temps de jeu minimum pour recevoir « Tu nous manques », « Ton entreprise », palier, anniversaire
        -- (les messages pour les NOUVEAUX joueurs ne sont pas concernés : ils servent justement aux débutants)
        MinPlaytimeHours = 3,
    },

    -- ===== 1. Bienvenue (après la 1re connexion) =====
    Welcome = {
        Enabled = true,
        DelayMinutes = 15,     -- envoyé après 15 min de jeu (le joueur a eu le temps de découvrir)
        Tips = {
            "💼 **Trouve un métier** : les entreprises de farm (Paris Tabac, Fruitik, Métaux) recrutent et payent bien.",
            "📱 **Achète un téléphone** pour joindre les services et les autres Parisiens.",
            "🆘 **Besoin d'aide ?** Fais un report en jeu, un membre du staff te répondra.",
            "📢 **Suis les annonces** sur notre Discord pour ne rien rater.",
        },
    },

    -- ===== 1 bis. Nouveaux joueurs qui ne reviennent pas =====
    -- un nouveau joueur qui ne se reconnecte pas reçoit un message après 1 jour, puis après 1 semaine
    NewPlayer = {
        Enabled = true,
        AfterDays = { 1, 7 },  -- 1er message 24 h après sa dernière connexion, 2e une semaine après (mettre { 2, 7 } pour 48 h)
        NewForDays = 7,        -- « nouveau » = parti moins de 7 jours après sa toute 1re connexion
        ReturnBonus = 10000,   -- cadeau de bienvenue versé quand il revient (une seule fois). 0 = aucun
        Account = 'bank',
        -- ParislifeRP : récompense du lendemain. Le cadeau est versé à tout nouveau joueur qui revient
        -- un AUTRE JOUR que celui de sa 1re connexion (dans les NewForDays jours), même sans message.
        NextDayGift = true,
        -- annonce en jeu pendant sa 1re session (en minutes après son arrivée)
        AnnounceMinutes = { 10, 40 },
        -- Question « pourquoi tu n'es pas revenu ? » aux nouveaux qui ne sont jamais revenus
        Survey = {
            Enabled  = true,
            AfterDays = 3,     -- 3 jours après sa 1re (et unique) session
            MaxDays   = 14,
            Choices = {
                { emoji = '💥', label = 'Crash / chargement trop long' },
                { emoji = '🤷', label = 'Je ne savais pas quoi faire' },
                { emoji = '👥', label = 'Pas assez de monde / d\'aide' },
                { emoji = '😠', label = 'Mauvaise expérience avec un joueur' },
                { emoji = '🎮', label = 'Le serveur ne me plaît pas' },
                { emoji = '⏰', label = 'Pas le temps' },
            },
        },
    },

    -- ===== 2. Paliers de temps de jeu (récompense en jeu + message) =====
    Milestones = {
        Enabled = true,
        Account = 'bank',
        Steps = {
            { hours = 10,  money = 5000 },
            { hours = 50,  money = 20000 },
            { hours = 100, money = 50000 },
            { hours = 250, money = 100000 },
            { hours = 500, money = 200000 },
        },
    },

    -- ===== 3. Anniversaire sur le serveur (1 an, 2 ans...) =====
    Anniversary = {
        Enabled = true,
        Account = 'bank',
        Money = 50000,         -- versé à la prochaine connexion
    },

    -- ===== 4. « Ton entreprise a besoin de toi » =====
    -- envoyé au joueur d'un métier qui ne s'est pas connecté depuis X jours
    CompanyIdle = {
        Enabled = true,
        Days = 2,              -- absent depuis 2 jours
        RepeatDays = 7,        -- pas plus d'un rappel par semaine
        MaxAbsenceDays = 60,   -- au-delà, le message « Tu nous manques » prend le relais
        ExcludeJobs = { 'unemployed', 'chomeur' }, -- jobs ignorés (sans emploi...)
    },

    -- ===== 4 bis. « Ton organisation a besoin de toi » (cités, groupes : job 2) =====
    -- envoyé au membre d'une organisation qui ne s'est pas connecté depuis X jours
    OrgIdle = {
        Enabled = true,
        Days = 2,              -- absent depuis 2 jours
        AlsoOrgDiscord = true, DiscordMaxPerDay = 5, RepeatDays = 7,        -- pas plus d'un rappel par semaine
        MaxAbsenceDays = 60,   -- au-delà, « Tu nous manques » prend le relais
        ExcludeJobs2 = { 'unemployed', 'unemployed2', 'nil', 'none', 'civil', 'lambda' },
    },

    -- ===== 5. Factures impayées (désactivé) =====
    Bills = {
        Enabled = false,
        MinOfflineDays = 2,    -- seulement si le joueur n'est pas venu depuis 2 jours
        RepeatDays = 7,        -- pas plus d'un rappel par semaine
    },

    -- ===== 7. « Tu as laissé filer… » : joueurs actifs qui ne passent pas en zone AFK (ressource prlf_afk) =====
    AfkPromo = {
        Enabled = true,
        Day = 6,               -- jour d'envoi : 6 = vendredi (os.date wday : 1 = dimanche ... 7 = samedi), 0 = n'importe quel jour
        RepeatDays = 7,        -- une fois par semaine maximum par joueur
        ActiveDays = 7,        -- seulement les joueurs venus sur le serveur ces 7 derniers jours
        Nights = 7,            -- « en laissant ton perso en zone AFK chaque nuit » (7 nuits)
        NightEarnings = 30000, -- ce que rapporte une nuit en zone AFK (13 h avec 1 000 €/h, ×3 max)
        TopReward = 500,       -- GC du 1er au classement du dimanche
        PayHour = 20,          -- heure du versement du dimanche
    },

    -- ===== 19. Happy hour : paie et ventes du farm multipliées, à heures fixes =====
    -- day : 1 = dimanche, 2 = lundi, 3 = mardi, 4 = mercredi, 5 = jeudi, 6 = vendredi, 7 = samedi
    HappyHour = {
        Enabled        = true,
        Slots          = {
            { day = 3, from = 20, to = 22 },   -- mardi 20 h – 22 h
            { day = 5, from = 20, to = 22 },   -- jeudi 20 h – 22 h
        },
        Multiplier     = 2,        -- ×2
        PaycheckMinutes = 7,       -- même intervalle que la paie ESX : un salaire en plus à chaque paie
        ExcludeJobs    = { 'unemployed', 'unemployed2', 'chomeur', 'nil', 'civil', 'lambda' },
        AnnounceHour   = 17,       -- message dans les fils vers 17 h le jour même
        ActiveDays     = 7,
    },

    -- ===== 20. Missions de la semaine (3 missions par joueur, renouvelées chaque lundi) =====
    -- en jeu : /missions pour voir sa progression. Récompense versée automatiquement.
    Missions = {
        Enabled      = true,
        Command      = 'missions',
        Account      = 'bank',
        PerMission   = 15000,      -- par mission réussie
        AllBonus     = 30000,      -- bonus si les 3 sont réussies
        SendHours    = { 16, 20 }, -- message du lundi
        ReminderDay  = 5,          -- rappel le jeudi s'il en reste
        ActiveDays   = 7,          -- ParislifeRP : seulement les joueurs venus ces 7 derniers jours
        MinPlayMinutes = 60,       -- et ayant au moins 1 h de jeu au total (pas les tout nouveaux)
        -- missions possibles (3 tirées au hasard par joueur et par semaine). targets = objectifs possibles
        Pool = {
            { kind = 'play',   targets = { 3, 5, 8 } },        -- heures de jeu dans la semaine
            { kind = 'days',   targets = { 3, 4, 5 } },        -- jours différents (au moins 20 min)
            { kind = 'streak', targets = { 3, 5 } },           -- série de connexions
            { kind = 'event',  targets = { 1, 2 } },           -- participer à des événements (ramasser au moins un butin)
            { kind = 'farm',   targets = { 20000, 50000 } },   -- gagner de l'argent en vendant au farm
        },
    },

    -- ===== 21. « Pourquoi tu ne viens plus ? » (réponses visibles dans TAZE > Analyse > Vue générale) =====
    -- le joueur répond en cliquant sur une réaction sous le message, dans son fil.
    -- Salon : les joueurs doivent avoir la permission « Ajouter des réactions ».
    Feedback = {
        Enabled    = true,
        AfterDays  = 14,           -- absent depuis 14 jours
        MaxDays    = 60,
        Choices = {
            { emoji = '⏰', label = 'Pas le temps' },
            { emoji = '😴', label = 'Je m\'ennuie' },
            { emoji = '🐛', label = 'Trop de bugs / crashs' },
            { emoji = '😠', label = 'Ambiance / staff' },
            { emoji = '🎮', label = 'Je joue ailleurs' },
            { emoji = '💬', label = 'Autre' },
        },
    },

    -- ===== 18. « Joue avec tes amis » : invite 2 amis, jouez ensemble, gagnez de l'argent =====
    -- Les amis = ses filleuls (ils ont mis son code parrain = son ID boutique F3 à la création du personnage).
    -- Quand le joueur est en ville en même temps qu'au moins 2 de ses filleuls pendant 1 h (cumulé) dans la semaine,
    -- il gagne Reward, et chaque ami connecté à ce moment-là gagne FriendReward. Une fois par semaine.
    Squad = {
        Enabled         = true,
        Friends         = 2,
        MinutesTogether = 60,
        Reward          = 30000,   -- pour le joueur qui a invité
        FriendReward    = 10000,   -- pour chaque ami connecté avec lui
        Account         = 'bank',
        Day             = 0,       -- message : 0 = un jour au hasard chaque semaine
        SendHours       = { 16, 20 },
        ActiveDays      = 7,
    },

    -- ===== 13. Série de connexions (bonus qui augmente chaque jour d'affilée) =====
    -- un jour compte quand le joueur a joué au moins MinMinutes ce jour-là.
    -- Le bonus est versé en jeu dès que la journée compte ; au-delà du dernier palier, le dernier montant continue.
    Streak = {
        Enabled       = true,
        MinMinutes    = 20,
        Account       = 'bank',
        Rewards       = { 1000, 2000, 3000, 5000, 6000, 8000, 10000 }, -- jour 1, 2, 3 … 7 et plus
        WarnHour      = 20,     -- message « ta série se termine à minuit » envoyé vers 20 h
        WarnMinStreak = 2,      -- seulement à partir d'une série de 2 jours
    },

    -- ===== 14. Événements annoncés à l'avance (horaires de config/event.lua > Auto.fixedTimes) =====
    EventAnnounce = {
        Enabled          = true,
        MinutesBefore    = 30,   -- annoncé 30 min avant
        ActiveDays       = 7,    -- joueurs venus ces 7 derniers jours (et pas connectés)
        PlayerRepeatDays = 3,    -- un joueur reçoit au plus une annonce tous les 3 jours
        MaxRecipients    = 150,  -- par annonce, les plus récemment venus en premier
    },

    -- ===== 15. « La ville est pleine ce soir » (nombre RÉEL de joueurs connectés) =====
    CityFull = {
        Enabled          = true,
        MinPlayers       = 60,   -- envoyé quand au moins 60 joueurs sont connectés
        Hours            = { 18, 23 },
        ActiveDays       = 7,
        PlayerRepeatDays = 3,
        MaxRecipients    = 150,
    },

    -- ===== 16. Récap de la semaine (le dimanche soir) =====
    WeeklyRecap = {
        Enabled   = true,
        Day       = 1,           -- 1 = dimanche
        SendHours = { 18, 21 },
        MinHours  = 1,           -- seulement les joueurs qui ont joué au moins 1 h dans la semaine
    },

    -- ===== 17. Parrainage mis en avant (montants : config/parrainage.lua) =====
    Referral = {
        Enabled    = true,
        MinHours   = 20,         -- joueurs fidèles : au moins 20 h de jeu
        ActiveDays = 7,
        RepeatDays = 30,         -- une fois par mois
    },

    -- ===== 12. « Ce soir, ton métier t'attend » : donner envie de se connecter et de jouer =====
    -- envoyé en fin d'après-midi aux joueurs qui ont sauté une journée (pas venus depuis 18 h à 2 jours).
    -- Au-delà de 2 jours, c'est « Ton entreprise a besoin de toi » qui prend le relais.
    -- Sans emploi : message pour l'inciter à trouver un métier.
    JobMotivation = {
        Enabled         = true,
        SendHours       = { 17, 20 },  -- envoyé entre 17 h et 20 h (juste avant les heures où il y a du monde)
        MinAbsentHours  = 18,          -- pas venu depuis au moins 18 h (il n'a pas encore joué aujourd'hui)
        MaxAbsentDays   = 2,
        RepeatDays      = 7,           -- une fois par semaine maximum par joueur
        UnemployedJobs  = { 'unemployed', 'chomeur' },
        ExcludeJobs     = { 'nil', 'civil', 'lambda' },
    },

    -- ===== 11. Concours de fin de semaine (VIP / RSA Diamond) =====
    -- message envoyé une fois par semaine, le jour choisi, aux joueurs venus ces 14 derniers jours
    Giveaway = {
        Enabled    = true,
        Day        = 0,            -- 0 = un jour au hasard chaque semaine ; sinon 1 = dimanche, 2 = lundi … 7 = samedi
        SendHours  = { 16, 20 },   -- envoyé entre 16 h et 20 h ce jour-là (avant le tirage du soir)
        ActiveDays = 14,           -- seulement les joueurs venus ces 14 derniers jours
        Prize      = 'VIP / RSA Diamond',
        Value      = '70 €',
        Winners    = 2,
        FromHour   = 21,           -- « connecte-toi à partir de 21 h »
        IgnoreWeeklyLimit = true,  -- ne compte pas dans la limite de 2 messages par semaine
    },

    -- ===== 8. Appel aux membres d'un métier absents de la ville =====
    -- manuel : bouton « 📩 Appeler les absents » dans TAZE (Analyse > Métiers / Cités / Groupes)
    -- automatique : un métier sans AUCUN connecté pendant 1 h, en soirée → ses membres absents sont appelés
    JobCall = {
        Enabled = true,
        ActiveDays = 30,       -- seulement les membres venus ces 30 derniers jours
        ManualCooldownMinutes = 30, -- pas deux appels manuels au même métier en moins de 30 min
        Auto = {
            Enabled = true,
            EmptyMinutes = 60,     -- métier vide depuis 60 min
            Hours = { 13, 23 },    -- seulement entre 13 h et 23 h (dans les horaires d'envoi, pour partir tout de suite)
            OncePerDay = true,     -- un appel automatique par métier et par jour maximum
            PlayerRepeatDays = 7,  -- un joueur reçoit au plus un appel automatique par semaine
            IncludeJob2 = true,    -- cités / groupes aussi
            ExcludeJobs = { 'unemployed', 'chomeur', 'nil', 'civil', 'lambda' },
        },
    },

    -- ===== 10. « Ta cité / ton entreprise est en ville » =====
    -- quand assez de membres d'une cité, d'un groupe (job2) ou d'un métier (job) sont connectés en soirée,
    -- les membres absents reçoivent un message avec les noms de ceux qui jouent
    GroupOnline = {
        Enabled = true,
        MinOnline = 4,         -- au moins 4 membres connectés
        Hours = { 9, 23 },     -- seulement entre 9 h et 23 h
        ActiveDays = 14,       -- seulement les membres venus ces 14 derniers jours
        PlayerRepeatDays = 3,  -- un joueur reçoit ce message au plus une fois tous les 3 jours
        ShowNames = 3,         -- noms RP affichés (« Jean, Marie, Kevin et 2 autres ») ; 0 = aucun nom
        IncludeJobs = true,    -- aussi les métiers (job), pas seulement les cités / groupes (job2)
        -- jamais concernés : éboueurs, livreurs intérimaires et sans emploi
        ExcludeJobs = { 'garbage', 'livreur', 'unemployed', 'unemployed2', 'chomeur', 'nil', 'civil', 'lambda' },
    },

    -- ===== 6. « Tu nous manques » + bonus de retour =====
    Absence = {
        Enabled = true,
        AfterDays = { 7, 21 }, -- 1er message après 7 jours d'absence, rappel après 21 jours
        MaxAbsenceDays = 120,  -- au-delà, on n'écrit plus
        -- Nouveautés : salon des patch-notes (ID du salon ; le lien du salon est accepté aussi).
        -- Le bot doit pouvoir lire ce salon. Vide = liste « News » ci-dessous
        PatchNotesChannel = '1185678526993674301',
        News = {
            -- { date = '2026-10-16', text = 'Métiers de farm : bénéfices x3' },
        },
    },

    -- ===== 9. Nouvelle mise à jour : annoncée aux absents =====
    -- dès qu'un nouveau patch-note est posté dans Absence.PatchNotesChannel (vérifié toutes les heures,
    -- envoyé à la vérification suivante pour te laisser le temps de corriger le message)
    Update = {
        Enabled = true,
        MinAbsentDays = 3,     -- absents depuis au moins 3 jours
        MaxAbsentDays = 120,   -- et au plus 120 jours
        MaxRecipients = 250,   -- les 250 absents les plus récents (ceux qui reviennent le plus facilement)
    },

    Bonus = {
        Enabled = true,
        Account = 'bank',
        Tiers = {
            { days = 7,  money = 25000 },
            { days = 30, money = 50000 },
            { days = 90, money = 100000 },
        },
        MinPlaytimeHours = 2,  -- anti double compte
        CooldownDays = 30,     -- un bonus de retour tous les 30 jours maximum
    },

    HeartbeatMinutes = 5,      -- relevé de l'activité (dernière connexion, temps de jeu)

    -- =================================================================
    --  TEXTES DES MESSAGES : modifie-les librement
    --  Mots-clés remplacés automatiquement :
    --    {name} prénom nom RP (ou pseudo, voir NameStyle)  {server} nom du serveur  {days} jours d'absence
    --    {money} montant du cadeau    {hours} heures de jeu        {years} années sur le serveur
    --    {job} métier                 {grade} grade                {colleagues} collègues en ville
    --  Mise en forme Discord : **gras**, *italique*, emojis. Une ligne vide = ''
    -- =================================================================
    Texts = {
        Footer = '🎁 Tes messages perso {server} · /mp off en jeu pour ne plus en recevoir',
        LinksTitle = '🔗 Liens',
        LinkConnect = 'Rejoindre le serveur',
        LinkDiscord = 'Discord',

        Welcome = {
            Title = 'Bienvenue sur {server} ! 🎉',
            Lines = {
                "Salut **{name}**, merci d'avoir rejoint **{server}** !",
                'Voici quelques conseils pour bien démarrer :',
                '',
                '{tips}',  -- remplacé par la liste « Welcome.Tips » plus haut
                '',
                'Bon jeu, et à très vite en ville ! 💙',
            },
        },

        -- nouveau joueur qui ne revient pas : 1er message (24 h)
        NewPlayer1 = {
            Title = "On t'attend sur {server} ! 😊",
            Lines = {
                'Salut **{name}** 👋',
                "Tu as découvert **{server}** récemment, on espère que tes premiers pas t'ont plu !",
                '',
                'Pour bien continuer :',
                '{tips}',
                '',
                'On te garde ta place, reviens quand tu veux ! 💙',
            },
        },
        -- nouveau joueur qui ne revient pas : 2e message (1 semaine)
        NewPlayer2 = {
            Title = "Ta place t'attend toujours sur {server} 💙",
            Lines = {
                "Salut **{name}**, ça fait une semaine qu'on ne t'a pas vu !",
                "Tes débuts à **{server}** n'étaient qu'un aperçu : entreprises qui recrutent, événements, nouveaux joueurs chaque jour…",
                '',
                "Reviens découvrir tout ce que la ville a à t'offrir. 🏙️",
            },
        },
        NewPlayerGiftTitle = "🎁 Un cadeau de bienvenue t'attend",
        NewPlayerGift = 'Reconnecte-toi : **{money}** seront versés sur ton compte à ton retour.',
        HelpTitle = "🆘 Besoin d'un coup de main ?",
        Help = "Fais un report en jeu ou pose ta question sur notre Discord : le staff et les joueurs sont là pour t'aider à démarrer.",

        Absence = {
            Title = 'Tu nous manques sur {server} 💙',
            Lines = {
                'Salut **{name}** 👋',
                "Ça fait **{days} jours** qu'on ne t'a pas vu sur **{server}**, et tu nous manques !",
                "Toute la ville t'attend : reviens nous voir ! 🏙️",
            },
        },
        NewsTitle = '🆕 Les nouveautés depuis ton départ',
        AbsenceGiftTitle = "🎁 Un cadeau t'attend",
        AbsenceGift = "Reconnecte-toi pour recevoir ton **bonus de retour** : jusqu'à **{money}** offerts.",

        Update = {
            Title = '🆕 Nouvelle mise à jour sur {server} !',
            Lines = {
                'Salut **{name}** 👋',
                'Une nouvelle mise à jour vient d\'arriver sur **{server}** :',
                '> **{update}**',
                '',
                'Viens la découvrir en jeu, toute la ville t\'attend ! 🏙️',
            },
        },
        UpdateLinkTitle = '📜 Le patch-note',
        UpdateLink = '[Lire le patch-note complet]({link})',

        Milestone = {
            Title = '🎉 {hours} heures sur {server} !',
            Lines = {
                'Bravo **{name}**, tu viens de passer **{hours} heures** à {server} !',
                'Merci pour ta fidélité : **{money}** ont été versés sur ton compte en jeu. 💙',
            },
        },

        Anniversary = {
            Title = '🎂 {years} an(s) sur {server} !',
            Lines = {
                'Joyeux anniversaire **{name}** ! Ça fait **{years} an(s)** que tu fais partie de {server}. 🎉',
                "Pour te remercier, **{money}** t'attendent en jeu.",
            },
        },

        OrgIdle = {
            Title = '🔥 {org} a besoin de toi !',
            Lines = {
                'Salut **{name}** 👋',
                "Ça fait **{days} jours** qu'on ne t'a pas vu avec **{org}**.",
                '{members}',  -- remplacé par la ligne « Members » ci-dessous (vide s'il n'y a personne)
                '',
                'Le terrain ne se tient pas tout seul : reviens en ville ! 💪',
            },
            Members = 'En ce moment, **{count} membre(s)** de {org} sont en ville sans toi.',
        },

        Company = {
            Title = '💼 {job} a besoin de toi !',
            Lines = {
                'Salut **{name}** 👋',
                "Ça fait **{days} jours** qu'on ne t'a pas vu chez **{job}**{grade}.",
                '{colleagues}',  -- remplacé par la ligne « Colleagues » ci-dessous (vide s'il n'y a personne)
                '',
                'Ton entreprise compte sur toi : reviens prendre ton service ! 💪',
            },
            Grade = ' ({grade})',   -- ajouté après le métier quand le grade est connu
            Colleagues = 'En ce moment, **{colleagues}** collègue(s) sont en ville sans toi.',
        },

        AfkPromo = {
            Title = '💸 Tu as laissé filer jusqu\'à {missed} cette semaine',
            Lines = {
                'Salut **{name}** 👋',
                "Cette semaine, tu ne t'es pas arrêté une seule fois en **zone AFK**…",
                "En laissant ton personnage en zone AFK chaque nuit au lieu de te déconnecter, tu aurais pu gagner jusqu'à **{missed}** ! 🤑",
            },
            HowTitle = '⚙️ Comment ça marche ?',
            How = '**{base} / h** dès la 1re heure, multiplié à chaque heure sans interruption jusqu\'à **{maxHourly} / h**.\nUne nuit complète rapporte jusqu\'à **{night}**.',
            TopTitle = '🏆 Le classement du dimanche',
            Top = 'Chaque dimanche à {payHour} h, les 3 joueurs les plus présents gagnent des GoldCoins : **{topReward} GC** pour le 1er !{leader}',
            Leader = '\nCette semaine, **{topName}** a déjà gagné **{topEarned}** en zone AFK.',
            WhereTitle = '📍 Comment y aller ?',
            Where = 'Va voir le PNJ **« Zone AFK »** en ville, et laisse ton personnage gagner pour toi pendant la nuit.',
        },

        GroupOnline = {
            Title = '🔥 {group} est en ville !',
            Lines = {
                'Salut **{name}** 👋',
                'En ce moment, **{count} membres** de **{group}** sont connectés : {names}.',
                '',
                "Ils n'attendent plus que toi : rejoins-les en ville ! 💪",
            },
        },

        HappyHour = {
            Title = '⏰ Happy hour ce soir : {mult} sur tes gains !',
            Lines = {
                'Salut **{name}** 👋',
                'Ce soir de **{from} h à {to} h**, c\'est **Happy hour** sur {server} :',
                '💼 **Paie {mult}** pour tous les métiers',
                '🌾 **Ventes du farm {mult}**',
                '',
                'Connecte-toi pour en profiter, toute la ville sera là ! 🔥',
            },
        },
        InGameHappyStart = '⏰ ~b~Happy hour !~s~ Jusqu\'à {to} h : ~g~paie et ventes du farm {mult}~s~.',
        InGameHappyEnd   = '⏰ Fin du Happy hour. Merci d\'avoir été là !',

        Missions = {
            Title = '🎯 Tes missions de la semaine',
            Lines = {
                'Salut **{name}** 👋 Voici tes 3 missions de la semaine :',
                '',
                '{list}',
                '',
                '💰 **{per}** par mission réussie, et **{bonus}** de bonus si tu réussis les 3 !',
                'Suis ta progression en jeu avec **/{cmd}**.',
            },
        },
        MissionsReminder = {
            Title = '🎯 Plus que quelques jours pour tes missions !',
            Lines = {
                'Salut **{name}** 👋 Où en sont tes missions ?',
                '',
                '{list}',
                '',
                'Il te reste jusqu\'à dimanche soir pour toucher **{left}** ! 💪',
            },
        },
        MissionLabels = {
            play   = 'Joue **{target} h** cette semaine',
            days   = 'Connecte-toi **{target} jours** différents',
            streak = 'Atteins une série de **{target} jours** d\'affilée',
            event  = 'Participe à **{target} événement(s)**',
            farm   = 'Gagne **{target}** en vendant au farm',
        },
        InGameMission    = '🎯 ~b~Mission réussie !~s~ {label} : ~g~{money}~s~ versés.',
        InGameMissionAll = '🏆 ~b~Les 3 missions réussies !~s~ Bonus : ~g~{money}~s~ versés.',

        Feedback = {
            Title = 'On aimerait comprendre, {name} 💙',
            Lines = {
                'Ça fait **{days} jours** qu\'on ne t\'a pas vu sur {server}.',
                'Pour nous aider à améliorer le serveur, dis-nous pourquoi en **cliquant sur une réaction** sous ce message :',
                '',
                '{choices}',
                '',
                'Seuls toi et le staff voyez ta réponse, et elle nous aide vraiment. Merci ! 🙏',
            },
        },

        Squad = {
            Title = '👥 Invite 2 amis et gagnez ensemble !',
            Lines = {
                'Salut **{name}** 👋',
                'Cette semaine, fais venir **{friends} amis** sur {server} et jouez ensemble ! 🏙️',
                '',
                '1️⃣ Tes amis créent leur personnage avec ton **code parrain** : ton ID boutique, visible dans **F3**.',
                '2️⃣ Jouez **{hours}** ensemble en ville dans la semaine.',
                '3️⃣ Tu gagnes **{reward}**, et chacun de tes amis **{friendReward}** ! 💰',
                '',
                'Bonus : tu touches aussi **{money}** quand chaque ami atteint {refHours} h de jeu. 🤝',
            },
        },
        InGameSquad       = '👥 ~b~Vous jouez ensemble !~s~ {hours} avec tes amis cette semaine : ~g~{money}~s~ versés.',
        InGameSquadFriend = '👥 ~b~Bravo !~s~ Tu as joué avec ton parrain {parrain} cette semaine : ~g~{money}~s~ versés.',

        Streak = {
            Title = '⚠️ Ta série de {streak} jours se termine à minuit !',
            Lines = {
                'Salut **{name}** 👋',
                'Tu t\'es connecté **{streak} jours d\'affilée** : bravo ! 🔥',
                '',
                'Si tu ne joues pas aujourd\'hui, ta série repart à zéro…',
                'Connecte-toi avant minuit pour la garder et toucher **{money}** ! 💰',
            },
        },
        InGameStreak = '🔥 ~b~Série de {streak} jour(s)~s~ ! ~g~{money}~s~ versés.\nReviens demain pour ~g~{next}~s~.',

        EventAnnounce = {
            Title = '🚨 Un événement démarre à {time} !',
            Lines = {
                'Salut **{name}** 👋',
                'À **{time}**, un événement se lance en ville : {events}… 💥',
                '💰 Jusqu\'à **{reward}** à la clé pour les plus rapides !',
                '',
                'Connecte-toi maintenant pour être prêt au départ ! 🏁',
            },
        },

        CityFull = {
            Title = '🔥 {count} joueurs en ville en ce moment !',
            Lines = {
                'Salut **{name}** 👋',
                'Ça bouge ce soir : **{count} joueurs** sont connectés sur {server} ! 🏙️',
                'Business, courses-poursuites, soirées… c\'est le meilleur moment pour jouer.',
                '',
                'Rejoins-les maintenant ! 💪',
            },
        },

        WeeklyRecap = {
            Title = '📊 Ta semaine sur {server}',
            Lines = {
                'Salut **{name}** 👋 Voici ton récap de la semaine :',
                '',
                '⏱️ **{hours}** de jeu sur **{days} jour(s)**',
                '{streak}',
                '{rank}',
                '{jobRank}',
                '',
                '🎯 Objectif de la semaine prochaine : **{goal}** de jeu. Tu relèves le défi ? 💪',
            },
            Streak  = '🔥 Série en cours : **{streak} jour(s)** d\'affilée',
            Rank    = '🏆 Tu fais partie des **{top} %** des joueurs les plus présents',
            JobRank = '💼 **{pos}ᵉ** de **{job}** en temps de jeu',
        },

        Referral = {
            Title = '🤝 Invite un ami sur {server} !',
            Lines = {
                'Salut **{name}** 👋',
                'Tu fais partie des joueurs fidèles de {server}, merci ! 💙',
                '',
                'Fais venir un ami : il entre ton **code parrain** (ton ID boutique, visible dans **F3**) dans la case « Parrain » à la création de son personnage.',
                '💰 Dès qu\'il atteint **{hours} h** de jeu, tu reçois **{money}**.',
                '💎 Et tu touches **{percent} %** des GoldCoins qu\'il dépense en boutique, à vie !',
                '',
                'Jouer à plusieurs, c\'est encore mieux. 🏙️',
            },
        },

        JobMotivation = {
            Title = '💼 Ce soir, {job} t\'attend !',
            Lines = {
                'Salut **{name}** 👋',
                '{colleagues}',
                '{salary}',
                '🔥 Clients, missions, primes… les meilleures heures commencent maintenant : c\'est le moment de faire tourner ton entreprise !',
                '',
                'Connecte-toi et prends ton service, la ville compte sur toi ! 💪',
            },
            Colleagues   = '👥 **{colleagues} collègue(s)** de {job} sont déjà en ville.',
            NoColleagues = '👀 Personne de {job} n\'est encore en ville : sois le premier et rafle tous les clients !',
            Salary       = '💰 En service, tu touches **{salary}** à chaque paie{grade}.',
            Grade        = ' en tant que **{grade}**',
        },
        JobMotivationUnemployed = {
            Title = '💼 Trouve ton métier ce soir !',
            Lines = {
                'Salut **{name}** 👋',
                'Tu n\'as pas encore de métier ? C\'est le moment de te lancer !',
                '',
                '🏢 Passe au **Pôle Emploi** : des entreprises recrutent en ce moment.',
                '💰 Les métiers de farm (**Paris Tabac, Fruitik, Métaux**) payent bien dès le premier jour.',
                '',
                'Connecte-toi ce soir et commence ta carrière à Paris ! 🚀',
            },
        },

        Giveaway = {
            Title = '💎 Gagne un {prize} d\'une valeur de {value} !',
            Lines = {
                'Salut **{name}** 👋',
                'Chaque fin de semaine, **{winners} joueurs** remportent un **{prize}** d\'une valeur de **{value}** ! 🎁',
                '',
                '🕘 Connecte-toi **à partir de {hour} h** : les **{winners} gagnants** sont tirés au sort parmi les joueurs présents en ville.',
                '',
                'Plus on est nombreux, plus la soirée est folle : on t\'attend ! 💙',
            },
        },

        JobCall = {
            Title = '🚨 {job} a besoin de toi !',
            Lines = {
                'Salut **{name}** 👋',
                '{text}',
            },
            AutoText = "En ce moment, **personne de {job}** n'est en ville… Les Parisiens ont besoin de toi : connecte-toi pour reprendre ton service ! 💪",
            ManualText = "La ville a besoin de **{job}** ! Connecte-toi dès que possible pour prendre ton service. 💪",
        },

        -- messages en jeu (notifications)
        InGameReturn = '~b~Content de te revoir !~s~\nTu étais absent depuis {days} jours : ~g~{money}~s~ ont été versés sur ton compte. Bon retour sur {server} !',
        InGameNextDayPromo = '~b~Bienvenue sur {server} !~s~\n🎁 Reviens jouer ~y~demain~s~ et touche ~g~{money}~s~ de cadeau de bienvenue !',
        NewbieSurvey = {
            Title = 'Ton avis compte, {name} 💙',
            Lines = {
                'Tu as découvert {server} il y a **{days} jours**, mais tu n\'es pas revenu.',
                'Qu\'est-ce qui n\'a pas marché ? **Clique sur une réaction** sous ce message :',
                '',
                '{choices}',
                '',
                '🎁 Ton cadeau de bienvenue de **{money}** t\'attend toujours si tu reviens !',
                'Seuls toi et le staff voyez ta réponse. Merci, ça nous aide vraiment ! 🙏',
            },
        },
        InGameNewPlayerReturn = '~b~Content de te revoir parmi nous !~s~\nVoici ton cadeau de bienvenue : ~g~{money}~s~ sur ton compte. Profite bien de {server} !',
        InGameMilestone = '🎉 ~b~{hours} heures~s~ de jeu sur {server} ! Merci pour ta fidélité : ~g~{money}~s~ offerts.',
    },
}
