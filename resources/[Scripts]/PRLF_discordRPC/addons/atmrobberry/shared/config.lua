Core.RegisterAddon("atmrobbery", "shared")

AtmRobbery = {
    EnableHacking = true,
    HackingItem = 'telhack',

    AtmModels = { 'prop_fleeca_atm', 'prop_atm_01', 'prop_atm_02', 'prop_atm_03' },

    Hacking = {
        InitialHackDuration = 2000,
        AutoHackDuration = 10000, -- durée minimum du piratage au distributeur (ms)
        FingerprintLevels = 2,    -- nombre d'empreintes du jeu utk_fingerprint (1 à 4)
        FingerprintSpeed = 180,   -- vitesse du curseur automatique (ms par case, plus petit = plus rapide)
        LootAtmDuration = 40000,
        MinReward = 1500,
        MaxReward = 3400
    },

    CooldownTimer = 90,
    PlayerCooldownMinutes = 120, -- un joueur attend 2 h avant de braquer N'IMPORTE QUEL autre DAB
    AtmCooldownMinutes = 5,     -- un même DAB ne peut pas être rebraqué (par personne) pendant 5 min

    Reward = {
        cash_prop_value = 1500,
        reward = 1500,
        UseRandomAmounts = true,
    },

    Police = {
        notify = true,
        required = 2,
        Job = { 'police', 'gn' },
    }
}
