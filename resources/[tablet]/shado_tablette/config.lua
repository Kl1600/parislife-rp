Config = Config or {}

Config.Jobs = {
    police = { 'police' },
    gendarmerie = { 'gn' },
    municipale = { 'municipale' },
}

Config.BossGrades = 3

Config.Orgs = {
    police = {
        jobs = Config.Jobs.police,
        label = 'Police Nationale',
        short = 'PN',
        layout = 'pn',
        prefix = 'PN',
        numberFormat = '{prefix}-{yy}-{seq}',
        place = 'Paris',
        shareWith = { 'gn' },
        header = {
            ministry = { "MINISTÈRE DE L'INTÉRIEUR", "ET DES OUTRE-MER" },
            direction = { 'PRÉFECTURE DE POLICE' },
            service = { 'DIRECTION DE LA SÉCURITÉ', 'DE PROXIMITÉ DE', "L'AGGLOMÉRATION PARISIENNE" },
        },
        unitIntro = 'en fonction à la',
        unit = "Préfecture de Police\nDirection de la Sécurité de Proximité de l'Agglomération Parisienne\nCommissariat Central de Paris",
        residence = 'en résidence au Commissariat Central de Paris',
        stamp = { top = 'POLICE NATIONALE', bottom = 'COMMISSARIAT CENTRAL' },
        opjLabel = "L'Officier de Police Judiciaire",
        bossQualite = 'Commissaire de Police, Officier de Police Judiciaire',
        qualites = {
            { grade = 0, label = 'Agent de Police Judiciaire Adjoint' },
            { grade = 2, label = 'Agent de Police Judiciaire' },
            { grade = 4, label = 'Officier de Police Judiciaire' },
        },
        perms = { view = 0, create = 0, editOthers = 5, delete = 6 },
    },

    gendarmerie = {
        jobs = Config.Jobs.gendarmerie,
        label = 'Gendarmerie Nationale',
        short = 'GN',
        layout = 'gn',
        prefix = 'GN',
        numberFormat = '{seq}/{yyyy}',
        place = 'Paris',
        unitCode = '01234',
        unitShort = 'GD PARIS',
        shareWith = { 'police' },
        header = {
            ministry = { "MINISTÈRE DE L'INTÉRIEUR", "ET DES OUTRE-MER" },
            direction = { 'GENDARMERIE NATIONALE' },
            service = { "Région de gendarmerie d'Île-de-France", 'Groupement de gendarmerie départementale de Paris', 'Compagnie de gendarmerie départementale de Paris' },
        },
        unitIntro = '',
        unit = 'Brigade de gendarmerie départementale de Paris',
        residence = 'en résidence à la brigade de gendarmerie départementale de Paris',
        stamp = { top = 'GENDARMERIE NATIONALE', bottom = 'GD PARIS' },
        opjLabel = "L'Officier de Police Judiciaire",
        bossQualite = 'Commandant de Groupement, Officier de Police Judiciaire',
        qualites = {
            { grade = 0, label = 'Agent de Police Judiciaire Adjoint' },
            { grade = 2, label = 'Agent de Police Judiciaire' },
            { grade = 4, label = 'Officier de Police Judiciaire' },
        },
        perms = { view = 0, create = 0, editOthers = 5, delete = 6 },
    },

    municipale = {
        jobs = Config.Jobs.municipale,
        label = 'Police Municipale',
        short = 'PM',
        layout = 'pm',
        prefix = 'PM',
        numberFormat = '{prefix}-{yy}-{seq}',
        place = 'Paris',

        judicial = false,
        shareWith = { 'police', 'gn' },
        header = {
            ministry = { 'VILLE DE PARIS' },
            direction = { 'MAIRIE' },
            service = { 'POLICE MUNICIPALE' },
        },
        unitIntro = 'en fonction à la',
        unit = "Police Municipale de Paris\nPoste de Police Municipale",
        residence = 'en résidence au poste de Police Municipale de Paris',
        stamp = { top = 'POLICE MUNICIPALE', bottom = 'VILLE DE PARIS' },
        opjLabel = "L'Agent de Police Municipale",
        bossQualite = 'Chef de service de Police Municipale, Agent de Police Judiciaire Adjoint',
        qualites = {
            { grade = 0, label = 'Agent de Police Judiciaire Adjoint' },
            { grade = 2, label = 'Agent de Police Judiciaire' },
        },
        perms = { view = 0, create = 0, editOthers = 3, delete = 4 },
    },
}

Config.Duty = {
    enabled = true,
    command = 'pointeuse',
    required = true,
    jobs = {},
    viewAllGrade = nil,
    maxSession = 12 * 3600,
    keepDays = 0,
    webhook = false,
}

Config.TypeGrades = {
    default = 0,
    enquete = 4,
    enqueteCategories = { "Actes d'enquête", 'Auditions' },
}

