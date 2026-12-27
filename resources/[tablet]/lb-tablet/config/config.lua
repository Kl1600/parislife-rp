Config = {}
Config.Debug = false -- Set to true to enable debug mode

Config.DatabaseChecker = {}
Config.DatabaseChecker.Enabled = true -- if true, the tablet will check the database for any issues and fix them if possible
Config.DatabaseChecker.AutoFix = true -- if true, the tablet will automatically fix any issues & add new tables if needed

Config.LBPhone = "auto"               -- Set to false if you don't want to link lb-phone to lb-tablet

Config.OpenCommand = "tablet"         -- the command to open the tablet. can be set to false to disable

Config.Logs = {}
Config.Logs.Enabled = true
Config.Logs.Service = "discord" -- fivemanage, discord or ox_lib. if discord, set your webhook in server/apiKeys.lua
Config.Logs.Avatar = false      -- attempt to get the player's avatar for discord logging?
Config.Logs.Dataset = "default" -- fivemanage dataset
Config.Logs.Actions = {
    TakePhoto = true,
    Police = true,
    Ambulance = true,
    Dispatch = true
}

--[[ FRAMEWORK OPTIONS ]] --
Config.Framework = "auto"
--[[
    Supported frameworks:
        * esx: es_extended, https://github.com/esx-framework/esx-legacy
        * qb: qb-core, https://github.com/qbcore-framework/qb-core
        * qbox: qbox, https://github.com/Qbox-project/qbx_core
        * standalone: no framework, standalone framework using the registration database by default
]]

Config.BillingScript = "auto" --[[
    Supported options:
        * auto
        * framework
        * vivum
]]

Config.RegistrationApp =
"auto" -- add an app that lets players create their own characters, vehicles etc? useful for standalone servers

Config.HousingScript = "auto"
Config.JailScript = "ryze_scripts"
--[[
    Supported jail scripts:
        * auto: automatically detect the jail script (recommended)
        * qalle: esx-qalle-jail https://github.com/qalle-git/esx-qalle-jail
        * esx: esx_jail https://github.com/esx-community/esx_jail
        * pickle: pickle_prisons https://github.com/PickleModifications/pickle_prisons
        * qb: qb-prison https://github.com/qbcore-framework/qb-prison
        * xt: xt-prison
        * qbox: qbx_prison
        * rcore: rcore_prison
]]

Config.Genders = "auto"
-- Config.Genders = {
--     {
--         label = "Male",
--         value = "m"
--     },
--     {
--         label = "Female",
--         value = "f"
--     }
-- }

Config.Item = {}
Config.Item.Require = false        -- require a tablet item to use the tablet
Config.Item.Name = "tablet"        -- name of the tablet item
Config.Item.Inventory = "auto"
Config.RequireItemDutyBlips = true -- require a tablet item to be shown on duty blips?
Config.DutyBlipOptions = {
    Show = true,                   -- show blips for players on duty on the in-game map?
    Category = 7,
    Sprite = 1,
    Color = 0,
    FriendIndicator = true,
    Outline = false,
    OutlineColour = { 93, 182, 229 },
    Scale = 0.9,
    ShortRange = true,
    ShowHeading = true,
    Name = "{name} - {callsign}",
    VehicleTypes = {
        car = 56,
        bike = 226,
        heli = 64,
        boat = 455,
        plane = 423,
    }
}

Config.AutoCreateEmail = false
Config.EmailDomain = "parislife.com"
Config.DobFormat = "auto" -- default for qb-core

--[[ LANGUAGE OPTIONS ]]  --
Config.DefaultLocale = "fr"
Config.DateLocale =
"fr-FR"                    -- https://developer.mozilla.org/en-US/docs/Web/JavaScript/Reference/Global_Objects/Intl/DateTimeFormat/DateTimeFormat
Config.DateFormat = "auto" -- auto: use the date format from the locale, or set a custom format (e.g. "DDDD, MMMM DD")
Config.CurrencyFormat = "€%s"

--[[ VOICE OPTIONS ]]                              --
Config.Voice = {}
Config.Voice.RecordNearby = true                   -- Should video & audio recording include nearby players?

--[[ ENTITY OPTIONS ]]                             --
Config.TabletModel =
`lb_tablet_prop`                                   -- the prop of the tablet, if you want to use a custom tablet model, you can change this here
Config.TabletRotation = vector3(0.0, 180.0, 0.0)   -- the rotation of the tablet when attached to a player
Config.TabletOffset = vector3(0.05, -0.005, -0.04) -- the offset of the tablet when attached to a player
Config.ServerSideSpawn = false                     -- should the tablet entity be spawned on the server?

--[[ MISC OPTIONS ]]                               --
Config.KeepInput = true                            -- keep input when nui is focused (meaning you can walk around etc)
Config.DisableFocusTalking = true                  -- disable the focus key (default ALT) when talking in-game? Potentially fixes issues with PTT getting stuck (open mic)
Config.SyncFlashlight = true                       -- should flashlight be synced between players?
Config.AutoDeleteNotifications = true              -- true = delete 1 week old notifications, false = keep all notifications. you can also set to a number (in hours) to delete after that time
Config.FadeOutsideTablet = true                    -- should the tablet fade when the cursor is outside of the tablet?
Config.EvidenceStash = true                        -- allow players to store evidence for cases in the tablet?
Config.DutyBlipInterval = 5000                     -- how often should duty blips update? in milliseconds

Config.RequireDutyMDT = true                       -- require being on duty to be able to use work apps?

Config.LiveEdit = {}
Config.LiveEdit.Enabled = true
Config.LiveEdit.UpdateInterval = 250  -- how often (in ms) to update the live edit state?

--[[ DISPATCH OPTIONS ]]              --
Config.RequireDutyDispatch = true     -- require being on duty to see dispatch notifications?

Config.DispatchEnabled = true         -- enable dispatch?
Config.DispatchVisible = true         -- should the dispatch be visible? If false, you will only see dispatch in the MDT apps
Config.DispatchPosition = "left"     -- position of the dispatch notifications (left / right)
Config.DispatchCompatibility = true   -- add dispatch exports & events from other dispatch/mdt scripts? (note: this may not work with all scripts, we strongly recommend using the lb-tablet exports directly)
Config.AllowClientDispatch = true     -- add client-sided exports for dispatch? (note: this allows modders to trigger dispatches, but may be needed for some scripts)
Config.ShowDispatchWithoutItem = true -- show dispatch even if the player doesn't have a tablet item?
Config.DispatchUpdateZIndex = true    -- set the z-index to 99 when a dispatch comes in? this makes the dispatch appear over other UIs.
Config.HideDispatchWhenDead = true
Config.DispatchBlip = {
    Enabled = true,                 -- allow creating blips for dispatches
    Default = {
        Enabled = true,             -- automatically create a blip for dispatches if one has not been provided?
        Sprite = 161,               -- https://docs.fivem.net/docs/game-references/blips/#blips
        Color = 1,                  -- https://docs.fivem.net/docs/game-references/blips/#blip-colors
        Size = 1.5,
        ShortRange = false,         -- show blip only when close to it?
        Label = "{dispatch_title}", -- Available placeholders: {dispatch_title}, {id}, {priority}
    }
}

