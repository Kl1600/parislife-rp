Core.RegisterAddon("lockpick", "shared")

Lockpick = {
    Item = "lockpick",
    Radius = 3.0,

    -- Difficulté du skillcheck (ox_lib)
    SkillCheck = {
        keys = { 'w', 'a', 's', 'd' },
        difficulty = { 'easy', 'easy', 'medium' },
    },

    -- Hotwiring (faire les fils)
    Hotwiring = {
        enabled = true,
        duration = { min = 8000, max = 12000 },
        maxAttempts = 3,
        successChance = 50, -- % chance de réussir à chaque tentative
    },

    -- Alarme véhicule
    Alarm = {
        enabled = true,
        duration = { min = 8000, max = 15000 },
        onLockpickSuccess = true,
        onLockpickFail = false,
        onHotwiring = true,
    },

    -- Animations
    Animations = {
        lockpick = {
            dict = "veh@break_in@0h@p_m_one@",
            anim = "low_force_entry_ds",
            flag = 16,
            blendIn = 3.0,
            blendOut = 3.0,
        },
        hotwiring = {
            dict = "veh@std@ds@base",
            anim = "hotwire",
            flag = 49,
            blendIn = 2.0,
            blendOut = 2.0,
        },
    },

    Dispatch = {
        enabled = true,
        jobs = { 'police', 'gn', 'municipale' },
    },
}