Config.Command = 'tablette'
Config.OpenKey = false -- plus de touche : la tablette s'ouvre avec l'objet (inventaire ou touches 1 à 5)
Config.AllowCommand = false -- false : pas de /tablette, /justice, /pointeuse (ouverture uniquement par l'objet)
Config.Item = 'tablette' -- objet à avoir sur soi pour ouvrir la tablette (mettre false pour ne plus l'exiger)
Config.ItemMissing = 'Il vous faut une tablette sur vous (en vente au LTD).'

Config.Animation = {
    enabled = true,
    write = {
        dict = 'missheistdockssetup1clipboard@base',
        anim = 'base',
        props = {
            { model = 'prop_notepad_01', bone = 18905, pos = { 0.1, 0.02, 0.05 }, rot = { 10.0, 0.0, 0.0 } },
            { model = 'prop_pencil_01', bone = 58866, pos = { 0.11, -0.02, 0.001 }, rot = { -120.0, 0.0, 0.0 } },
        },
    },
    read = {
        dict = 'missfam4',
        anim = 'base',
        props = {
            { model = 'p_amb_clipboard_01', bone = 36029, pos = { 0.16, 0.08, 0.1 }, rot = { -130.0, -50.0, 0.0 } },
        },
    },
}

Config.Debug = false
Config.RequireDuty = false
Config.NearbyDistance = 4.0
Config.ShowNamesInNearby = true
Config.SignRequestTimeout = 120
Config.MaxContentLength = 30000
Config.ListLimit = 150

Config.Copies = {
    enabled = true,
    item = 'pv_copy',
    requireClosed = true,
    onePerPerson = true,
    minGrade = { police = 0, gendarmerie = 0, municipale = 0 },
}

Config.Webhook = ''

Config.Discord = {
    enabled = false,
    url = '',
    username = 'Parislife — Tablette',
    avatar = '',
    timeout = 8,
    gavLongAfter = 6 * 3600,
    events = {
        panic      = { enabled = true,  url = '', mention = '@here', color = 0xE1000F, label = 'URGENCE — alerte panic' },
        promotion  = { enabled = true,  url = '', mention = '', color = 0x18753C, label = 'Promotion' },
        demotion   = { enabled = true,  url = '', mention = '', color = 0xD67200, label = 'Rétrogradation' },
        fire       = { enabled = true,  url = '', mention = '', color = 0xE1000F, label = 'Licenciement' },
        gav        = { enabled = true,  url = '', mention = '', color = 0x000091, label = 'Garde à vue' },
        gav_long   = { enabled = true,  url = '', mention = '', color = 0xD67200, label = 'Garde à vue prolongée / longue' },
        fpr        = { enabled = true,  url = '', mention = '', color = 0xE1000F, label = 'FPR — personne recherchée' },
        training   = { enabled = true,  url = '', mention = '', color = 0x000091, label = 'Formations et habilitations' },
        gav_expired= { enabled = true,  url = '', mention = '', color = 0xE1000F, label = 'Garde à vue échue' },
        account    = { enabled = true,  url = '', mention = '', color = 0x6E6E6E, label = 'Comptes tablette' },
    },
}

Config.ReadOnlyJobs = {}
Config.RequirePersonSign = true
Config.PersonSignMandatory = true

Config.Casier = {
    addGrade = 4,
    users = { table = 'users', identifier = 'identifier', first = 'firstname', last = 'lastname',
        birth = 'dateofbirth', sex = 'sex', height = 'height', job = 'job', grade = 'job_grade' },
    licenses = { table = 'user_licenses', owner = 'owner', type = 'type', labels = 'licenses' },
    driving = { 'drive', 'drive_bike', 'drive_truck' },
}

Config.DefaultTheme = 'light'

Config.Documents = {
    perMinute = 8,
}

Config.Notify = {
    sound = true,
    volume = 0.45,
    duration = 9000,
}

Config.Justice = {
    enabled = true,
    tribunal = 'Tribunal judiciaire de Paris',
    parquet = 'Parquet de Paris',
    numberFormat = 'PROC-{yy}-{seq}',
    listLimit = 120,

    command = 'justice',

    sqlLabels = true,

    jobs = {
        justice = {
            [0] = { role = 'greffier' },
            [1] = { role = 'parquet' },
            [2] = { role = 'siege' },
            [3] = { role = 'parquet', chief = true },
            boss = { role = 'siege' },
        },
        avocat = {
            [0] = { role = 'avocat' },
            boss = { role = 'avocat' },
        },
    },

    createGrade = 4,
    gavGrade = 4,
    casierGrade = 2,

    requirePvToTransmit = true,

    defenseTypes = { gav_notification = true, interpellation_audition = true, audition_temoin = true },

    gav = {
        duration = 2 * 3600,
        durations = { 1800, 3600, 5400, 7200, 10800, 14400 },
        prolongation = 3600,
        prolongations = { 1800, 3600, 5400, 7200 },
        maxProlongations = 1,
        warnBefore = 900,
        rights = {
            { key = 'avocat',     label = 'Être assisté par un avocat' },
            { key = 'medecin',    label = 'Être examiné par un médecin' },
            { key = 'proche',     label = 'Faire prévenir un proche' },
            { key = 'employeur',  label = 'Faire prévenir son employeur' },
            { key = 'interprete', label = 'Être assisté par un interprète' },
            { key = 'silence',    label = 'Droit de se taire' },
        },
        outcomes = {
            { key = 'libere',     label = 'Levée — libéré(e) sans suite immédiate' },
            { key = 'convocation',label = 'Levée — libéré(e) sous convocation (COPJ)' },
            { key = 'defere',     label = 'Déféré(e) devant le parquet' },
        },
    },

    hearings = {
        { key = 'comparution_immediate', label = 'Comparution immédiate' },
        { key = 'correctionnelle',       label = 'Audience correctionnelle' },
        { key = 'crpc',                  label = 'CRPC (plaider-coupable)' },
        { key = 'jld',                   label = 'Débat devant le JLD' },
        { key = 'delibere',              label = 'Délibéré' },
    },

    classementMotifs = {
        'Infraction insuffisamment caractérisée',
        'Auteur inconnu / non identifié',
        'Désistement du plaignant',
        'Prescription',
        'Rappel à la loi / réparation',
        'Autre motif',
    },

    mandatKinds = {
        { key = 'recherche',    label = 'Mandat de recherche',        roles = { 'parquet', 'siege' } },
        { key = 'amener',       label = "Mandat d'amener",            roles = { 'parquet', 'siege' } },
        { key = 'perquisition', label = 'Autorisation de perquisition', roles = { 'parquet', 'siege' } },
        { key = 'arret',        label = "Mandat d'arrêt",             roles = { 'siege' } },
        { key = 'depot',        label = 'Mandat de dépôt',            roles = { 'siege' } },
    },
    mandatMaxDays = 60,

    peineKinds = {
        { key = 'amende',      label = 'Amende' },
        { key = 'prison',      label = "Emprisonnement" },
        { key = 'tig',         label = "Travail d'intérêt général" },
        { key = 'permis',      label = 'Suspension du permis de conduire' },
        { key = 'interdiction',label = 'Interdiction / obligation' },
        { key = 'stage',       label = 'Stage obligatoire' },
    },

    parquetAlerts = {
        { key = 'deferement',   label = 'Demande de défèrement' },
        { key = 'differe',      label = 'Demande de report (à différer)' },
        { key = 'prolongation', label = 'Demande de prolongation de garde à vue' },
        { key = 'instructions', label = "Demande d'instructions" },
        { key = 'autre',        label = 'Autre information à porter à la connaissance du parquet' },
    },

    Hooks = {
        onSentence = nil,
        onMandat = nil,
        onGav = nil,
    },
}

Config.Tablette = {
    allGrades = true,
    plaintes = {
        enabled = true,
        prefix = 'PL',
        sla = { enregistree = 48, traitement = 168 },
        kinds = {
            { key = 'plainte',       label = 'Plainte' },
            { key = 'main_courante', label = 'Main courante' },
            { key = 'signalement',   label = 'Signalement' },
        },
    },
    rapports = {
        enabled = true,
        prefix = 'RI',
        natures = {
            'Accident de la circulation', 'Violences', 'Cambriolage / vol', 'Trouble à l\'ordre public', 'Contrôle routier',
            'Différend familial / voisinage', 'Assistance à personne', 'Personne en état d\'ébriété', 'Découverte d\'objets / stupéfiants',
            'Rixe / bagarre', 'Autre',
        },
        suites = {
            'Aucune suite', 'Procès-verbal dressé', 'Plainte enregistrée', 'Personne interpellée', 'Transmis au parquet',
            'Évacuation médicale', 'Main courante',
        },
    },
    permis = {
        enabled = true,
        startPoints = 12,
        licenses = {
            { key = 'drive',       label = 'Permis B (voiture)' },
            { key = 'drive_bike',  label = 'Permis A (moto)' },
            { key = 'drive_truck', label = 'Permis C (poids lourd)' },
        },
        maxPointsAtOnce = 6,
        retentionHours = 72,
        maxSuspensionMonths = 36,
        gradePoints = 0,
        gradeRetention = 0,
        gradeSuspend = 2,
        gradeRestore = 4,
        motifs = {
            'Excès de vitesse', 'Conduite sous l\'emprise de l\'alcool', 'Conduite sous stupéfiants', 'Refus d\'obtempérer',
            'Feu rouge / stop non respecté', 'Téléphone au volant', 'Défaut de ceinture', 'Conduite dangereuse', 'Délit de fuite', 'Autre',
        },
    },
    siv = {
        enabled = true,
        vehicles = { table = 'owned_vehicles', plate = 'plate', owner = 'owner', props = 'vehicle' },
        flagKinds = {
            { key = 'vol',       label = 'Véhicule volé' },
            { key = 'recherche', label = 'Véhicule recherché' },
            { key = 'saisie',    label = 'Saisie judiciaire' },
            { key = 'fraude',    label = 'Plaques falsifiées / fraude' },
            { key = 'opposition', label = 'Opposition préfecture' },
        },
        impoundMotifs = {
            'Stationnement gênant', 'Défaut d\'assurance', 'Véhicule volé retrouvé', 'Saisie judiciaire',
            'Conduite sous l\'emprise de l\'alcool', 'Délit de fuite', 'Véhicule abandonné', 'Autre',
        },
        fineMotifs = {
            'Excès de vitesse', 'Stationnement interdit', 'Défaut d\'assurance', 'Feu rouge / stop non respecté',
            'Défaut de contrôle technique', 'Conduite dangereuse', 'Autre',
        },
        insuranceScript = { enabled = true, resource = 'PRLF_discordRPC' },
        insurers = { 'AXA', 'MAIF', 'Groupama', 'Allianz', 'MMA', 'Autre' },
        maxFine = 2000,
        scanDistance = 15.0,
        gradeFlag = 0, gradeLift = 1, gradeImpound = 0, gradeRelease = 2, gradeInsurance = 0, gradeFine = 0,
    },
    rh = {
        enabled = true,
        passwordRequired = false,
        gradeManage = nil,
        unemployedJob = 'unemployed',
        nearbyDistance = 8.0,
        minPassword = 6,
        maxFails = 5,
        lockMinutes = 5,
        cardItem = nil,
        loginRateMax = 8,
        doubleValidation = {
            enabled = true,
            minTargetGrade = 4,
            fire = true,
            demote = true,
            approveGrade = 4,
            bossBypass = true,
            selfApprove = false,
            ttlMinutes = 120,
        },
        salary = {
            enabled = true,
            minGrade = nil,
            max = 50000,
            table = 'job_grades',
        },
        resetCooldown = 600,
        tempLength = 8,
        tempCharset = 'ABCDEFGHJKMNPQRSTUVWXYZ23456789',
        historyKeep = 80,
        users = { job = 'job', grade = 'job_grade' },
    },
    cic = {
        enabled = true,
        gradeCommand = 2,
        maxCallsign = 12,
        callTtlMinutes = 180,
        historyKeep = 15,
        refreshSeconds = 5,
        assignStatus = 'route',
        defaultRadio = { label = 'Réseau tactique', freq = '100.0' },
        radio = {
        },
        statuses = {
            { key = 'dispo',   label = 'Disponible',   color = '#18753c' },
            { key = 'route',   label = 'En route',     color = '#d67200' },
            { key = 'place',   label = 'Sur place',    color = '#7b4bd0' },
            { key = 'pause',   label = 'Indisponible', color = '#6b7280' },
            { key = 'urgence', label = 'URGENCE',      color = '#e1000f' },
        },
        priorities = {
            { key = 1, label = 'Urgent', color = '#e1000f' },
            { key = 2, label = 'Normal', color = '#d67200' },
            { key = 3, label = 'Différé', color = '#0a76f6' },
        },
        patrols = {
            maxCrew = 4,
            kinds = { 'Patrouille', 'Contrôle routier', 'Intervention', 'Îlotage', 'Surveillance', 'Police-secours', 'Autre' },
            vehicleRequired = true,
            plate = false,
            sectorRequired = true,
            crewCanStatus = true,
        },
        rules = {
            createCall = 'all',
            selfAssign = true,
            closeOwnCall = true,
        },
        operator = {
            enabled = true,
            default = { short = 'CO', title = 'Régulation du centre', minGrade = 0, overrideGrade = 4 },
            orgs = {
                police      = { short = 'TN',   title = 'Opérateur TN (Police nationale)',      minGrade = 0, overrideGrade = 4 },
                gendarmerie = { short = 'CORG', title = 'Opérateur CORG (Gendarmerie)',        minGrade = 0, overrideGrade = 4 },
                municipale  = { short = 'CSU',  title = 'Opérateur CSU (Police municipale)',    minGrade = 0, overrideGrade = 4 },
            },
            autoFirst = true,
            directOverride = true,
            holderCanAccept = true,
            rankCanGrant = true,
            rankCanCommand = true,
            rankCanRelease = true,
            vacantFallback = true,
            requestTtl = 120,
            timeoutGrants = false,
            releaseOnLogout = true,
        },
        panic = {
            enabled = true,
            command = 'pannic',
            commandAlias = { 'panique', 'panic' },
            allServices = true,
            services = {},
            notifyCenter = true,
            key = '',
            cooldown = 900,
            sound = true, soundName = 'Beep_Red', soundSet = 'DLC_HEIST_HACKING_SNAKE_SOUNDS',
            soundSeconds = 5,
            soundInterval = 700,
            blip = true, blipSprite = 161, blipColor = 1, blipSeconds = 180,
        },
        journal = {
            enabled = true,
            logStatus = true,
            listLimit = 500,
            export = true,
            exportMax = 2000,
        },
        phone = {
            enabled = true,
            lbPhone = {
                enabled = true,
                companies = {
                    police     = 'police',
                    gn         = 'gendarmerie',
                    municipale = 'municipale',
                },
            },
            calls = { enabled = true, prio = 1, dedupe = 45 },
            messages = { enabled = true, prio = 2 },
            numbers = {
                ['17']  = { label = 'Urgences — Police secours', orgs = { 'police', 'gendarmerie' }, prio = 1 },
                ['112'] = { label = 'Urgences — 112',            orgs = { 'police', 'gendarmerie', 'municipale' }, prio = 1 },
            },
            rateMax = 5,
            allowClientEvent = true,
        },
        map = { x = -5874.0, y = 8849.0, size = 13298.0 },
    },

    ui = {
        title = 'Parislife',
        subtitle = 'Tablette de service',
        loginAlert = 'Veuillez vous authentifier',
        footer = 'Poste sécurisé — accès réservé aux agents habilités',
        showLegal = true,
        legal = '',
    },
    categories = {
    },
    cards = {
    },
    notify = {
        cooldown = 20,
    },

    security = {
        rateLimit = true,
        consultLog = true,
        consultListLimit = 200,
    },
    retention = {
        consultDays = 90,
        notifDays = 30,
        loginDays = 90,
        sivDays = 90,
        cicJournalDays = 60,
    },
    attach = {
        enabled = true,
        kinds = { plainte = true, pv = true, dossier = true },
        max = 20,
        labelMax = 120,
        urlMax = 500,
        https = true,
        allowedHosts = {},
        imageExt = { 'png', 'jpg', 'jpeg', 'gif', 'webp' },
        deleteGrade = 3,
        rateMax = 20,
        journal = true,
    },
    stats = {
        enabled = true,
        minGrade = 2,
        keepDays = 180,
        topAgents = 10,
        slowResponse = 600,
        periods = { 1, 7, 30, 90 },
    },
    remind = {
        enabled = true,
        interval = 300,
        plaintes = { enabled = true, afterDays = 3, repeatDays = 2, minGrade = 2, maxReminders = 3, statuses = { 'enregistree', 'traitement' }, orgChief = true },
        mandats = { enabled = true, beforeHours = 48, expiredToo = true },
        audiences = { enabled = true, tomorrow = true, hour = 18 },
    },
    fpr = {
        enabled = true,
        writeGrade = 2,
        liftGrade = 2,
        defaultDays = 30,
        maxDays = 365,
        dangerLabels = { [0] = 'Aucune précaution particulière', [1] = 'Prudence : peut être armé ou violent', [2] = 'Dangereux : intervention renforcée' },
        kinds = {
            { key = 'mandat',   label = 'Mandat de recherche',     danger = 1 },
            { key = 'evade',    label = 'Évadé / en fuite',        danger = 2 },
            { key = 'disparu',  label = 'Personne disparue',       danger = 0 },
            { key = 'fugue',    label = 'Mineur fugueur',          danger = 0 },
            { key = 'interdit', label = 'Interdiction (territoire, contact…)', danger = 0 },
            { key = 'surveil',  label = 'À contrôler / surveillance', danger = 0 },
        },
        alertAll = true,
        alertMinDanger = 1,
        notifyOnConsult = true,
        consultCooldown = 900,
        rateMax = 30,
        keepDays = 365,
    },
    training = {
        enabled = true,
        manageGrade = 3,
        selfApprove = false,
        maxPending = 3,
        requestCooldownDays = 3,
        noteMax = 200,
        cacheSeconds = 60,
        keepDays = 365,
        catalog = {
            police = {
                { key = 'conduite',   label = "Conduite d'urgence",       desc = 'Conduite en intervention et poursuite.', minGrade = 0, validityDays = 0 },
                { key = 'recruter',   label = 'Espace RH',  desc = 'Recruter, virer, promouvoir et gérer les agents.', minGrade = 0, validityDays = 0, validateGrade = 4, noDelegate = true, unlocks = { grants = { 'recruter' } } },
                { key = 'enquete',    label = 'Habilitation enquête',      desc = "Actes d'enquête, auditions et ouverture de dossiers.", minGrade = 1, validityDays = 0, validateGrade = 3, unlocks = { dg = { 'create' }, grants = { 'enquete' } } },
                { key = 'armes',      label = 'Registre des armes',        desc = 'Enregistrer, remettre et retirer les armes du registre.', minGrade = 0, validityDays = 0, validateGrade = 2, unlocks = { grants = { 'registre_arme' } } },
                { key = 'scelles',    label = 'Garde des scellés',         desc = 'Saisir, transférer et clôturer les scellés.', minGrade = 0, validityDays = 0, validateGrade = 2, unlocks = { grants = { 'registre_scelle' } } },
                { key = 'tir',        label = 'Tir et armement',          desc = 'Maniement des armes de service.', minGrade = 0, validityDays = 365 },
                { key = 'regulation', label = 'Régulation radio (TN)',    desc = 'Tenue du poste TN et gestion des appels.', minGrade = 0, validityDays = 0 },
                { key = 'fpr',        label = 'Habilitation FPR',         desc = 'Inscrire et lever des personnes recherchées.', minGrade = 1, validityDays = 0, unlocks = { grants = { 'fpr_write' } } },
                { key = 'opj',        label = 'Officier de Police Judiciaire', desc = 'Qualité OPJ : procédures, garde à vue, casier.', minGrade = 1, validityDays = 0, validateGrade = 4,
                    unlocks = { qualite = 'Officier de Police Judiciaire', dg = { 'create', 'gav', 'casier', 'casierAdd', 'alert' }, perms = { 'create' }, grants = { 'fpr_write', 'stats' } } },
                { key = 'inspection', label = 'Inspection générale (IGPN)', desc = "Accès aux enquêtes de l'inspection interne.", minGrade = 2, validityDays = 0, validateGrade = 5, unlocks = { grants = { 'inspection' } } },
            },
            gendarmerie = {
                { key = 'conduite',   label = "Conduite d'urgence",       desc = 'Conduite en intervention et poursuite.', minGrade = 0, validityDays = 0 },
                { key = 'recruter',   label = 'Espace RH',  desc = 'Recruter, virer, promouvoir et gérer les agents.', minGrade = 0, validityDays = 0, validateGrade = 4, noDelegate = true, unlocks = { grants = { 'recruter' } } },
                { key = 'enquete',    label = 'Habilitation enquête',      desc = "Actes d'enquête, auditions et ouverture de dossiers.", minGrade = 1, validityDays = 0, validateGrade = 3, unlocks = { dg = { 'create' }, grants = { 'enquete' } } },
                { key = 'armes',      label = 'Registre des armes',        desc = 'Enregistrer, remettre et retirer les armes du registre.', minGrade = 0, validityDays = 0, validateGrade = 2, unlocks = { grants = { 'registre_arme' } } },
                { key = 'scelles',    label = 'Garde des scellés',         desc = 'Saisir, transférer et clôturer les scellés.', minGrade = 0, validityDays = 0, validateGrade = 2, unlocks = { grants = { 'registre_scelle' } } },
                { key = 'tir',        label = 'Tir et armement',          desc = 'Maniement des armes de service.', minGrade = 0, validityDays = 365 },
                { key = 'regulation', label = 'Régulation radio (CORG)',  desc = 'Tenue du poste CORG et gestion des appels.', minGrade = 0, validityDays = 0 },
                { key = 'fpr',        label = 'Habilitation FPR',         desc = 'Inscrire et lever des personnes recherchées.', minGrade = 1, validityDays = 0, unlocks = { grants = { 'fpr_write' } } },
                { key = 'opj',        label = 'Officier de Police Judiciaire', desc = 'Qualité OPJ : procédures, garde à vue, casier.', minGrade = 1, validityDays = 0, validateGrade = 4,
                    unlocks = { qualite = 'Officier de Police Judiciaire', dg = { 'create', 'gav', 'casier', 'casierAdd', 'alert' }, perms = { 'create' }, grants = { 'fpr_write', 'stats' } } },
                { key = 'inspection', label = 'Inspection générale (IGGN)', desc = "Accès aux enquêtes de l'inspection interne.", minGrade = 2, validityDays = 0, validateGrade = 5, unlocks = { grants = { 'inspection' } } },
            },
            municipale = {
                { key = 'conduite',   label = "Conduite d'urgence",       desc = 'Conduite en intervention.', minGrade = 0, validityDays = 0 },
                { key = 'recruter',   label = 'Espace RH',  desc = 'Recruter, virer, promouvoir et gérer les agents.', minGrade = 0, validityDays = 0, validateGrade = 4, noDelegate = true, unlocks = { grants = { 'recruter' } } },
                { key = 'enquete',    label = 'Habilitation enquête',      desc = "Actes d'enquête, auditions et ouverture de dossiers.", minGrade = 1, validityDays = 0, validateGrade = 3, unlocks = { dg = { 'create' }, grants = { 'enquete' } } },
                { key = 'armes',      label = 'Registre des armes',        desc = 'Enregistrer, remettre et retirer les armes du registre.', minGrade = 0, validityDays = 0, validateGrade = 2, unlocks = { grants = { 'registre_arme' } } },
                { key = 'scelles',    label = 'Garde des scellés',         desc = 'Saisir, transférer et clôturer les scellés.', minGrade = 0, validityDays = 0, validateGrade = 2, unlocks = { grants = { 'registre_scelle' } } },
                { key = 'regulation', label = 'Régulation radio (CSU)',   desc = 'Tenue du poste CSU.', minGrade = 0, validityDays = 0 },
                { key = 'fpr',        label = 'Habilitation FPR',         desc = 'Inscrire et lever des personnes recherchées.', minGrade = 1, validityDays = 0, unlocks = { grants = { 'fpr_write' } } },
                { key = 'apj',        label = 'Agent de Police Judiciaire', desc = 'Qualité APJ : rédaction de procédures.', minGrade = 1, validityDays = 0, validateGrade = 3,
                    unlocks = { qualite = 'Agent de Police Judiciaire', dg = { 'create' }, perms = { 'create' } } },
            },
            default = {
                { key = 'conduite',   label = "Conduite d'urgence",       desc = 'Conduite en intervention.', minGrade = 0, validityDays = 0 },
                { key = 'recruter',   label = 'Espace RH',  desc = 'Recruter, virer, promouvoir et gérer les agents.', minGrade = 0, validityDays = 0, validateGrade = 4, noDelegate = true, unlocks = { grants = { 'recruter' } } },
                { key = 'enquete',    label = 'Habilitation enquête',      desc = "Actes d'enquête, auditions et ouverture de dossiers.", minGrade = 1, validityDays = 0, validateGrade = 3, unlocks = { dg = { 'create' }, grants = { 'enquete' } } },
                { key = 'armes',      label = 'Registre des armes',        desc = 'Enregistrer, remettre et retirer les armes du registre.', minGrade = 0, validityDays = 0, validateGrade = 2, unlocks = { grants = { 'registre_arme' } } },
                { key = 'scelles',    label = 'Garde des scellés',         desc = 'Saisir, transférer et clôturer les scellés.', minGrade = 0, validityDays = 0, validateGrade = 2, unlocks = { grants = { 'registre_scelle' } } },
                { key = 'regulation', label = 'Régulation radio',         desc = 'Tenue du poste de régulation.', minGrade = 0, validityDays = 0 },
                { key = 'fpr',        label = 'Habilitation FPR',         desc = 'Inscrire et lever des personnes recherchées.', minGrade = 1, validityDays = 0, unlocks = { grants = { 'fpr_write' } } },
            },
        },
    },
    registry = {
        enabled = true,
        rateMax = 40,
        keepDays = 730,
        textMax = 800,
        sites = {
            { key = 'cc_paris', label = 'Commissariat central', org = 'police', cells = { 'C1', 'C2', 'C3', 'C4', 'C5', 'C6' } },
            { key = 'bt_paris', label = 'Brigade territoriale', org = 'gendarmerie', cells = { 'C1', 'C2', 'C3', 'C4' } },
            { key = 'pm_paris', label = 'Poste de police municipale', org = 'municipale', cells = { 'C1', 'C2' } },
        },
        cellRights = {
            { key = 'avocat',  label = 'Avocat',            limitMin = 30 },
            { key = 'medecin', label = 'Médecin',           limitMin = 180 },
            { key = 'proche',  label = 'Proche prévenu',    limitMin = 60 },
            { key = 'repas',   label = 'Repas',             limitMin = 360 },
            { key = 'visite',  label = 'Visite médicale',   limitMin = 720 },
        },
        requisitionBases = { 'Réquisition à personne qualifiée', 'Réquisition à opérateur', 'Réquisition bancaire', 'Réquisition à établissement de santé', 'Autre' },
        heat = { periods = { 1, 7, 30, 90 } },
        types = {
            cellule = {
                label = 'Cellule', plural = 'Cellules', prefix = 'CEL', icon = 'lock', vis = 'org', write = { 'member' }, manageGrade = 2,
                title = '{nom} {prenom} — {cell}', sub = { 'cell', 'motif' },
                fields = {
                    { key = 'cell', label = 'Cellule', type = 'select', optionsFrom = 'cells', required = true, span = 3 },
                    { key = 'nom', label = 'Nom', required = true, max = 60, span = 3 },
                    { key = 'prenom', label = 'Prénom', required = true, max = 60, span = 3 },
                    { key = 'motif', label = 'Motif du placement', required = true, max = 160, span = 3 },
                    { key = 'dossier', label = 'N° de procédure / GAV', max = 40, span = 3 },
                    { key = 'obs', label = 'Observations', type = 'textarea', max = 500, span = 6, rows = 3 },
                },
                statuses = { { 'actif', 'Placée', 'warn' }, { 'libere', 'Libérée', 'ok', true }, { 'transfere', 'Transférée', 'grey', true } },
                start = 'actif', rights = true, attach = false,
            },
            transfert = {
                label = 'Transfèrement', plural = 'Transfèrements', prefix = 'TRF', icon = 'send', vis = 'targeted', write = { 'member' }, manageGrade = 2,
                title = '{nom} {prenom} — {from} → {to}', sub = { 'from', 'to' },
                fields = {
                    { key = 'nom', label = 'Nom du détenu', required = true, max = 60, span = 3 },
                    { key = 'prenom', label = 'Prénom', required = true, max = 60, span = 3 },
                    { key = 'from', label = 'Site de départ', type = 'select', optionsFrom = 'sites', required = true, span = 3 },
                    { key = 'to', label = "Site d'arrivée", type = 'select', optionsFrom = 'sites', required = true, span = 3 },
                    { key = 'depart', label = 'Départ prévu', type = 'datetime', required = true, span = 3 },
                    { key = 'equipage', label = 'Équipage / escorte', max = 160, span = 3, placeholder = 'Indicatifs ou noms des agents' },
                    { key = 'motif', label = 'Motif', required = true, max = 160, span = 6 },
                    { key = 'consignes', label = 'Consignes de sécurité', type = 'textarea', max = 400, span = 6, rows = 3 },
                },
                statuses = { { 'demande', 'Demandé', 'info' }, { 'valide', 'Validé', 'ok' }, { 'en_cours', 'En cours', 'warn' }, { 'termine', 'Terminé', 'grey', true }, { 'refuse', 'Refusé', 'danger', true }, { 'annule', 'Annulé', 'grey', true } },
                start = 'demande', dueField = 'depart', dueOpen = { 'demande', 'valide' }, dueText = 'Transfèrement non démarré à l\'heure prévue', destSite = 'to',
            },
            cj = {
                label = 'Contrôle judiciaire', plural = 'Contrôles judiciaires', prefix = 'CJ', icon = 'calendar', vis = 'all', write = { 'opj', 'magistrat' }, manageGrade = 3,
                title = '{nom} {prenom} — pointage {lieu}', sub = { 'obligations' },
                fields = {
                    { key = 'nom', label = 'Nom', required = true, max = 60, span = 3 },
                    { key = 'prenom', label = 'Prénom', required = true, max = 60, span = 3 },
                    { key = 'dossier', label = 'N° de procédure', max = 40, span = 3 },
                    { key = 'juridiction', label = 'Juridiction', max = 80, span = 3 },
                    { key = 'obligations', label = 'Obligations', type = 'textarea', required = true, max = 600, span = 6, rows = 4, placeholder = 'Interdiction de paraître, de contact, remise du passeport…' },
                    { key = 'lieu', label = 'Lieu de pointage', required = true, max = 80, span = 3 },
                    { key = 'periode', label = 'Pointage tous les (jours)', type = 'number', min = 1, max = 90, value = 7, required = true, span = 3 },
                },
                statuses = { { 'actif', 'En cours', 'ok' }, { 'leve', 'Levé', 'grey', true }, { 'revoque', 'Révoqué', 'danger', true } },
                start = 'actif', pointage = 'periode', dueText = 'Pointage non effectué dans le délai', recurring = true,
            },
            arme = {
                label = 'Arme', plural = "Registre des armes", prefix = 'ARM', habil = 'registre_arme', icon = 'shield', vis = 'all', write = { 'member' }, manageGrade = 1, unique = 'serie',
                title = '{type} {modele} n° {serie}', sub = { 'nature', 'titulaire_nom' },
                fields = {
                    { key = 'nature', label = 'Catégorie', type = 'select', options = { { 'service', 'Arme de service' }, { 'civile', 'Arme civile déclarée' } }, required = true, span = 3 },
                    { key = 'detention', label = 'Régime', type = 'select', options = { { 'attribuee', 'Attribuée (service)' }, { 'detention', 'Détention déclarée' }, { 'port', 'Port autorisé' } }, required = true, span = 3 },
                    { key = 'type', label = "Type d'arme", required = true, max = 60, span = 3, placeholder = 'Pistolet, fusil…' },
                    { key = 'modele', label = 'Marque / modèle', required = true, max = 80, span = 3 },
                    { key = 'serie', label = 'Numéro de série', required = true, max = 40, span = 3 },
                    { key = 'classe', label = 'Classement', type = 'select', options = { { '', '—' }, { 'A', 'Catégorie A' }, { 'B', 'Catégorie B' }, { 'C', 'Catégorie C' }, { 'D', 'Catégorie D' } }, span = 3 },
                    { key = 'titulaire_nom', label = 'Titulaire — nom', required = true, max = 60, span = 3 },
                    { key = 'titulaire_prenom', label = 'Titulaire — prénom', required = true, max = 60, span = 3 },
                },
                statuses = { { 'actif', 'Active', 'ok' }, { 'perdue', 'Perdue', 'warn' }, { 'volee', 'Volée', 'danger' }, { 'saisie', 'Saisie', 'violet' }, { 'restituee', 'Restituée', 'grey', true }, { 'reformee', 'Réformée', 'grey', true } },
                start = 'actif', attach = false,
            },
            lien = {
                label = 'Lien', plural = "Liens d'enquête", prefix = 'LIE', icon = 'link', vis = 'org', write = { 'member' }, manageGrade = 2, graph = true,
                title = '{a} — {rel} — {b}', sub = { 'note' },
                fields = {
                    { key = 'a', label = 'Entité A', required = true, max = 80, span = 4, placeholder = 'Nom, plaque, n° de dossier…' },
                    { key = 'a_type', label = 'Type', type = 'select', options = { { 'personne', 'Personne' }, { 'vehicule', 'Véhicule' }, { 'affaire', 'Affaire' }, { 'lieu', 'Lieu' } }, span = 2 },
                    { key = 'rel', label = 'Nature du lien', type = 'select', options = { { 'complice', 'Complice' }, { 'famille', 'Famille' }, { 'associe', 'Associé' }, { 'proprietaire', 'Propriétaire' }, { 'suspect', 'Suspect dans' }, { 'temoin', 'Témoin dans' }, { 'frequente', 'Fréquente' } }, required = true, span = 6 },
                    { key = 'b', label = 'Entité B', required = true, max = 80, span = 4 },
                    { key = 'b_type', label = 'Type', type = 'select', options = { { 'personne', 'Personne' }, { 'vehicule', 'Véhicule' }, { 'affaire', 'Affaire' }, { 'lieu', 'Lieu' } }, span = 2 },
                    { key = 'fiab', label = 'Fiabilité', type = 'select', options = { { 'A', 'A — Certaine' }, { 'B', 'B — Probable' }, { 'C', 'C — Possible' }, { 'D', 'D — À vérifier' } }, span = 6 },
                    { key = 'note', label = 'Précisions', type = 'textarea', max = 400, span = 6, rows = 3 },
                },
                statuses = { { 'actif', 'Actif', 'ok' }, { 'infirme', 'Infirmé', 'grey', true } }, start = 'actif',
            },
            renseignement = {
                label = 'Note de renseignement', plural = 'Notes de renseignement', prefix = 'RNS', icon = 'eye', vis = 'org', write = { 'member' }, manageGrade = 2,
                title = '{sujet}', sub = { 'source', 'fiab' },
                fields = {
                    { key = 'sujet', label = 'Sujet', required = true, max = 120, span = 6 },
                    { key = 'source', label = 'Source', type = 'select', options = { { 'terrain', 'Observation terrain' }, { 'humaine', 'Source humaine' }, { 'fichier', 'Exploitation de fichier' }, { 'anonyme', 'Signalement anonyme' } }, span = 3 },
                    { key = 'fiab', label = 'Fiabilité', type = 'select', options = { { 'A', 'A — Certaine' }, { 'B', 'B — Probable' }, { 'C', 'C — Possible' }, { 'D', 'D — À vérifier' } }, span = 3 },
                    { key = 'contenu', label = 'Contenu', type = 'textarea', required = true, max = 800, span = 6, rows = 6 },
                    { key = 'lie', label = 'Personnes / dossiers liés', max = 160, span = 6 },
                },
                statuses = { { 'actif', 'Exploitable', 'ok' }, { 'archive', 'Archivée', 'grey', true } }, start = 'actif', attach = true,
            },
            requisition = {
                label = 'Réquisition', plural = 'Réquisitions', prefix = 'REQ', icon = 'scale', vis = 'targeted', write = { 'opj', 'magistrat' }, manageGrade = 3, destField = 'dest', respondDest = true,
                title = '{objet}', sub = { 'dest', 'base' },
                fields = {
                    { key = 'dest', label = 'Service destinataire', type = 'select', optionsFrom = 'orgs', required = true, span = 3 },
                    { key = 'delai', label = 'Délai de réponse (heures)', type = 'number', min = 1, max = 720, value = 48, required = true, span = 3 },
                    { key = 'objet', label = 'Objet', required = true, max = 140, span = 6 },
                    { key = 'base', label = 'Base légale', type = 'select', optionsFrom = 'bases', span = 3 },
                    { key = 'dossier', label = 'N° de procédure', max = 40, span = 3 },
                    { key = 'nom', label = 'Personne visée — nom', max = 60, span = 3 },
                    { key = 'prenom', label = 'Personne visée — prénom', max = 60, span = 3 },
                    { key = 'detail', label = 'Informations demandées', type = 'textarea', required = true, max = 600, span = 6, rows = 5 },
                },
                statuses = { { 'emise', 'Émise', 'info' }, { 'repondue', 'Réponse reçue', 'ok', true }, { 'refusee', 'Refusée', 'danger', true }, { 'annulee', 'Annulée', 'grey', true } },
                start = 'emise', dueHours = 'delai', dueText = 'Réquisition sans réponse dans le délai', alertDest = true, attach = true,
            },
            objet = {
                label = 'Objet', plural = 'Objets trouvés / perdus', prefix = 'OBJ', icon = 'archive', vis = 'org', write = { 'member' }, manageGrade = 1,
                title = '{objet}', sub = { 'sens', 'lieu' },
                fields = {
                    { key = 'sens', label = 'Nature', type = 'select', options = { { 'trouve', 'Objet trouvé' }, { 'perdu', 'Objet perdu (déclaration)' } }, required = true, span = 3 },
                    { key = 'objet', label = 'Objet', required = true, max = 100, span = 3 },
                    { key = 'desc', label = 'Description', type = 'textarea', max = 400, span = 6, rows = 3 },
                    { key = 'lieu', label = 'Lieu', max = 100, span = 3 },
                    { key = 'date', label = 'Date et heure', type = 'datetime', span = 3 },
                    { key = 'decl_nom', label = 'Déclarant — nom', max = 60, span = 3 },
                    { key = 'decl_prenom', label = 'Déclarant — prénom', max = 60, span = 3 },
                    { key = 'contact', label = 'Contact', max = 80, span = 3 },
                    { key = 'rangement', label = 'Rangement', max = 60, span = 3 },
                },
                statuses = { { 'enregistre', 'Enregistré', 'info' }, { 'restitue', 'Restitué', 'ok', true }, { 'transmis', 'Transmis', 'violet', true }, { 'detruit', 'Détruit', 'grey', true } },
                start = 'enregistre', attach = true, noteOnClose = true,
            },
            constat = {
                label = "Constat d'accident", plural = "Constats d'accident", prefix = 'CST', icon = 'car', vis = 'org', write = { 'member' }, manageGrade = 2, insurance = { 'a_plaque', 'b_plaque' },
                title = '{a_plaque} / {b_plaque} — {lieu}', sub = { 'lieu', 'resp' },
                fields = {
                    { section = 'Véhicule A' },
                    { key = 'a_nom', label = 'Conducteur — nom', required = true, max = 60, span = 3 },
                    { key = 'a_prenom', label = 'Prénom', required = true, max = 60, span = 3 },
                    { key = 'a_plaque', label = 'Plaque', required = true, max = 12, span = 2 },
                    { key = 'a_assureur', label = 'Assureur', max = 60, span = 2 },
                    { key = 'a_contrat', label = 'N° de contrat', max = 40, span = 2 },
                    { section = 'Véhicule B' },
                    { key = 'b_nom', label = 'Conducteur — nom', required = true, max = 60, span = 3 },
                    { key = 'b_prenom', label = 'Prénom', required = true, max = 60, span = 3 },
                    { key = 'b_plaque', label = 'Plaque', required = true, max = 12, span = 2 },
                    { key = 'b_assureur', label = 'Assureur', max = 60, span = 2 },
                    { key = 'b_contrat', label = 'N° de contrat', max = 40, span = 2 },
                    { section = 'Circonstances' },
                    { key = 'lieu', label = "Lieu de l'accident", required = true, max = 100, span = 3 },
                    { key = 'date', label = 'Date et heure', type = 'datetime', span = 3 },
                    { key = 'resp', label = 'Responsabilité', type = 'select', options = { { 'indetermine', 'Indéterminée' }, { 'a', 'Véhicule A' }, { 'b', 'Véhicule B' }, { 'partage', 'Partagée' } }, span = 3 },
                    { key = 'blesses', label = 'Blessés', type = 'select', options = { { 'non', 'Aucun' }, { 'legers', 'Blessés légers' }, { 'graves', 'Blessés graves' } }, span = 3 },
                    { key = 'circ', label = 'Description', type = 'textarea', required = true, max = 700, span = 6, rows = 5 },
                },
                statuses = { { 'brouillon', 'Brouillon', 'warn' }, { 'valide', 'Validé', 'ok', true }, { 'transmis', 'Transmis aux assurances', 'violet', true } },
                start = 'brouillon', attach = true,
            },
            scelle = {
                label = 'Scellé', plural = 'Scellés', prefix = 'SCE', habil = 'registre_scelle', icon = 'archive', vis = 'org', write = { 'member' }, manageGrade = 2, custody = true,
                title = '{objet} — {dossier}', sub = { 'stockage', 'dossier' },
                fields = {
                    { key = 'objet', label = 'Objet saisi', required = true, max = 100, span = 3 },
                    { key = 'qte', label = 'Quantité', max = 40, span = 3, placeholder = '1 unité, 2 kg…' },
                    { key = 'desc', label = 'Description', type = 'textarea', max = 400, span = 6, rows = 3 },
                    { key = 'dossier', label = 'N° de procédure', required = true, max = 40, span = 3 },
                    { key = 'nature', label = 'Nature', type = 'select', options = { { 'preuve', 'Pièce à conviction' }, { 'stup', 'Stupéfiants' }, { 'arme', 'Arme' }, { 'numeraire', 'Numéraire' }, { 'document', 'Document' }, { 'autre', 'Autre' } }, span = 3 },
                    { key = 'nom', label = 'Propriétaire ou mis en cause — nom', max = 60, span = 3 },
                    { key = 'prenom', label = 'Prénom', max = 60, span = 3 },
                    { key = 'lieu', label = 'Lieu de saisie', max = 100, span = 3 },
                    { key = 'date', label = 'Date et heure de saisie', type = 'datetime', span = 3 },
                    { key = 'cadre', label = 'Cadre juridique', type = 'select', options = { { 'flagrance', 'Flagrance' }, { 'preliminaire', 'Enquête préliminaire' }, { 'rogatoire', 'Commission rogatoire' }, { 'douane', 'Douane' } }, span = 3 },
                    { key = 'stockage', label = 'Lieu de conservation', type = 'select', options = { { 'scelles', 'Salle des scellés' }, { 'coffre', 'Coffre-fort' }, { 'froid', 'Chambre froide' }, { 'labo', 'Laboratoire' }, { 'greffe', 'Greffe' } }, required = true, span = 3 },
                },
                statuses = { { 'saisi', 'Saisi', 'info' }, { 'depot', 'En dépôt', 'ok' }, { 'expertise', 'En expertise', 'violet' }, { 'greffe', 'Remis au greffe', 'grey', true }, { 'restitue', 'Restitué', 'grey', true }, { 'detruit', 'Détruit', 'grey', true } },
                start = 'saisi', attach = true, noteOnClose = true,
            },
            mandat = {
                label = 'Mandat', plural = 'Mandats', prefix = 'MDT', icon = 'gavel', vis = 'all', write = { 'magistrat' }, manageGrade = 3, exec = 'opj', broadcast = true,
                title = '{nature} — {nom} {prenom}', sub = { 'nature', 'dossier' },
                fields = {
                    { key = 'nature', label = 'Nature du mandat', type = 'select', options = { { 'perquisition', 'Mandat de perquisition' }, { 'amener', "Mandat d'amener" }, { 'arret', "Mandat d'arrêt" }, { 'recherche', 'Mandat de recherche' }, { 'depot', 'Mandat de dépôt' }, { 'comparution', 'Mandat de comparution' } }, required = true, span = 6 },
                    { key = 'nom', label = 'Personne visée — nom', required = true, max = 60, span = 3 },
                    { key = 'prenom', label = 'Prénom', required = true, max = 60, span = 3 },
                    { key = 'adresse', label = 'Lieu visé', max = 140, span = 3 },
                    { key = 'dossier', label = 'N° de procédure', max = 40, span = 3 },
                    { key = 'juridiction', label = 'Juridiction', max = 80, span = 3 },
                    { key = 'echeance', label = "Valable jusqu'au", type = 'datetime', required = true, span = 3 },
                    { key = 'motif', label = 'Motif et qualification', type = 'textarea', required = true, max = 600, span = 6, rows = 4 },
                    { key = 'instructions', label = "Instructions d'exécution", type = 'textarea', max = 500, span = 6, rows = 3 },
                },
                statuses = { { 'delivre', 'Délivré', 'info' }, { 'execution', "En cours d'exécution", 'warn' }, { 'execute', 'Exécuté', 'ok', true }, { 'expire', 'Expiré', 'grey', true }, { 'annule', 'Annulé', 'grey', true } },
                start = 'delivre', dueField = 'echeance', dueOpen = { 'delivre', 'execution' }, dueText = 'Mandat arrivé à échéance', attach = true, noteOnClose = true,
            },
            note = {
                label = 'Note de service', plural = 'Notes de service', prefix = 'NDS', icon = 'message', vis = 'org', write = { 'manager' }, manageGrade = 3, ack = true,
                title = '{titre}', sub = { 'prio', 'ref' },
                fields = {
                    { key = 'titre', label = 'Objet', required = true, max = 140, span = 4 },
                    { key = 'prio', label = 'Priorité', type = 'select', options = { { 'info', 'Information' }, { 'important', 'Important' }, { 'urgent', 'Urgent' } }, required = true, span = 2 },
                    { key = 'ref', label = 'Référence', max = 60, span = 6, placeholder = 'Note n° …' },
                    { key = 'contenu', label = 'Contenu', type = 'textarea', required = true, max = 800, span = 6, rows = 8 },
                },
                statuses = { { 'active', 'En vigueur', 'ok' }, { 'archive', 'Archivée', 'grey', true } }, start = 'active', attach = true,
            },
            inspection = {
                label = 'Enquête interne', plural = 'Inspection interne', prefix = 'IG', icon = 'eye-off', vis = 'inspection', write = { 'inspection' }, manageGrade = 99, confidential = true,
                title = '{agent_nom} {agent_prenom} — {gravite}', sub = { 'agent_service', 'origine' },
                fields = {
                    { key = 'agent_nom', label = "Agent concerné — nom", required = true, max = 60, span = 3 },
                    { key = 'agent_prenom', label = 'Prénom', required = true, max = 60, span = 3 },
                    { key = 'agent_service', label = 'Service', type = 'select', optionsFrom = 'orgs', span = 3 },
                    { key = 'gravite', label = 'Gravité', type = 'select', options = { { 'mineure', 'Mineure' }, { 'serieuse', 'Sérieuse' }, { 'grave', 'Grave' } }, span = 3 },
                    { key = 'origine', label = 'Origine', type = 'select', options = { { 'plainte', 'Plainte citoyenne' }, { 'signalement', 'Signalement interne' }, { 'hierarchie', 'Saisine hiérarchique' }, { 'parquet', 'Saisine du parquet' } }, span = 3 },
                    { key = 'plainte', label = 'N° de plainte liée', max = 40, span = 3 },
                    { key = 'faits', label = 'Faits reprochés', type = 'textarea', required = true, max = 800, span = 6, rows = 6 },
                },
                statuses = { { 'ouverte', 'Ouverte', 'info' }, { 'enquete', "En cours d'enquête", 'warn' }, { 'transmise', 'Transmise au parquet', 'violet' }, { 'classee', 'Classée sans suite', 'grey', true }, { 'sanction', 'Sanction prononcée', 'danger', true } },
                start = 'ouverte', attach = true,
            },
        },
    },

    fiche = { enabled = true, rateMax = 30, limit = 15 },
    cabinet = {
        enabled = true,
        prefix = 'CAB',
        feeModes = { 'Forfait', 'Taux horaire', 'Aide juridictionnelle', 'Pro bono' },
    },
}

Config.Megaphone = {
    enabled = true,
    command = 'megaphone',
    range = 60.0,
    maxRange = 150.0,
    maxSeconds = 10,
    cooldown = 8,
    requireVehicle = false,
}

-- Amendes envoyées dans esx_billing. L'argent va sur le compte « society_<job> »
-- de l'agent ; pour un autre compte : societes = { police = 'society_police' }.
Config.Facturation = {
    enabled  = true,
    societes = {},
    montantMax = 5000, -- maximum d'une amende saisie à la main sur une fiche
}

Config.LbPhone = {
    enabled       = true,
    notifications = true,
    numbers       = true,
    app           = 'Services',
}

Config.LegalArticles = {
    { code = "111-3",   category = "Code pénal", title = "Principe de légalité",
        content = "Nul ne peut être puni pour un crime ou pour un délit dont les éléments ne sont pas définis par la loi, ou pour une contravention dont les éléments ne sont pas définis par le règlement." },
    { code = "121-1",   category = "Code pénal", title = "Responsabilité personnelle",
        content = "Nul n'est responsable pénalement que de son propre fait." },
    { code = "311-1",   category = "Code pénal", title = "Définition du vol",
        content = "Le vol est la soustraction frauduleuse de la chose d'autrui. Il est puni de trois ans d'emprisonnement et de 45 000 euros d'amende." },
    { code = "311-4",   category = "Code pénal", title = "Vol aggravé",
        content = "Le vol est puni de cinq ans d'emprisonnement et de 75 000 euros d'amende lorsqu'il est commis par plusieurs personnes agissant en qualité d'auteur ou de complice, sans qu'elles constituent une bande organisée." },
    { code = "222-13",  category = "Code pénal", title = "Violences",
        content = "Les violences ayant entraîné une incapacité de travail inférieure ou égale à huit jours ou n'ayant entraîné aucune incapacité de travail sont punies de trois ans d'emprisonnement et de 45 000 euros d'amende lorsqu'elles sont commises avec circonstances aggravantes." },
    { code = "433-3",   category = "Code pénal", title = "Outrage à personne dépositaire de l'autorité publique",
        content = "Constitue un outrage puni d'un an d'emprisonnement et de 15 000 euros d'amende les paroles, gestes ou menaces, les écrits ou images de toute nature non rendus publics adressés à une personne chargée d'une mission de service public." },

    { code = "62-2",    category = "Code de procédure pénale", title = "Garde à vue",
        content = "La garde à vue est une mesure de contrainte décidée par un officier de police judiciaire, sous le contrôle de l'autorité judiciaire, par laquelle une personne à l'encontre de laquelle il existe une ou plusieurs raisons plausibles de soupçonner qu'elle a commis ou tenté de commettre un crime ou un délit puni d'une peine d'emprisonnement est maintenue à la disposition des enquêteurs." },
    { code = "63",      category = "Code de procédure pénale", title = "Durée de la garde à vue",
        content = "La durée de la garde à vue ne peut excéder vingt-quatre heures. Toutefois, elle peut être prolongée pour un nouveau délai de vingt-quatre heures au plus, sur autorisation écrite et motivée du procureur de la République." },
    { code = "63-1",    category = "Code de procédure pénale", title = "Notification des droits",
        content = "La personne placée en garde à vue est immédiatement informée par un officier de police judiciaire ou, sous son contrôle, par un agent de police judiciaire, de son placement, de la durée, de la qualification des faits, du droit d'être assistée par un avocat et de garder le silence." },

    { code = "L234-1",  category = "Code de la route", title = "Conduite en état d'ivresse",
        content = "Le fait de conduire un véhicule sous l'empire d'un état alcoolique caractérisé par une concentration d'alcool dans le sang égale ou supérieure à 0,80 gramme par litre est puni de deux ans d'emprisonnement et de 4 500 euros d'amende." },
    { code = "L235-1",  category = "Code de la route", title = "Conduite sous stupéfiants",
        content = "Le fait de conduire un véhicule après avoir fait usage de substances ou plantes classées comme stupéfiants est puni de deux ans d'emprisonnement et de 4 500 euros d'amende." },
}

Config.Natinf = {
    { code = "10001", label = "Conduite sans permis", type = "Délit", prix = 800 },
    { code = "10002", label = "Conduite sans assurance", type = "Délit", prix = 750 },
    { code = "10003", label = "Conduite sous alcool > 0.8 g/L", type = "Délit", prix = 1500 },
    { code = "10004", label = "Conduite sous stupéfiants", type = "Délit", prix = 1500 },
    { code = "10005", label = "Refus d'obtempérer", type = "Délit", prix = 2000 },
    { code = "10006", label = "Délit de fuite", type = "Délit", prix = 2000 },
    { code = "10007", label = "Excès de vitesse > 50 km/h", type = "Délit", prix = 1500 },
    { code = "10008", label = "Conduite malgré suspension ou annulation", type = "Délit", prix = 1200 },

    { code = "90001", label = "Vol avec arme", type = "Crime", prix = "Tribunal" },
    { code = "90002", label = "Tentative de meurtre", type = "Crime", prix = "Tribunal" },
    { code = "90003", label = "Trafic de stupéfiants", type = "Crime", prix = "Tribunal" },
    { code = "90004", label = "Prise d'otage", type = "Crime", prix = "Tribunal" },
    { code = "90005", label = "Braquage armé", type = "Crime", prix = "Tribunal" },
    { code = "90006", label = "Tir avec arme à feu en public", type = "Crime", prix = "Tribunal" },
    { code = "90007", label = "Homicide involontaire aggravé", type = "Crime", prix = "Tribunal" },

    { code = "20001", label = "Vol simple", type = "Délit", prix = 600 },
    { code = "20002", label = "Dégradation de biens publics", type = "Délit", prix = 500 },
    { code = "20003", label = "Cambriolage", type = "Délit", prix = 1200 },
    { code = "20004", label = "Violence aggravée", type = "Délit", prix = 1500 },
    { code = "20005", label = "Escroquerie", type = "Délit", prix = 700 },
    { code = "20006", label = "Faux documents", type = "Délit", prix = 1000 },
    { code = "20007", label = "Port d’arme prohibé", type = "Délit", prix = 900 },
    { code = "20008", label = "Recel de biens volés", type = "Délit", prix = 800 },
    { code = "20009", label = "Violences légères", type = "Délit", prix = 450 },
    { code = "20010", label = "Menace de mort", type = "Délit", prix = 1000 },

    { code = "30001", label = "Non-respect du feu rouge", type = "Contravention", prix = 135 },
    { code = "30002", label = "Non-respect du stop", type = "Contravention", prix = 135 },
    { code = "30003", label = "Usage du téléphone au volant", type = "Contravention", prix = 135 },
    { code = "30004", label = "Non port de la ceinture", type = "Contravention", prix = 135 },
    { code = "30005", label = "Stationnement gênant", type = "Contravention", prix = 35 },
    { code = "30006", label = "Stationnement dangereux", type = "Contravention", prix = 135 },
    { code = "30007", label = "Stationnement sur place handicapé", type = "Contravention", prix = 150 },
    { code = "30008", label = "Défaut de contrôle technique", type = "Contravention", prix = 135 },
    { code = "30009", label = "Plaques non conformes", type = "Contravention", prix = 90 },
    { code = "30010", label = "Feux ou clignotants défectueux", type = "Contravention", prix = 68 },
    { code = "30011", label = "Absence de papiers du véhicule", type = "Contravention", prix = 11 },
    { code = "30012", label = "Excès de vitesse < 20 km/h", type = "Contravention", prix = 68 },
    { code = "30013", label = "Excès de vitesse 20 à 30 km/h", type = "Contravention", prix = 135 },
    { code = "30014", label = "Excès de vitesse 30 à 40 km/h", type = "Contravention", prix = 135 },
    { code = "30015", label = "Exécution d'un demi-tour interdit", type = "Contravention", prix = 135 },
    { code = "30016", label = "Circulation sur voie de bus", type = "Contravention", prix = 135 },
    { code = "30017", label = "Non-respect d’une ligne continue", type = "Contravention", prix = 135 },
    { code = "30018", label = "Absence de clignotants lors d’une manœuvre", type = "Contravention", prix = 35 },
    { code = "30019", label = "Nuisances sonores (échappement)", type = "Contravention", prix = 135 },
    { code = "30020", label = "Conduite sans éclairage de nuit", type = "Contravention", prix = 135 },

    { code = "40001", label = "Tapage nocturne", type = "Contravention", prix = 68 },
    { code = "40002", label = "Consommation de stupéfiants", type = "Délit", prix = 200 },
    { code = "40003", label = "Intrusion dans une propriété privée", type = "Contravention", prix = 135 },
    { code = "40004", label = "Dégradations mineures", type = "Contravention", prix = 150 },
    { code = "40005", label = "Jet de projectile sur véhicule", type = "Délit", prix = 500 },
}

do
    local labels = {}
    for _, n in ipairs(Config.Natinf) do labels[#labels + 1] = n.label end
    labels[#labels + 1] = 'Autre'
    Config.Tablette.plaintes.infractions = labels
end


Config.Alertes = {
    enabled = true,
    blipSeconds = 90,
    cooldown = 20,

    -- urgent = true : priorité haute (rouge), false : priorité moyenne (orange)
    types = {
        carjacking     = { label = 'Carjacking',      to = { 'police' },            auto = true, cooldown = 0,   time = 120, color = 47, sprite = 225, urgent = false },
        vol_vehicule   = { label = 'Vol de véhicule', to = { 'police' },            auto = true, cooldown = 0,   time = 120, color = 47, sprite = 225, urgent = false },
        explosion      = { label = 'Explosion',       to = { 'police', 'secours' }, auto = true, serverCooldown = 10, time = 180, color = 17, sprite = 436, urgent = false },
        coups_de_feu   = { label = 'Coups de feu',    to = { 'police' }, auto = true, cooldown = 60,  time = 300, color = 1,  sprite = 110, urgent = true },
        personne_armee = { label = 'Individu armé',   to = { 'police' },            auto = true, cooldown = 120, time = 120, color = 47, sprite = 110, urgent = false },
    },

    auto = {
        enabled = true,
        requireWitness = true,
        maxDistance = 100.0,
    },
    ignoredWeaponGroups = { 'DIGISCANNER', 'FIREEXTINGUISHER', 'HACKINGDEVICE', 'METALDETECTOR', 'NIGHTVISION',
        'PARACHUTE', 'PETROLCAN', 'STUNGUN', 'TRANQILIZER', 'UNARMED', 'UNKNOWN' },
    ignoredExplosions = { 11, 12, 13, 14, 18, 19, 20, 21, 22, 23, 24, 25, 38, 39, 77 },
    keys = { gps = 'G', ignorer = 'O', precedent = 'UP', suivant = 'DOWN' },
    agentDown = false,
}