Config.BaseDispatch = {}
Config.BaseDispatch.Enabled = true        -- enable the base dispatch system? calls for e.g. hijacking, shooting, etc
Config.BaseDispatch.Debug = false         -- draw a line to the witness?
Config.BaseDispatch.RequireWitness = true -- require a witness (NPC) to trigger dispatch?
Config.BaseDispatch.RequireLos = true     -- require line of sight from the witness to the player to trigger dispatch?
Config.BaseDispatch.MaxDistance = 100     -- maximum distance from the player to the witness to trigger dispatch
Config.BaseDispatch.CallPolice = true     -- should a nearby NPC call the police when a dispatch is triggered?
Config.BaseDispatch.Chance = 100          -- chance of a dispatch being triggered (0-100)
Config.BaseDispatch.IgnorePolice = true   -- don't add dispatches if a police caused them?
Config.BaseDispatch.Actions = {
    --[[
        To disable an action, set it to false.
        Options:
            - police: boolean -- should the police be notified?
            - ambulance: boolean -- should the ambulance be notified?
            - chance: number -- chance of the action being triggered (0-100)
            - cooldown: number -- how often this action can be triggered by each player
            - serverCooldown: number -- how often this action can be triggered (server-wide cooldown)
            - dispatch
                - priority: "low" | "medium" | "high"
                - time: number -- how long the dispatch should be visible (in seconds)
                - sound: string
    ]]
    CarJacking = {
        police = true,
        ambulance = false,
        cooldown = 0,
        serverCooldown = 0,
        dispatch = {
            priority = "medium",
            time = 120,
        },
    },
    VehicleTheft = {
        police = true,
        ambulance = false,
        cooldown = 0,
        serverCooldown = 0,
        dispatch = {
            priority = "medium",
            time = 120,
        },
    },
    Explosion = {
        police = true,
        ambulance = true,
        serverCooldown = 10,
        ignoredExplosions = { -- https://docs.fivem.net/natives/?_0xE3AD2BDBAEE269AC
            11, 12, 13, 14, 18, 19, 20, 21, 22, 23, 24, 25, 38, 39, 77,
        },
        dispatch = {
            priority = "medium",
            time = 180,
        },
    },
    Gunshot = {
        police = true,
        ambulance = true,
        cooldown = 60,
        serverCooldown = 0,
        ignoredWeaponGroups = { -- https://docs.fivem.net/natives/?_0xC3287EE3050FB74C
            "DIGISCANNER",
            "FIREEXTINGUISHER",
            "HACKINGDEVICE",
            "METALDETECTOR",
            "NIGHTVISION",
            "PARACHUTE",
            "PETROLCAN",
            "STUNGUN",
            "TRANQILIZER",
            "UNARMED",
            "UNKNOWN"
        },
        dispatch = {
            priority = "high",
            time = 300,
        },
    },
    Armed = {
        police = true,
        ambulance = false,
        cooldown = 120,
        serverCooldown = 0,
        ignoredWeaponGroups = { -- https://docs.fivem.net/natives/?_0xC3287EE3050FB74C
            "DIGISCANNER",
            "FIREEXTINGUISHER",
            "HACKINGDEVICE",
            "METALDETECTOR",
            "NIGHTVISION",
            "PARACHUTE",
            "PETROLCAN",
            "STUNGUN",
            "TRANQILIZER",
            "UNARMED",
            "UNKNOWN"
        },
        dispatch = {
            priority = "medium",
            time = 120,
        },
    },
}

Config.RealTime = true              -- if true, the time will use real life time depending on where the user lives, if false, the time will be the ingame time.
Config.CustomTime = false           -- NOTE: set Config.RealTime to false if using this. you can set this to a function that returns custom time, as a table: { hour = 0-23, minute = 0-59 }

