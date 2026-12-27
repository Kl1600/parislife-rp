local _ENV = PRLF2_Env('props') -- PRLF_Core2 : environnement isolé (PRLF_Props)
Config = {}

-- Mod�les autoris�s (�vite que les joueurs posent n'importe quoi)


Config.AutoCleanup = true
Config.AutoCleanupMinutes = 60 -- 60 = chaque heure

Config.AllowedModels = {
  ['prop_dumpster_01a'] = true,
}

Config.DefaultModel = 'prop_dumpster_01a'

-- Qui peut supprimer ?
-- 'owner' = seulement celui qui a pos�
-- 'anyone' = tout le monde
Config.PickupPolicy = 'owner'

-- Permission : si tu veux limiter aux admins avec ACE:
-- ex: add_ace group.admin trashprops.place allow
Config.RequireAce = false
Config.AcePermission = 'trashprops.place'

Config.PlacePoints = {
    {
        coords = vec3(823.252747, -270.972046, 65.852226),
        radius = 2.0,
        model = 'prop_dumpster_01a'
    },
    {
        coords = vec3(-1079.192749, -1644.446167, 4.501871),
        radius = 2.0,
        model = 'prop_dumpster_01a'
    },
    {
        coords = vec3(-249.443207, -1575.007202, 35.991394),
        radius = 2.0,
        model = 'prop_dumpster_01a'
    },
    {
        coords = vec3(119.091454, -1944.225098, 20.709578),
        radius = 2.0,
        model = 'prop_dumpster_01a'
    },
    {
        coords = vec3(-2382.929443, 163.992661, 176.613785),
        radius = 2.0,
        model = 'prop_dumpster_01a'
    },
    {
        coords = vec3(-1599.073120, -874.324402, 10.014344),
        radius = 2.0,
        model = 'prop_dumpster_01a'
    },
    {
        coords = vec3(-809.258484, -746.026123, 20.879078),
        radius = 2.0,
        model = 'prop_dumpster_01a'
    },
    {
        coords = vec3(830.107849, -2385.241211, 23.536192),
        radius = 2.0,
        model = 'prop_dumpster_01a'
    },
    {
        coords = vec3(1360.076660, 6565.154785, 17.266573),
        radius = 2.0,
        model = 'prop_dumpster_01a'
    }
}

Config.RemoveJobs = {
    police = true,
    municipale = true,
    gn = true
}

Config.MaxPropsPerPlayer = 3

PRLF2_Done('props') -- PRLF_Core2 : fichier chargé jusqu'au bout
