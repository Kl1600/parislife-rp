Config = {}

Config.Notifications = {
    enabled = true,
    type = 'inform',
    cooldown = {
        enabled = true,
        duration = 30000,
    },
}

Config.Logging = {
    displayName = 'Smart Fires',
    colour = 31487,
    title = 'New Log',
    icon = 'https://i.imgur.com/n3n7JNW.png',
    footerIcon = 'https://i.imgur.com/n3n7JNW.png',
    dateFormat = '%d-%m-%Y %H:%M:%S',
}

Config.SocietyPayments = {
    enabled = true,
    societyName = 'pompier',
    amountPerFire = { 500, 900 },
}

Config.Distances = {
    fireSpawn = 200.0,
    smokeSpawn = 500.0,
    spawnInFront = 4.0,
    extinguish = 10.0,
    minSizeToExtinguish = 0.7,
}

Config.MultiFlame = {
    widthMultiplier = 0.5,
    maxFinalWidth = 50.0,
}

Config.FireDifficulty = 75

Config.AutoRemove = {
    automaticFires = true,
    explosionFires = true,
    manualFires = true,
    timer = 2400,
}

Config.Spread = {
    automaticFires = true,
    manualFires = true,
    explosionFires = true,
    timer = 15,
    distance = 4.0,
}



Config.ExplosionFires = {
    enabled = true,
    defaultSize = 4.0,
    defaultType = 'normal',
    offset = vector3(0.0, 0.0, 0.5),
    customTypes = {
        [3] = { size = 2.0, type = 'normal' },
        [2] = { size = 4.0, type = 'chemical' },
    },
    ignoreTypes = { 0, 13, 39, 2, 20, 21, 22, 43, 47, 48, 49, 50 },
}

Config.Commands = {
    megaFeu = {
        enabled = true,
        name = 'megafeu',
        permission = {
            ace = { enabled = false, node = 'smartfires.startfire' },
            job = { enabled = true, jobs = { 'pompier' } },
            permission = { enabled = false, perms = { 'admin' } },
        },
    },
    startFire = {
        enabled = true,
        name = 'startfire',
        cooldown = { enabled = false, duration = 60000 },
        multipleFlames = true,
        permission = {
            ace = { enabled = false, node = 'smartfires.startfire' },
            job = { enabled = true, jobs = { 'pompier' } },
            permission = { enabled = false, perms = { 'admin' } },
        },
    },
    stopFire = {
        enabled = true,
        name = 'stopfire',
        maxNearestDistance = 150.0,
        maxRadius = 150.0,
        permission = {
            ace = { enabled = false, node = 'smartfires.stopfire' },
            job = { enabled = true, jobs = { 'pompier' } },
            permission = { enabled = false, perms = { 'admin' } },
        },
    },
    stopAllFires = {
        enabled = true,
        name = 'stopallfires',
        permission = {
            ace = { enabled = false, node = 'smartfires.stopallfires' },
            job = { enabled = true, jobs = { 'pompier' } },
            permission = { enabled = false, perms = { 'god' } },
        },
    },
    startSmoke = {
        enabled = true,
        name = 'startsmoke',
        permission = {
            ace = { enabled = false, node = 'smartfires.startsmoke' },
            job = { enabled = true, jobs = { 'pompier' } },
            permission = { enabled = false, perms = { 'god' } },
        },
    },
    stopSmoke = {
        enabled = true,
        name = 'stopsmoke',
        maxNearestDistance = 150.0,
        maxRadius = 150.0,
        permission = {
            ace = { enabled = false, node = 'smartfires.stopsmoke' },
            job = { enabled = true, jobs = { 'pompier' } },
            permission = { enabled = false, perms = { 'god' } },
        },
    },
    stopAllSmoke = {
        enabled = true,
        name = 'stopallsmoke',
        permission = {
            ace = { enabled = false, node = 'smartfires.stopallsmoke' },
            job = { enabled = true, jobs = { 'pompier' } },
            permission = { enabled = false, perms = { 'god' } },
        },
    },
}

Config.AutomaticFires = {
    enabled = true,
    enabledOnStart = true,
    minimumPlayers = 2,
    playersPerFire = 2,
    frequency = { min = 2700, max = 2700 },

    clockOnSystem = {
        enabled = false,
        clockOnCommand = { enabled = false, name = 'clockfireon' },
        clockOffCommand = { enabled = false, name = 'clockfireoff' },
    },

    qualifyingJobs = { 'pompier' },

    fireTypesToSpawn = {
        { type = 'normal',     chance = 0.6 },
        { type = 'chemical',   chance = 0.6 },
        { type = 'normal2',    chance = 0.6 },
        { type = 'normal3',    chance = 0.6 },
        { type = 'bonfire',    chance = 0.6 },
    },

    locationCommand = {
        enabled = false,
        name = 'mylocation',
        colour = '~b~',
    },

    areaOfPatrol = {
        enabled = true,
        default = 'city',
        setCommand = {
            enabled = true,
            name = 'setfiresaop',
            permission = {
                ace = { enabled = false, node = 'smartfires.setaop' },
                job = { enabled = true, jobs = { 'pompier' } },
                permission = { enabled = false, perms = { 'god' } },
            },
        },
        toggleAllCommand = {
            enabled = true,
            name = 'togglefiresaop',
            permission = {
                ace = { enabled = false, node = 'smartfires.toggleaop' },
                job = { enabled = true, jobs = { 'pompier' } },
                permission = { enabled = false, perms = { 'god' } },
            },
        },
    },

    toggleCommand = {
        enabled = true,
        name = 'toggleautofires',
        permission = {
            ace = { enabled = false, node = 'smartfires.toggleauto' },
            job = { enabled = true, jobs = { 'pompier' } },
            permission = { enabled = false, perms = { 'god' } },
        },
    },

    triggerCommand = {
        enabled = true,
        name = 'triggerautofire',
        permission = {
            ace = { enabled = false, node = 'smartfires.triggerauto' },
            job = { enabled = true, jobs = { 'pompier' } },
            permission = { enabled = false, perms = { 'god' } },
        },
    },
}

Config.Alerts = {
    automaticFires = true,
    manualFires = true,
    explosionFires = false,

    inGame = {
        notification = false,
        sound = {
            enabled = true,
            name = 'CONFIRM_BEEP',
            set = 'HUD_MINI_GAME_SOUNDSET',
        },
    },

    blips = {
        enabled = true,
        sprite = 436,
        colour = 49,
        scale = 1.0,
        shortRange = false,
        route = false,
        routeColour = 49,
    },
}