Config.FrameColor = "#39334d"       -- This is the color of the tablet frame. Default (#39334d) is purple.
Config.AllowFrameColorChange = true -- Allow players to change the color of their tablet frame?

Config.AllowExternal = {            -- allow people to upload external images? (note: this means they can upload nsfw/gore etc)
    Police = true,
    Ambulance = true,
    Registration = true,
    Gallery = true,
    Mail = false,
    Other = false,
}

-- Blacklisted domains for external images. You will not be able to upload from these domains.
Config.ExternalBlacklistedDomains = {
    "imgur.com",
    "discord.com",
    "discordapp.com",
}

-- Whitelisted domains for external images. If this is not empty/nil/false, you will only be able to upload images from these domains.
Config.ExternalWhitelistedDomains = {
    -- "fivemanage.com",
    -- "fmfile.com",
}

-- Set to false/empty to disable
Config.UploadWhitelistedDomains = { -- domains that are allowed to upload images to the phone (prevent using devtools to upload images)
    "fivemanage.com",
    "fmfile.com",
    "cfx.re" -- lb-upload
}

Config.ShowLocationsInDispatch = true -- show locations in the police & ambulance dispatches?
Config.Locations = {                  -- Locations that'll appear in the maps app
    {
        position = vector2(428.9, -984.5),
        name = "LSPD",
        description = "Los Santos Police Department",
        icon = "https://cdn-icons-png.flaticon.com/512/7211/7211100.png",
    },
    {
        position = vector2(304.2, -587.0),
        name = "Pillbox",
        description = "Pillbox Medical Hospital",
        icon = "https://cdn-icons-png.flaticon.com/128/1032/1032989.png",
    },
}

Config.Locales = { -- If your desired language isn't here, you may contribute at https://github.com/lbphone/lb-tablet-locales
    {
        locale = "en",
        name = "English"
    },
    {
        locale = 'fr',
        name = 'Français'
    },
    {
        locale = 'sv',
        name = 'Svenska'
    },
    {
        locale = "de",
        name = "Deutsch"
    },
    {
        locale = "es",
        name = "Español"
    },
    {
        locale = "pt-br",
        name = "Português (Brasil)"
    },
    {
        locale = "ba",
        name = "Bosanski"
    },
    {
        locale = "nl",
        name = "Nederlands"
    },
    {
        locale = "ar",
        name = "العربية"
    },
    {
        locale = "cs",
        name = "Čeština"
    },
    {
        locale = "tr",
        name = "Türkçe"
    },
    {
        locale = "ro",
        name = "Romana"
    },
    {
        locale = "ua",
        name = "Українська"
    },
    {
        locale = "cn",
        name = "简体中文"
    },
    {
        locale = "no",
        name = "Norsk",
    }
}

-- See https://docs.lbscripts.com/tablet/script-integration/custom-apps/
-- Required fields:
--  identifier: The identifier of the app (string)
--  name: The name of the app (string)
-- Optional fields:
--  description: The description of the app (string)
--  icon: The icon of the app (string)
--  price: The price of the app (number)
--  images: An array of images for the app (string[])
--  developer: The developer of the app (string)
--  size: The size of the app, in kB (number)
--  ui: The URL of the app (string)
--  defaultApp: Whether the app is a default app (boolean)
-- Actions:
--  onInstall: A function that is called when the app is installed
--  onOpen: A function that is called when the app is opened
--  onClose: A function that is called when the app is closed
--  onUninstall: A function that is called when the app is uninstalled
Config.CustomApps = {}

--[[ SERVICES APP OPTIONS ]]               --
Config.Services = {}
Config.Services.MessageOffline = true      -- if true, players can message companies even if no one in the company is online
Config.Services.SeeEmployees =
"everyone"                                 -- who should be able to see employees? they will see name, online status & phone number. options are: "everyone", "employees" or "none"
Config.Services.DeleteConversations = true -- allow employees to delete conversations?

Config.Services.Management = {
    Enabled = true, -- if true, employees & the boss can manage the companyW
    Duty = true,    -- if true, employees can go on/off duty

    -- Boss actions
    Deposit = true,  -- if true, the boss can deposit money into the company
    Withdraw = true, -- if true, the boss can withdraw money from the company
    Hire = true,     -- if true, the boss can hire employees
    Fire = true,     -- if true, the boss can fire employees
    Promote = true,  -- if true, the boss can promote employees
}

Config.Services.Companies = { -- the companies that are shown in the app
    {
        job = "police",
        name = "Police",
        icon = "https://si.france-optique.com/img/produits/5077/police-40-edition-limitee-couv.jpg",
        canCall = true,         -- if true, players can call the company
        canMessage = true,      -- if true, players can message the company
        bossRanks = { "boss" }, -- ranks that can manage the company
        location = {
            name = "Police",
            coords = {
                x = 428.9,
                y = -984.5,
            }
        }
        -- customIcon = "IoShield", -- if you want to use a custom icon for the company, set it here: https://react-icons.github.io/react-icons/icons?name=io5
        -- onCustomIconClick = function()
        --    print("Clicked")
        -- end
    },
    {
        job = "municipale",
        name = "Brigade Municipale",
        icon = "https://www.habimat-shop.com/986-large_default/ecusson-plastique-chef-de-service-en-relief.jpg",
        canCall = true,         -- if true, players can call the company
        canMessage = true,      -- if true, players can message the company
        bossRanks = { "boss" }, -- ranks that can manage the company
        location = {
            name = "Brigade Municipale",
            coords = {
                x = 428.9,
                y = -984.5,
            }
        }
        -- customIcon = "IoShield", -- if you want to use a custom icon for the company, set it here: https://react-icons.github.io/react-icons/icons?name=io5
        -- onCustomIconClick = function()
        --    print("Clicked")
        -- end
    },
    {
        job = "gn",
        name = "Gendarmerie",
        icon = "https://images.cdn-files-a.com/uploads/8971454/2000_65ec8188a4e1a.png",
        canCall = true,         -- if true, players can call the company
        canMessage = true,      -- if true, players can message the company
        bossRanks = { "boss" }, -- ranks that can manage the company
        location = {
            name = "Gendarmerie",
            coords = {
                x = 428.9,
                y = -984.5,
            }
        }
        -- customIcon = "IoShield", -- if you want to use a custom icon for the company, set it here: https://react-icons.github.io/react-icons/icons?name=io5
        -- onCustomIconClick = function()
        --    print("Clicked")
        -- end
    },
    {
        job = "douane",
        name = "Douane",
        icon = "https://cdn-icons-png.flaticon.com/512/2761/2761020.png",
        canCall = true,         -- if true, players can call the company
        canMessage = true,      -- if true, players can message the company
        bossRanks = { "boss" }, -- ranks that can manage the company
        location = {
            name = "Douane",
            coords = {
                x = 428.9,
                y = -984.5,
            }
        }
        -- customIcon = "IoShield", -- if you want to use a custom icon for the company, set it here: https://react-icons.github.io/react-icons/icons?name=io5
        -- onCustomIconClick = function()
        --    print("Clicked")
        -- end
    },
    {
        job = "ambulance",
        name = "Hopital CHU",
        icon =
        "https://e7.pngegg.com/pngimages/276/721/png-clipart-blue-and-white-snake-on-pole-logo-star-of-life-emergency-medical-technician-emergency-medical-services-decal-paramedic-ambulance-angle-text.png",
        canCall = true,         -- if true, players can call the company
        canMessage = true,      -- if true, players can message the company
        bossRanks = { "boss" }, -- ranks that can manage the company
        location = {
            name = "Hopital CHU",
            coords = {
                x = 304.2,
                y = -587.0
            }
        }
    },
    {
        job = "pompier",
        name = "Sapeurs-Pompiers",
        icon =
        "https://upload.wikimedia.org/wikipedia/fr/thumb/6/64/Logo_Brigade_de_sapeurs-pompiers_de_Paris.svg/1232px-Logo_Brigade_de_sapeurs-pompiers_de_Paris.svg.png",
        canCall = true,         -- if true, players can call the company
        canMessage = true,      -- if true, players can message the company
        bossRanks = { "boss" }, -- ranks that can manage the company
        location = {
            name = "BSPP",
            coords = {
                x = 304.2,
                y = -587.0
            }
        }
    },
    {
        job = "pariscustom",
        name = "Paris Custom",
        icon =
        "https://media.istockphoto.com/id/1036660952/vector/auto-service-sign-car-repair-logo-eps.jpg?s=612x612&w=0&k=20&c=YGPt3hie_G2IvanKJcLCTy8oNqP_KAkebHfynjx8QnE=",
        canCall = true,         -- if true, players can call the company
        canMessage = true,      -- if true, players can message the company
        bossRanks = { "boss" }, -- ranks that can manage the company
        location = {
            name = "Paris Custom, l'expert en véhicules.",
            coords = {
                x = -336.6,
                y = -134.3
            }
        }
    },
    {
        job = "realestateagent",
        name = "Agent Immobilière",
        icon = "https://t4.ftcdn.net/jpg/00/37/61/51/360_F_37615197_t8EdUbMQpKrWvWkVWMqiWSKpwyDuxalg.jpg",
        canCall = true,                   -- if true, players can call the company
        canMessage = true,                -- if true, players can message the company
        bossRanks = { "boss", "worker" }, -- ranks that can manage the company
        location = {
            name = "Agence Immobilière",
            coords = {
                x = -336.6,
                y = -134.3
            }
        }
    },
    {
        job = "kebab",
        name = "Le Délice Kebab",
        icon = "https://img.freepik.com/vecteurs-premium/illustration-vectorielle-logo-kebab_518759-211.jpg",
        canCall = true,                   -- if true, players can call the company
        canMessage = true,                -- if true, players can message the company
        bossRanks = { "boss", "worker" }, -- ranks that can manage the company
        location = {
            name = "Kebab",
            coords = {
                x = -336.6,
                y = -134.3
            }
        }
    },
    {
        job = "burgershot",
        name = "Burger Shot",
        icon = "https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcQ6NVYn8l76-71bLdOU-NZY2XK_K2Je73cWQA&s",
        canCall = true,                   -- if true, players can call the company
        canMessage = true,                -- if true, players can message the company
        bossRanks = { "boss", "worker" }, -- ranks that can manage the company
        location = {
            name = "BurgerShot",
            coords = {
                x = -336.6,
                y = -134.3
            }
        }
    },
    {
        job = "ltdnord",
        name = "LTD Nord 24/7",
        icon = "https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcRDvWj6xYcMSefSJtL2oLoODLa4Q_dNGmGLpwCw1o5VVA&s",
        canCall = true,                   -- if true, players can call the company
        canMessage = true,                -- if true, players can message the company
        bossRanks = { "boss", "worker" }, -- ranks that can manage the company
        location = {
            name = "LTD Nord, tout types de produits.",
            coords = {
                x = -336.6,
                y = -134.3
            }
        }
    },
    {
        job = "ltd",
        name = "LTD Centre 24/7",
        icon = "https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcRDvWj6xYcMSefSJtL2oLoODLa4Q_dNGmGLpwCw1o5VVA&s",
        canCall = true,                   -- if true, players can call the company
        canMessage = true,                -- if true, players can message the company
        bossRanks = { "boss", "worker" }, -- ranks that can manage the company
        location = {
            name = "LTD Centre, tout types de produits.",
            coords = {
                x = -336.6,
                y = -134.3
            }
        }
    },
    {
        job = "ltdsud",
        name = "LTD Sud 24/7",
        icon = "https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcRDvWj6xYcMSefSJtL2oLoODLa4Q_dNGmGLpwCw1o5VVA&s",
        canCall = true,                   -- if true, players can call the company
        canMessage = true,                -- if true, players can message the company
        bossRanks = { "boss", "worker" }, -- ranks that can manage the company
        location = {
            name = "LTD Sud, tout types de produits.",
            coords = {
                x = -336.6,
                y = -134.3
            }
        }
    },
    {
        job = "parismeca",
        name = "Paris Méca",
        icon =
        "https://media.istockphoto.com/id/1036660952/vector/auto-service-sign-car-repair-logo-eps.jpg?s=612x612&w=0&k=20&c=YGPt3hie_G2IvanKJcLCTy8oNqP_KAkebHfynjx8QnE=",
        canCall = true,                   -- if true, players can call the company
        canMessage = true,                -- if true, players can message the company
        bossRanks = { "boss", "worker" }, -- ranks that can manage the company
        location = {
            name = "Paris Méca et bien plus !",
            coords = {
                x = -336.6,
                y = -134.3
            }
        }
    },
    {
        job = "taxi",
        name = "Taxi",
        icon = "https://img.freepik.com/vecteurs-libre/cadre-taxi-cercle-damier_78370-3172.jpg",
        canCall = true,         -- if true, players can call the company
        canMessage = true,      -- if true, players can message the company
        bossRanks = { "boss" }, -- ranks that can manage the company
        location = {
            name = "Taxi",
            coords = {
                x = -336.6,
                y = -134.3
            }
        }
    },
    {
        job = "pizza",
        name = "Pizzeria",
        icon = "https://img.freepik.com/vecteurs-premium/pizza-logo-vecteur_25327-119.jpg",
        canCall = true,                   -- if true, players can call the company
        canMessage = true,                -- if true, players can message the company
        bossRanks = { "boss", "worker" }, -- ranks that can manage the company
        location = {
            name = "Pizza, venez déguster nos meilleurs Pizza !",
            coords = {
                x = -336.6,
                y = -134.3
            }
        }
    },
    {
        job = "avocat",
        name = "Cabinet d'Avocat",
        icon = "https://cdn-icons-png.flaticon.com/128/1/1430.png",
        canCall = true,                   -- if true, players can call the company
        canMessage = true,                -- if true, players can message the company
        bossRanks = { "boss", "worker" }, -- ranks that can manage the company
        location = {
            name = "Cabinet d'Avocat.",
            coords = {
                x = -336.6,
                y = -134.3
            }
        }
    },
    {
        job = "gouv",
        name = "Prefecture",
        icon = "https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcRaLmbUbimW1aJsKDLdBG7X2XGDdhAuQx9-Aw&s",
        canCall = true,                   -- if true, players can call the company
        canMessage = true,                -- if true, players can message the company
        bossRanks = { "boss", "worker" }, -- ranks that can manage the company
        location = {
            name = "Prefecture.",
            coords = {
                x = -336.6,
                y = -134.3
            }
        }
    },
    {
        job = "justice",
        name = "Justice",
        icon =
        "https://static.vecteezy.com/ti/vecteur-libre/p1/48307579-justice-logo-justice-echelle-isole-justice-echelle-illustration-dans-noir-et-blanc-vectoriel.jpg",
        canCall = true,                   -- if true, players can call the company
        canMessage = true,                -- if true, players can message the company
        bossRanks = { "boss", "worker" }, -- ranks that can manage the company
        location = {
            name = "Tribunal & Justice.",
            coords = {
                x = -336.6,
                y = -134.3
            }
        }
    },
    {
        job = "cardealer",
        name = "Ay Luxury - Concessionnaire",
        icon =
        "https://cdn.vectorstock.com/i/1000v/53/51/initial-ay-letter-royal-luxury-logo-template-vector-42655351.jpg",
        canCall = true,                   -- if true, players can call the company
        canMessage = true,                -- if true, players can message the company
        bossRanks = { "boss", "worker" }, -- ranks that can manage the company
        location = {
            name = "Concessionnaire.",
            coords = {
                x = -336.6,
                y = -134.3
            }
        }
    },
    {
        job = "gruppe",
        name = "Gruppe6",
        icon = "https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcTpY2Ha7AdOHFgM0k-Chacx-XkTo7ezGIiJgg&s",
        canCall = true,                   -- if true, players can call the company
        canMessage = true,                -- if true, players can message the company
        bossRanks = { "boss", "worker" }, -- ranks that can manage the company
        location = {
            name = "Gruppe6.",
            coords = {
                x = -336.6,
                y = -134.3
            }
        }
    },
    {
        job = "bahama",
        name = "Bahamas",
        icon =
        "https://facebrowser.gta.world/content/uploads/photos/2025/02/fb_f99b94be3a811a88e75daa4d76603f15098a9c5b_cropped.png",
        canCall = true,                   -- if true, players can call the company
        canMessage = true,                -- if true, players can message the company
        bossRanks = { "boss", "worker" }, -- ranks that can manage the company
        location = {
            name = "Bahamas, venez faire la fête !",
            coords = {
                x = -336.6,
                y = -134.3
            }
        }
    },
    {
        job = "paradise",
        name = "Paradise Club",
        icon = "https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcSX238DeLXDLT2kAQpxrw0GW709n_uBmzhTZg&s",
        canCall = true,                   -- if true, players can call the company
        canMessage = true,                -- if true, players can message the company
        bossRanks = { "boss", "worker" }, -- ranks that can manage the company
        location = {
            name = "Paradise Club, venez faire la fête !",
            coords = {
                x = -336.6,
                y = -134.3
            }
        }
    },
    {
        job = "journaliste",
        name = "Le Journal Parisien",
        icon = "https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcTFlPmYX2hz0giy8IH35MUqqtfEcw6i0GTGvg&s",
        canCall = true,                   -- if true, players can call the company
        canMessage = true,                -- if true, players can message the company
        bossRanks = { "boss", "worker" }, -- ranks that can manage the company
        location = {
            name = "Le Journal Parisien, pour vos reportages.",
            coords = {
                x = -336.6,
                y = -134.3
            }
        }
    },
    {
        job = "vigne",
        name = "Vigneron",
        icon = "https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcQSEui6P1TFgFKUBdSyHL_az_TiJko4A0Vvsw&s",
        canCall = true,                   -- if true, players can call the company
        canMessage = true,                -- if true, players can message the company
        bossRanks = { "boss", "worker" }, -- ranks that can manage the company
        location = {
            name = "Vigneron, viens travaillez !",
            coords = {
                x = -336.6,
                y = -134.3
            }
        }
    },
    {
        job = "tabac",
        name = "Tabac Evry",
        icon = "https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcT-GVMqN6HsGvjft0eiYg4zzM8B_5dpdh8B8w&s",
        canCall = true,                   -- if true, players can call the company
        canMessage = true,                -- if true, players can message the company
        bossRanks = { "boss", "worker" }, -- ranks that can manage the company
        location = {
            name = "Entreprise de Farm, Tabac",
            coords = {
                x = -336.6,
                y = -134.3
            }
        }
    },
    {
        job = "fruitik",
        name = "Fruitik Cergy",
        icon = "https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcQEAZHEkwTJi_sIlR3LoX2ATyXqs8grWYxEcw&s",
        canCall = true,                   -- if true, players can call the company
        canMessage = true,                -- if true, players can message the company
        bossRanks = { "boss", "worker" }, -- ranks that can manage the company
        location = {
            name = "Entreprise de Farm, Fruitik.",
            coords = {
                x = -336.6,
                y = -134.3
            }
        }
    },
    {
        job = "metaux",
        name = "Metaux Cergy",
        icon = "https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcQEAZHEkwTJi_sIlR3LoX2ATyXqs8grWYxEcw&s",
        canCall = true,                   -- if true, players can call the company
        canMessage = true,                -- if true, players can message the company
        bossRanks = { "boss", "worker" }, -- ranks that can manage the company
        location = {
            name = "Entreprise de Farm, Metaux.",
            coords = {
                x = -336.6,
                y = -134.3
            }
        }
    },
    {
        job = "unicorn",
        name = "Unicorn",
        icon = "https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcTU1kKYsDg0IIGtw4k5q385xqkgUNb9oOM24g&s",
        canCall = true,                   -- if true, players can call the company
        canMessage = true,                -- if true, players can message the company
        bossRanks = { "boss", "worker" }, -- ranks that can manage the company
        location = {
            name = "Unicorn, venez faire la fête !",
            coords = {
                x = -336.6,
                y = -134.3
            }
        }
    },
}

--[[ POLICE APP OPTIONS ]] --
Config.Police = {}

Config.Police.DutyBlips = true -- show blips for police officers on duty?

Config.Police.Callsign = {}
Config.Police.Callsign.AutoGenerate = true -- should a callsign be automatically generated when a police profile is created? please note that if you enable this after profiles have been created, the callsigns will not be updated
Config.Police.Callsign.Format = "1111111" --[[
    Callsign format:
        * 1: number 0-9
        * A: uppercase letter A-Z
        * a: lowercase letter a-z
        * ^: escape character
]]
Config.Police.Callsign.RequireTemplate = true -- Require users to follow the format of the callsign template?
Config.Police.Callsign.AllowChange = true

Config.Police.Jail = {}
Config.Police.Jail.Refresh = false         -- should jail_time be updated by the tablet script? Set to false if you've fully configured your jail script to work with lb-tablet
Config.Police.Jail.Interval = 60           -- how often (in seconds) to update the jail time
Config.Police.Jail.CanUnjail = "auto"      -- auto: true if supported jail script, otherwise false
Config.Police.Jail.AllowJailJailed = false -- allow police to jail players that are already jailed? (meaning they exist in lbtablet_police_jail)

Config.Police.Charges = {}
Config.Police.Charges.CountMethod =
"stack" -- stack / highest, Should the charges stack or use the highest fine & jail amount?

Config.Police.Triangulation = {}
Config.Police.Triangulation.RequireCall = false   -- require the phone number being triangulated to be in a call?
Config.Police.Triangulation.CellTowerTime = 500   -- how many milliseconds between each cell tower when searching?
Config.Police.Triangulation.SuccessRate = 50      -- how many % that the phone number will be found
Config.Police.Triangulation.RangeMultiplier = 1.0 -- how much to multiply the cell tower range by when searching?

Config.Police.PhoneUnlock = {}
Config.Police.PhoneUnlock.Time = { 120, 240 } -- how many minutes should it take to unlock a phone? This is a range, randomized
Config.Police.PhoneUnlock.Chance = 50         -- how many % that the phone will be unlocked
Config.Police.PhoneUnlock.Attempts = 2        -- how many attempts should the police have to unlock a phone, in total?

Config.Police.Wiretapping = {}
Config.Police.Wiretapping.MinimumCallDuration = 0 -- how many seconds the call must be active before it can be listened to?

Config.Police.Profile = {}
Config.Police.Profile.Fields = {
    dob = true,
    phoneNumber = true,
    gender = true,
    job = true,
    identifier = false,
    fingerprint = true,
}

Config.Police.Profile.Involvement = {
    report = {
        officer = true,
        civilian = true,
        suspect = true
    },
    case = {
        officer = true,
        civilian = true,
        criminal = true
    }
}

-- Here you can add custom fields that will be shown in profiles in the police app.
-- You can either edit the `Queries.Users.FetchProfile` query to return the data, or you can modify the `GetCustomFields` function
Config.Police.Profile.CustomFields = {
    -- {
    --     label = "DNA",
    --     value = "dna"
    -- }
}

Config.Police.Vehicle = {}
Config.Police.Vehicle.Fields = {
    model = true,
    plate = true,
    color = true,
    location = true,
    owner = true,
}

-- Here you can add custom fields that will be shown in vehicles in the police app.
-- You can modify the `GetCustomFields` function to return the data
Config.Police.Vehicle.CustomFields = {
    -- {
    --     label = "Insurance",
    --     value = "insurance"
    -- }
}

Config.Police.AutoRegisterWeapons = {}
Config.Police.AutoRegisterWeapons.Enabled = true         -- automatically register weapons? this required a supported inventory (ox_inventory). Can be modified in server/custom/functions/registerWeapon.lua
Config.Police.AutoRegisterWeapons.AddUnregistered = true -- add unregistered weapons to the database?
Config.Police.AutoRegisterWeapons.IgnoreList = {
    "WEAPON_PETROLCAN"
}

Config.Police.Notifications = {
    NewBulletin = true,
    NewCase = true,
    NewReport = true,
    NewWarrant = true,
    NewChat = true,
    ChatMessage = true,
}

--[[
    Here you can set the offence classes & their color. Please note that you need to set the name of the class in the locales, e.g. in config/locales/en.json
    Available colors:
        grey    - #8e8e93
        blue    - #0a84ff
        green   - #32d74b
        red     - #ff3b30
        orange  - #ff9d0a
        yellow  - #cca250
        pink    - #ff3b30
        purple  - #af52de
        brown   - #a2845e
        navy    - #0a84ff
        cyan    - 5ac8fa
--]]

Config.Police.OffenceClasses = {
    infraction = "cyan",
    misdemeanor = "orange",
    felony = "red"
}

Config.Police.AdminPermissions = {
    logs = {
        view = true
    },
    bulletin = {
        pin = true,
        delete = true
    },
    case = {
        delete = true
    },
    warrant = {
        delete = true
    },
    report = {
        delete = true
    }
}

Config.Police.Permissions = {
    --[[
    ["job"] = {
        permission = {
            create = minimumGrade,
            edit = minimumGrade
        }
    }
    --]]

    -- Police Nationale
    ["police"] = {
        home = { view = 0 },
        dispatch = { view = 0, delete = 3 },
        unit = { view = 0, edit = 0, create = 0, delete = 0 },
        profile = { edit = 3, view = 0 },
        vehicle = { edit = 3, view = 0 },
        property = { edit = 3, view = 0 },
        weapon = { create = 3, delete = 3, edit = 3, view = 0 },
        report = { create = 1, edit = 1, delete = 1, view = 0 },
        case = { create = 1, edit = 1, delete = 1, view = 0, fine = 1 },
        warrant = { create = 1, edit = 1, delete = 1, view = 0 },
        offence = { create = 8, edit = 8, delete = 8, view = 0 },
        employee = { view = 0 },
        chat = { create = 3, edit = 3, kick = 3, invite = 3, view = 0 },
        jail = { create = 3, edit = 3, unjail = 3, view = 0 },
        phone = { view = 0, triangulate = 2, unlock = 2, createWiretap = 2, removeWiretap = 3, listenWiretap = 1, callHistory = 1 },
        logs = { view = 3 },
        tag = { create = 3, delete = 3 },
        license = { revoke = 3, add = 3, view = 0 },
        bulletin = { create = 3, pin = 3, delete = 3, edit = 3, view = 0 },
        stash = { view = 0 }
    },

    -- Gendarmerie Nationale
    ["gn"] = {
        home = { view = 0 },
        dispatch = { view = 0, delete = 3 },
        unit = { view = 0, edit = 0, create = 0, delete = 0 },
        profile = { edit = 3, view = 0 },
        vehicle = { edit = 3, view = 0 },
        property = { edit = 3, view = 0 },
        weapon = { create = 3, delete = 3, edit = 3, view = 0 },
        report = { create = 3, edit = 3, delete = 3, view = 0 },
        case = { create = 3, edit = 3, delete = 3, view = 0, fine = 3 },
        warrant = { create = 3, edit = 3, delete = 3, view = 0 },
        offence = { create = 15, edit = 15, delete = 15, view = 0 },
        employee = { view = 0 },
        chat = { create = 3, edit = 3, kick = 3, invite = 3, view = 0 },
        jail = { create = 3, edit = 3, unjail = 3, view = 0 },
        phone = { view = 0, triangulate = 2, unlock = 2, createWiretap = 2, removeWiretap = 3, listenWiretap = 1, callHistory = 1 },
        logs = { view = 3 },
        tag = { create = 3, delete = 3 },
        license = { revoke = 3, add = 3, view = 0 },
        bulletin = { create = 3, pin = 3, delete = 3, edit = 3, view = 0 },
        stash = { view = 0 }
    },

    -- Police Municipale
    ["municipale"] = {
        home = { view = 0 },
        dispatch = { view = 0, delete = 4 },
        unit = { view = 0, edit = 4, create = 4, delete = 4 },
        profile = { edit = 4, view = 0 },
        vehicle = { edit = 4, view = 0 },
        property = { edit = 4, view = 0 },
        weapon = { create = 4, delete = 4, edit = 4, view = 0 },
        report = { create = 1, edit = 1, delete = 1, view = 0 },
        case = { create = 1, edit = 1, delete = 1, view = 0, fine = 1 },
        warrant = { create = 1, edit = 1, delete = 1, view = 0 },
        offence = { create = 10, edit = 10, delete = 10, view = 0 },
        employee = { view = 0 },
        chat = { create = 3, edit = 3, kick = 4, invite = 4, view = 0 },
        jail = { create = 4, edit = 4, unjail = 4, view = 0 },
        phone = { view = 4, triangulate = 4, unlock = 4, createWiretap = 4, removeWiretap = 4, listenWiretap = 4, callHistory = 4 },
        logs = { view = 4 },
        tag = { create = 4, delete = 4 },
        license = { revoke = 4, add = 4, view = 0 },
        bulletin = { create = 3, pin = 4, delete = 4, edit = 3, view = 0 },
        stash = { view = 0 }
    },

    -- Douane
    ["douane"] = {
        home = { view = 0 },
        dispatch = { view = 0, delete = 3 },
        unit = { view = 0, edit = 0, create = 0, delete = 0 },
        profile = { edit = 3, view = 0 },
        vehicle = { edit = 3, view = 0 },
        property = { edit = 3, view = 0 },
        weapon = { create = 3, delete = 3, edit = 3, view = 0 },
        report = { create = 0, edit = 0, delete = 0, view = 0 },
        case = { create = 0, edit = 0, delete = 0, view = 0, fine = 0 },
        warrant = { create = 0, edit = 0, delete = 0, view = 0 },
        offence = { create = 10, edit = 10, delete = 10, view = 0 },
        employee = { view = 0 },
        chat = { create = 3, edit = 3, kick = 3, invite = 3, view = 0 },
        jail = { create = 3, edit = 3, unjail = 3, view = 0 },
        phone = { view = 0, triangulate = 2, unlock = 2, createWiretap = 2, removeWiretap = 3, listenWiretap = 1, callHistory = 1 },
        logs = { view = 3 },
        tag = { create = 3, delete = 3 },
        license = { revoke = 3, add = 3, view = 0 },
        bulletin = { create = 3, pin = 3, delete = 3, edit = 3, view = 0 },
        stash = { view = 0 }
    },
}

Config.Police.Header = {
    Logo = "https://i.ibb.co/8DxBGSZQ/LOGO-Mariannepup-up.jpg",
    Title = "Tablette",
    Subtitle = "Police · Gendarmerie · Brigade Municipale"
}

Config.Police.ReportTypes = {
    "Agression / Coups et blessures",
    "Vol simple",
    "Vol avec violence",
    "Cambriolage",
    "Fraude / Escroquerie",
    "Homicide / Tentative d'homicide",
    "Enlèvement / Séquestration",
    "Incendie volontaire",
    "Dégradation volontaire",
    "Trafic de stupéfiants",
    "Infraction routière",
    "Violence conjugale / familiale",
    "Cybercriminalité",
    "Port / Détention d'arme illégale",
    "Trouble à l'ordre public",
    "Violation de domicile",
    "Harcèlement",
    "Disparition",
    "Extorsion",
    "Usurpation d'identité",
    "Outrage / Rébellion",
    "Recel",
    "Attentat / Terrorisme",
    "Autre"
}

Config.Police.WarrantTypes = {
    "Mandat d'arrêt",
    "Mandat de perquisition",
    "Mandat de dépôt",
    "Mandat d'amener",
    "Mandat d'extradition",
    "Contrôle judiciaire",
    "Ordonnance de placement en garde à vue"
}

Config.Police.WarrantStatuses = {
    active = {
        color = "red",
        label = "Actif"
    },
    cancelled = {
        color = "orange",
        label = "Annulé"
    },
    expired = {
        color = "red",
        label = "Expiré"
    },
}

Config.Police.DefaultUnitStatus = "available"
Config.Police.UnitStatuses = {
    available = {
        label = "Disponible",
        color = "green",
    },
    busy = {
        label = "Occupé",
        color = "red",
    },
    at_station = {
        label = "Au commissariat",
        color = "blue",
    },
    on_call = {
        label = "En intervention",
        color = "yellow",
    },
    patrouille = {
        label = "En patrouille",
        color = "cyan",
    },
    code3 = {
        label = "Code 3 - Urgence",
        color = "orange",
    }
}

Config.Police.DefaultUnits = {
    -- {
    --     name = "Brigade 1",
    --     status = "available",
    -- },
}

Config.Police.Templates = {
    Report =
    "# RAPPORT D'INTERVENTION\n**Date :** [JJ/MM/AAAA]\n\n**Heure :**\n**Lieu exact :**\n\n**Équipage / Intervenants :** \n\n### 1. Motif de l'intervention\n\nOrigine de la mission (ex: Appel radio, flagrant délit, réquisition, patrouille d'initiative).\n**Motif :** \n\n### 2. Faits constatés à l'arrivée\n\nDescription objective de la situation observée sur place :\n**Environnement :** \n**Personnes en cause :**",
    Case =
    "**Nom :** \n**Prénom :** \n**Date de naissance :** \n**Taille :** X\n**Sexe :** M\n**Délit :** \n**Amende :** \n**Heure de sortie de garde à vue :** \n**Reconnaissance des faits :** \n**Numéro de téléphone :** \n**APJ en charge de la procédure :** \n**Observations :**",
    Warrant =
    "# Mandat judiciaire\n\n**Date d'émission :**\n**Demandé par :** (Nom, Grade & Matricule)\n\n**Motif :**\n**Lieu / Cible :**\n**Conditions d'exécution :**\n\n**Notes complémentaires :**"
}

--[[ AMBULANCE APP OPTIONS ]] --
Config.Ambulance = {}

Config.Ambulance.DutyBlips = true -- show blips for ambulance/doctors that are on duty?

Config.Ambulance.Header = {
    Logo = "https://www.ambulances-gavel.com/ressources/images/ecefe2d5e3a3.png",
    Title = "SAMU / SMUR & Sapeurs-Pompiers",
    Subtitle = "Terminal Médical & Secours d'Urgence"
}

Config.Ambulance.Profile = {}
Config.Ambulance.Profile.Fields = {
    dob = true,
    phoneNumber = true,
    gender = true,
    height = true,
    bloodType = true,
    identifier = false,
    fingerprint = false,
}

Config.Ambulance.Callsign = {}
Config.Ambulance.Callsign.AutoGenerate = true -- should a callsign be automatically generated when a Ambulance profile is created? please note that if you enable this after profiles have been created, the callsigns will not be updated
Config.Ambulance.Callsign.Format = "1111111" --[[
    Callsign format:
        * 1: number 0-9
        * A: uppercase letter A-Z
        * a: lowercase letter a-z
        * ^: escape character
]]
Config.Ambulance.Callsign.RequireTemplate = true -- Require users to follow the format of the callsign template?
Config.Ambulance.Callsign.AllowChange = true

Config.Ambulance.Notifications = {
    NewBulletin = true,
    NewChat = true,
    NewReport = true,
    ChatMessage = true,
}

Config.Ambulance.ReportTypes = {
    -- SAMU / SMUR
    "Arrêt cardio-respiratoire",
    "Traumatisme grave (AVP / chute)",
    "AVC / Accident vasculaire cérébral",
    "Détresse respiratoire",
    "Intoxication / Overdose",
    "Brûlure grave",
    "Noyade",
    "Crise d'épilepsie",
    "Choc anaphylactique",
    "Polytraumatisme",
    "Accouchement",
    "Urgence psychiatrique",
    "Coup de chaleur",
    "Hypothermie",
    "Blessure par arme à feu",
    "Blessure par arme blanche",
    -- Pompiers
    "Incendie / Feu de structure",
    "Incendie de véhicule",
    "Accident de la route (désincarcération)",
    "Explosion",
    "Sauvetage en hauteur",
    "Sauvetage aquatique",
    "Fuite de gaz",
    "Risque chimique (NRBC)",
    -- Général
    "Maladie",
    "Malaise",
    "Autre"
}

Config.Ambulance.DefaultUnitStatus = "available"
Config.Ambulance.UnitStatuses = {
    available = {
        label = "Disponible",
        color = "green",
    },
    busy = {
        label = "Occupé",
        color = "red",
    },
    at_station = {
        label = "À la caserne / hôpital",
        color = "blue",
    },
    on_call = {
        label = "En intervention",
        color = "yellow",
    },
    transport = {
        label = "Transport patient",
        color = "cyan",
    },
    smur = {
        label = "SMUR - Urgence vitale",
        color = "orange",
    }
}

Config.Ambulance.DefaultUnits = {
    -- {
    --     name = "VSAV 1",
    --     status = "available",
    -- },
}

Config.Ambulance.Templates = {
    Report =
    "# Rapport d'intervention médicale\n\n**Date :**\n**Rédigé par :** (Nom & Matricule)\n\n**Motif d'intervention :**\n**Bilan patient :**\n**Gestes effectués :**\n**Orientation / Destination :**\n\n**Notes complémentaires :"
}

--[[
    Here you can set the severities & their color. Please note that you need to set the name of the severity in the locales, e.g. in config/locales/en.json
    Available colors:
        grey    - #8e8e93
        blue    - #0a84ff
        green   - #32d74b
        red     - #ff3b30
        orange  - #ff9d0a
        yellow  - #cca250
        pink    - #ff3b30
        purple  - #af52de
        brown   - #a2845e
        navy    - #0a84ff
        cyan    - 5ac8fa
--]]

Config.Ambulance.Severities = {
    minor = "green",
    moderate = "orange",
    severe = "red",
    critical = "red"
}

Config.Ambulance.AdminPermissions = {
    report = {
        delete = true
    },
    tag = {
        delete = true
    },
    chat = {
        kick = true
    },
    bulletin = {
        pin = true,
        delete = true
    },
    condition = {
        create = true,
        edit = true,
        delete = true
    },
    logs = {
        view = true
    },
}

Config.Ambulance.Permissions = {
    -- SAMU / SMUR
    ["ambulance"] = {
        home = { view = 0 },
        dispatch = { view = 0, delete = 3 },
        unit = { view = 0, edit = 0, create = 0, delete = 0 },
        profile = { edit = 3, view = 0, bill = 1 },
        report = { create = 0, edit = 0, delete = 0, view = 0 },
        condition = { create = 3, edit = 3, delete = 3, view = 0 },
        employee = { view = 0 },
        chat = { create = 3, edit = 3, kick = 3, invite = 3, view = 0 },
        logs = { view = 3 },
        tag = { create = 3, delete = 3 },
        bulletin = { create = 3, pin = 3, delete = 3, edit = 3, view = 0 },
    },

    -- Sapeurs-Pompiers (SDIS)
    ["pompier"] = {
        home = { view = 0 },
        dispatch = { view = 0, delete = 3 },
        unit = { view = 0, edit = 0, create = 0, delete = 0 },
        profile = { edit = 3, view = 0, bill = 2 },
        report = { create = 1, edit = 3, delete = 3, view = 0 },
        condition = { create = 3, edit = 3, delete = 3, view = 0 },
        employee = { view = 0 },
        chat = { create = 3, edit = 3, kick = 3, invite = 3, view = 0 },
        logs = { view = 3 },
        tag = { create = 3, delete = 3 },
        bulletin = { create = 3, pin = 3, delete = 3, edit = 3, view = 0 },
    },
}

--[[ Browser App Options ]] --
Config.Browser = {}
Config.Browser.DefaultBookmarks = {}

Config.Browser.WhitelistedDomains = {
    -- "lbscripts.com",
}

Config.Browser.BlacklistedDomains = {
    -- "example.com",
}

--[[ KEY BINDINGS ]] --
Config.KeyBinds = {  -- https://docs.fivem.net/docs/game-references/input-mapper-parameter-ids/keyboard/
    Open = {
        bind = "INSERT",
        description = "Ouvrir la tablette"
    },
    Focus = {
        bind = "LMENU", -- ALT
        description = "Afficher/Masquer le curseur de la tablette"
    },
    Opacity = {
        bind = "LMENU",
        description = "Basculer la transparence de la tablette"
    },

    -- Dispatch
    NotificationUp = {
        bind = "UP",
        description = "Monter dans la liste des appels"
    },
    NotificationDown = {
        bind = "DOWN",
        description = "Descendre dans la liste des appels"
    },
    NotificationDismiss = {
        bind = "O",
        description = "Ignorer l'appel actuel"
    },
    NotificationView = {
        bind = "G",
        description = "Voir l'appel actuel"
    },
    NotificationRespond = {
        bind = "Z",
        description = "Répondre à l'appel actuel"
    },
    NotificationExpand = {
        bind = "J",
        description = "Développer l'appel actuel"
    },

    -- Camera
    FlipCamera = {
        bind = "UP",
        description = "Retourner la caméra"
    },
    TakePhoto = {
        bind = "RETURN",
        description = "Prendre une photo/vidéo"
    },
    ToggleFlash = {
        bind = "E",
        description = "Activer/Désactiver le flash"
    },
    LeftMode = {
        bind = "LEFT",
        description = "Changer de mode (gauche)"
    },
    RightMode = {
        bind = "RIGHT",
        description = "Changer de mode (droite)"
    },
    RollLeft = {
        bind = "Z",
        description = "Pivoter la caméra vers la gauche"
    },
    RollRight = {
        bind = "C",
        description = "Pivoter la caméra vers la droite"
    },
    FreezeCamera = {
        bind = "X",
        description = "Figer la caméra"
    },
    ToggleCameraTip = {
        bind = "H",
        description = "Afficher/Masquer l'aide de la caméra"
    },
    UnlockTablet = {
        bind = "SPACE",
        description = "Déverrouiller votre tablette",
    },
}

-- You can customize the function in lb-phone/server/custom/functions/webrtc.lua
-- You can set your api key in lb-phone/server/apiKeys.lua
Config.DynamicWebRTC = {}
Config.DynamicWebRTC.Enabled = false        -- enable dynamic WebRTC? (this will allow you to generate new WebRTC credentials for each user)
Config.DynamicWebRTC.Service = "cloudflare" -- supported by default: cloudflare
Config.DynamicWebRTC.RemoveStun = false     -- remove the stun servers?

-- ICE Servers for WebRTC (ig live, live video). If you don't know what you're doing, leave this as it is.
-- see https://developer.mozilla.org/en-US/docs/Web/API/RTCPeerConnection/RTCPeerConnection
-- Config.RTCConfig = {
--     iceServers = {
--         { urls = "stun:stun.l.google.com:19302" },
--     }
-- }

--[[ PHOTO / VIDEO OPTIONS ]] --
Config.Camera = {}
Config.Camera.ShowTip = true  -- show a tip in the top-left of key binds for the camera?
Config.Camera.Roll = true     -- allow rolling the camera to the left & right?
Config.Camera.AllowRunning = true
Config.Camera.MaxFOV = 60.0   -- higher = zoomed out (ultrawide)
Config.Camera.MinFOV = 10.0   -- lower = zoomed in (telephoto)
Config.Camera.MaxLookUp = 80.0
Config.Camera.MaxLookDown = -80.0

Config.Camera.Vehicle = {}
Config.Camera.Vehicle.Zoom = true -- allow zooming in vehicles?
Config.Camera.Vehicle.MaxFOV = 80.0
Config.Camera.Vehicle.MinFOV = 10.0
Config.Camera.Vehicle.MaxLookUp = 50.0
Config.Camera.Vehicle.MaxLookDown = -30.0
Config.Camera.Vehicle.MaxLeftRight = 120.0
Config.Camera.Vehicle.MinLeftRight = -120.0

Config.Camera.Selfie = {}
Config.Camera.Selfie.Offset = vector3(0.04, 0.48, 0.42)
Config.Camera.Selfie.Rotation = vector3(40.0, 0.0, -180.0)
Config.Camera.Selfie.MaxFov = 90.0
Config.Camera.Selfie.MinFov = 50.0

Config.Camera.Freeze = {}
Config.Camera.Freeze.Enabled = true     -- allow players to freeze the camera when taking photos? (this will make it so they can take photos in 3rd person)
Config.Camera.Freeze.MaxDistance = 10.0 -- max distance the camera can be from the player when frozen
Config.Camera.Freeze.MaxTime = 60       -- max time the camera can be frozen for (in seconds)

-- Set your api keys in lb-tablet/server/apiKeys.lua
Config.UploadMethod = {}
-- You can edit the upload methods in lb-tablet/config/upload.lua
-- We recommend Fivemanage, https://fivemanage.com
-- Use code LBPHONE10 for 10% off on Fivemanage
-- A video tutorial for how to set up Fivemanage can be found here: https://www.youtube.com/watch?v=y3bCaHS6Moc
-- If you want to host uploads yourself, you can use LBUpload: https://github.com/lbphone/lb-upload
Config.UploadMethod.Video = "Fivemanage" -- "Fivemanage" or "LBUpload" or "Imgur"
Config.UploadMethod.Image = "Fivemanage" -- "Fivemanage" or "LBUpload" or "Imgur"
Config.UploadMethod.Audio = "Fivemanage" -- "Fivemanage" or "LBUpload"

Config.Video = {}
Config.Video.Bitrate = 400    -- video bitrate (kbps), increase to improve quality, at the cost of file size
Config.Video.FrameRate = 24   -- video framerate (fps), 24 fps is a good mix between quality and file size used in most movies
Config.Video.MaxSize = 25     -- max video size (MB)
Config.Video.MaxDuration = 60 -- max video duration (seconds)

Config.Image = {}
Config.Image.Mime = "image/webp"
Config.Image.Quality = 0.95

if Config.UploadMethod.Image == "Imgur" then
    Config.Image.Mime = "image/png"
    Config.Image.Quality = 1.0
end
