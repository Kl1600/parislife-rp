Config = {
    Debug = true,
    Framework = {
        type = 1, --[ 1 = ESX, 2 = QBCORE ]
        object = 'esx:getSharedObject', -- framework shared object event  [ ESX = 'esx:getSharedObject' / QBCore = 'QBCore:GetObject' ]
        resourceName = 'es_extended' -- framework resource name  [ ESX = 'es_extended' / QBCore = 'qb-core' ]
    },

    Distance = 40, -- distance to spawn machine

    Marker = {
        type = 1,
        size = vec3(0.7, 0.7, 0.7),
        color = { r = 0, g = 0, b = 240, a = 200 },
        distance = 10.0
    },

    QTarget = false,
    BTTarget = false,
    QBTarget = false,

    Controls = {
        START_GAME = 38,
        CHECK_SCORES = 23
    },

    String = {
        START_GAME = 'Appuyez sur ~INPUT_PICKUP~ pour jouer à Axe of Fury.\nAppuyez sur ~INPUT_ENTER~ pour consulter les scores.',
        POWER_UP = 'Appuyez de manière répétée sur ~INPUT_CELLPHONE_SELECT~ pour augmenter la puissance du swing.',
        HIT = 'Appuyez sur ~INPUT_CELLPHONE_SELECT~ lorsque la barre de puissance descend dans la zone rouge mise en évidence pour multiplier votre swing.',
        BUSY_MACHINE = 'Cette machine est occupée par quelqu’un.',
        NEW_RECORD = 'Vous avez établi un nouveau record %s !'
    }
}

ZONES = {
    {
        coords = vec3(-310.791504, -880.111145, 30.990605 -0.9),
        heading = -12.70
    },
}

PROPS = {
    MACHINE = 'sum_prop_arcade_strength_01a',
    HAMMER = 'sum_prop_arcade_strength_ham_01a',
    STRENGTH_BAR = 'sum_prop_arcade_str_bar_01a',
    LIGHT_ON = 'sum_prop_arcade_str_lighton',
    LIGHT_OFF = 'sum_prop_arcade_str_lightoff'
}

if Config.QTarget then
	Config.TargetResourceName = 'qtarget'
end
if Config.BTTarget then
	Config.TargetResourceName = 'bt-target'
end
if Config.QBTarget then
	Config.TargetResourceName = 'qb-target'
end