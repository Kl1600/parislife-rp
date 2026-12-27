Locales = {}
Config = {} 

Config.vESX = "new" -- old: If you use TriggerEvent('esx:getSharedObject') / new: if you use "exports["es_extended"]:getSharedObject()"
Config.Locale = "fr" -- Language "fr" or "en" 
Config.Hex = "#0f2463" -- Color Hex (ParislifeRP : bleu foncé du HUD)
Config.OxTarget = false -- If you want to use ox_target instead of the marker
 
Config.House = {
    -- Rob 1
    {
        PositionEntry = vector4(1029.311646, -408.863190, 65.949295, 155.0304), -- Position for entering the house vec3(1029.311646, -408.863190, 65.949295)
        PositionInterior = vector4(346.49142456055, -1013.0520019531, -99.196220397949, 357.85238647461), -- Interior position
        PositionObject = { -- Position of objects to be stolen
            [1] = {
                time = 10, -- Time to retrieve the item (seconds)
                coords = vector3(346.17364501953, -1001.7052001953, -99.196220397949), -- Position of interaction
                randomItem = true, -- If you want there to be 1 element per list otherwise the whole list
                items = { -- List of items and quantity
                    ["black_money"] = {599, 1202},
                    ["energy"] = 1,
                    ["cigarette"] = 1,
                    ["cartebanque"] = 1,
                    ["burger"] = 1,
                    ["bread"] = 1,
                    ["menubestof"] = 1,
                    ["wrapchevre"] = 1,
                    ["orangina"] = 1,
                    ["schweppes"] = 1,
                    ["cristaline"] = 1,
                    ["mms"] = 1,
                    ["sandwichtriangle"] = 1,
                    ["saucisson"] = 1,
                    ["vodka"] = 1,
                    ["energy"] = 1,
                    ["mojito"] = 1,
                    ["mozzarella"] = 1,
                    ["telhack"] = 1,
                    ["jewels"] = 1,
                    ["money"] = {300, 1150},
                    ["kinder"] = 1,
                    ["weapon_molotov"] = 1,
                    ["ammo-9"] = {11, 59},
                    ["vinblancbar"] = 1,
                    ["fishingrod"] = 1,
                    ["pochondebeuh"] = 1,
                    ["lockpick"] = 1,
                    ["pochoncoke"] = 1,
                    ["meth_pooch"] = 1,
                }
            }, 
            [2] = {
                time = 10, 
                coords = vector3(345.30035400391, -996.89947509766, -99.196220397949), 
                randomItem = true,
                items = {
                    ["black_money"] = {599, 1202},
                    ["energy"] = 1,
                    ["cigarette"] = 1,
                    ["cartebijouterie"] = 1,
                    ["burger"] = 1,
                    ["bread"] = 1,
                    ["menubestof"] = 1,
                    ["wrapchevre"] = 1,
                    ["orangina"] = 1,
                    ["schweppes"] = 1,
                    ["cristaline"] = 1,
                    ["mms"] = 1,
                    ["sandwichtriangle"] = 1,
                    ["saucisson"] = 1,
                    ["vodka"] = 1,
                    ["energy"] = 1,
                    ["mojito"] = 1,
                    ["mozzarella"] = 1,
                    ["telhack"] = 1,
                    ["jewels"] = 1,
                    ["money"] = {300, 1150},
                    ["kinder"] = 1,
                    ["weapon_molotov"] = 1,
                    ["ammo-9"] = {11, 59},
                    ["vinblancbar"] = 1,
                    ["fishingrod"] = 1,
                    ["pochondebeuh"] = 1,
                    ["lockpick"] = 1,
                    ["pochoncoke"] = 1,
                    ["meth_pooch"] = 1,
                }
            }, 
            [3] = {
                time = 10, 
                coords = vector3(345.34729003906, -994.37469482422, -99.196220397949), 
                randomItem = true,
                items = {
                    ["black_money"] = {599, 1202},
                }
            }, 
            [4] = {
                time = 10, 
                coords = vector3(342.14682006836, -1003.2014160156, -99.196220397949), 
                randomItem = true,
                items = {
                    ["black_money"] = {599, 1202},
                }
            }, 
            [5] = {
                time = 10, 
                coords = vector3(338.21282958984, -994.93927001953, -99.196220397949), 
                randomItem = true,
                items = {
                    ["black_money"] = {599, 1202},
                }
            }, 
            [6] = {
                time = 10, 
                coords = vector3(350.6774, -993.7347, -99.19615),
                randomItem = true,
                items = {
                    ["black_money"] = {599, 1202},
                }
            }, 
            [7] = {
                time = 10, 
                coords = vector3(351.2581, -999.1771, -99.19614), 
                randomItem = true,
                items = {
                    ["black_money"] = {599, 1202},
                }
            },
        }, 
        SkillCheck = { -- Interaction to enter
            difficulty = { "easy", "easy", "easy", "easy" }, 
            keys = { "Z", "Q", "S", "D" }
        },
        AnimationEntry = { -- Animation to enter
            dict = "mp_arresting", 
            clip = "a_uncuff"
        },
        AnimationRob = { -- Interaction to steal items
            dict = "mp_arresting", 
            clip = "a_uncuff"
        },
        RequiredItemForRob = { -- Item required to complete the heist
            ["lockpick"] = 1
        },
        cooldownRob = 7200, -- Cooldown to re-burgle the house (seconds)
        cooldownPlayer = 7200, -- Cooldown so the player can do a heist (seconds, nil = disabled)
        Alert = { -- Configuring lspd Alerts
            state = true, -- Enable or disabled
            timeAfterEntry = 5, -- How long before the notification will be sent after entry (seconds)
            listJob = { -- List job for alert
                "police",
                "gn"
            }
        }, 
        AccessLSPD = {
            {
                job = "police", -- Name job
                requiredItem = nil -- Required item to enter (nil = item disabled)
            },
            {
                job = "gn", -- Name job
                requiredItem = nil -- Required item to enter (nil = item disabled)
            },
        }
    }, 
    {
        PositionEntry = vector4(1010.493225, -423.299286, 65.349548, 160.7732), -- Position for entering the house vec3(1010.493225, -423.299286, 65.349548)
        PositionInterior = vector4(346.49142456055, -1013.0520019531, -99.196220397949, 357.85238647461), -- Interior position
        PositionObject = { -- Position of objects to be stolen
            [1] = {
                time = 10, -- Time to retrieve the item (seconds)
                coords = vector3(346.17364501953, -1001.7052001953, -99.196220397949), -- Position of interaction
                randomItem = true, -- If you want there to be 1 element per list otherwise the whole list
                items = { -- List of items and quantity
                    ["black_money"] = {599, 1202},
                    ["energy"] = 1,
                    ["cigarette"] = 1,
                    ["cartebanque"] = 1,
                    ["burger"] = 1,
                    ["bread"] = 1,
                    ["menubestof"] = 1,
                    ["wrapchevre"] = 1,
                    ["orangina"] = 1,
                    ["schweppes"] = 1,
                    ["cristaline"] = 1,
                    ["mms"] = 1,
                    ["sandwichtriangle"] = 1,
                    ["saucisson"] = 1,
                    ["vodka"] = 1,
                    ["energy"] = 1,
                    ["mojito"] = 1,
                    ["mozzarella"] = 1,
                    ["telhack"] = 1,
                    ["jewels"] = 1,
                    ["money"] = {300, 1150},
                    ["kinder"] = 1,
                    ["weapon_molotov"] = 1,
                    ["ammo-9"] = {11, 59},
                    ["vinblancbar"] = 1,
                    ["fishingrod"] = 1,
                    ["pochondebeuh"] = 1,
                    ["lockpick"] = 1,
                    ["pochoncoke"] = 1,
                    ["meth_pooch"] = 1,
                }
            }, 
            [2] = {
                time = 10, 
                coords = vector3(345.30035400391, -996.89947509766, -99.196220397949), 
                randomItem = true,
                items = {
                    ["black_money"] = {599, 1202},
                    ["energy"] = 1,
                    ["cigarette"] = 1,
                    ["cartebijouterie"] = 1,
                    ["burger"] = 1,
                    ["bread"] = 1,
                    ["menubestof"] = 1,
                    ["wrapchevre"] = 1,
                    ["orangina"] = 1,
                    ["schweppes"] = 1,
                    ["cristaline"] = 1,
                    ["mms"] = 1,
                    ["sandwichtriangle"] = 1,
                    ["saucisson"] = 1,
                    ["vodka"] = 1,
                    ["energy"] = 1,
                    ["mojito"] = 1,
                    ["mozzarella"] = 1,
                    ["telhack"] = 1,
                    ["jewels"] = 1,
                    ["money"] = {300, 1150},
                    ["kinder"] = 1,
                    ["weapon_molotov"] = 1,
                    ["ammo-9"] = {11, 59},
                    ["vinblancbar"] = 1,
                    ["fishingrod"] = 1,
                    ["pochondebeuh"] = 1,
                    ["lockpick"] = 1,
                    ["pochoncoke"] = 1,
                    ["meth_pooch"] = 1,
                }
            }, 
            [3] = {
                time = 10, 
                coords = vector3(345.34729003906, -994.37469482422, -99.196220397949), 
                randomItem = true,
                items = {
                    ["black_money"] = {599, 1202},
                }
            }, 
            [4] = {
                time = 10, 
                coords = vector3(342.14682006836, -1003.2014160156, -99.196220397949), 
                randomItem = true,
                items = {
                    ["black_money"] = {599, 1202},
                }
            }, 
            [5] = {
                time = 10, 
                coords = vector3(338.21282958984, -994.93927001953, -99.196220397949), 
                randomItem = true,
                items = {
                    ["black_money"] = {599, 1202},
                }
            }, 
            [6] = {
                time = 10, 
                coords = vector3(350.6774, -993.7347, -99.19615),
                randomItem = true,
                items = {
                    ["black_money"] = {599, 1202},
                }
            }, 
            [7] = {
                time = 10, 
                coords = vector3(351.2581, -999.1771, -99.19614), 
                randomItem = true,
                items = {
                    ["black_money"] = {599, 1202},
                }
            },
        }, 
        SkillCheck = { -- Interaction to enter
            difficulty = { "easy", "easy", "easy", "easy" }, 
            keys = { "Z", "Q", "S", "D" }
        },
        AnimationEntry = { -- Animation to enter
            dict = "mp_arresting", 
            clip = "a_uncuff"
        },
        AnimationRob = { -- Interaction to steal items
            dict = "mp_arresting", 
            clip = "a_uncuff"
        },
        RequiredItemForRob = { -- Item required to complete the heist
            ["lockpick"] = 1
        },
        cooldownRob = 7200, -- Cooldown to re-burgle the house (seconds)
        cooldownPlayer = 7200, -- Cooldown so the player can do a heist (seconds, nil = disabled)
        Alert = { -- Configuring lspd Alerts
            state = true, -- Enable or disabled
            timeAfterEntry = 5, -- How long before the notification will be sent after entry (seconds)
            listJob = { -- List job for alert
                "police",
                "gn"
            }
        }, 
        AccessLSPD = {
            {
                job = "police", -- Name job
                requiredItem = nil -- Required item to enter (nil = item disabled)
            },
            {
                job = "gn", -- Name job
                requiredItem = nil -- Required item to enter (nil = item disabled)
            },
        }
    }, 
    {
        PositionEntry = vector4(987.893738, -433.408966, 63.890747, 153.7653), -- Position for entering the house vec3(987.893738, -433.408966, 63.890747)
        PositionInterior = vector4(346.49142456055, -1013.0520019531, -99.196220397949, 357.85238647461), -- Interior position
        PositionObject = { -- Position of objects to be stolen
            [1] = {
                time = 10, -- Time to retrieve the item (seconds)
                coords = vector3(346.17364501953, -1001.7052001953, -99.196220397949), -- Position of interaction
                randomItem = true, -- If you want there to be 1 element per list otherwise the whole list
                items = { -- List of items and quantity
                    ["black_money"] = {599, 1202},
                    ["energy"] = 1,
                    ["cigarette"] = 1,
                    ["cartebanque"] = 1,
                    ["burger"] = 1,
                    ["bread"] = 1,
                    ["menubestof"] = 1,
                    ["wrapchevre"] = 1,
                    ["orangina"] = 1,
                    ["schweppes"] = 1,
                    ["cristaline"] = 1,
                    ["mms"] = 1,
                    ["sandwichtriangle"] = 1,
                    ["saucisson"] = 1,
                    ["vodka"] = 1,
                    ["energy"] = 1,
                    ["mojito"] = 1,
                    ["mozzarella"] = 1,
                    ["telhack"] = 1,
                    ["jewels"] = 1,
                    ["money"] = {300, 1150},
                    ["kinder"] = 1,
                    ["weapon_molotov"] = 1,
                    ["ammo-9"] = {11, 59},
                    ["vinblancbar"] = 1,
                    ["fishingrod"] = 1,
                    ["pochondebeuh"] = 1,
                    ["lockpick"] = 1,
                    ["pochoncoke"] = 1,
                    ["meth_pooch"] = 1,
                }
            }, 
            [2] = {
                time = 10, 
                coords = vector3(345.30035400391, -996.89947509766, -99.196220397949), 
                randomItem = true,
                items = {
                    ["black_money"] = {599, 1202},
                    ["energy"] = 1,
                    ["cigarette"] = 1,
                    ["cartebijouterie"] = 1,
                    ["burger"] = 1,
                    ["bread"] = 1,
                    ["menubestof"] = 1,
                    ["wrapchevre"] = 1,
                    ["orangina"] = 1,
                    ["schweppes"] = 1,
                    ["cristaline"] = 1,
                    ["mms"] = 1,
                    ["sandwichtriangle"] = 1,
                    ["saucisson"] = 1,
                    ["vodka"] = 1,
                    ["energy"] = 1,
                    ["mojito"] = 1,
                    ["mozzarella"] = 1,
                    ["telhack"] = 1,
                    ["jewels"] = 1,
                    ["money"] = {300, 1150},
                    ["kinder"] = 1,
                    ["weapon_molotov"] = 1,
                    ["ammo-9"] = {11, 59},
                    ["vinblancbar"] = 1,
                    ["fishingrod"] = 1,
                    ["pochondebeuh"] = 1,
                    ["lockpick"] = 1,
                    ["pochoncoke"] = 1,
                    ["meth_pooch"] = 1,
                }
            }, 
            [3] = {
                time = 10, 
                coords = vector3(345.34729003906, -994.37469482422, -99.196220397949), 
                randomItem = true,
                items = {
                    ["black_money"] = {599, 1202},
                }
            }, 
            [4] = {
                time = 10, 
                coords = vector3(342.14682006836, -1003.2014160156, -99.196220397949), 
                randomItem = true,
                items = {
                    ["black_money"] = {599, 1202},
                }
            }, 
            [5] = {
                time = 10, 
                coords = vector3(338.21282958984, -994.93927001953, -99.196220397949), 
                randomItem = true,
                items = {
                    ["black_money"] = {599, 1202},
                }
            }, 
            [6] = {
                time = 10, 
                coords = vector3(350.6774, -993.7347, -99.19615),
                randomItem = true,
                items = {
                    ["black_money"] = {599, 1202},
                }
            }, 
            [7] = {
                time = 10, 
                coords = vector3(351.2581, -999.1771, -99.19614), 
                randomItem = true,
                items = {
                    ["black_money"] = {599, 1202},
                }
            },
        }, 
        SkillCheck = { -- Interaction to enter
            difficulty = { "easy", "easy", "easy", "easy" }, 
            keys = { "Z", "Q", "S", "D" }
        },
        AnimationEntry = { -- Animation to enter
            dict = "mp_arresting", 
            clip = "a_uncuff"
        },
        AnimationRob = { -- Interaction to steal items
            dict = "mp_arresting", 
            clip = "a_uncuff"
        },
        RequiredItemForRob = { -- Item required to complete the heist
            ["lockpick"] = 1
        },
        cooldownRob = 7200, -- Cooldown to re-burgle the house (seconds)
        cooldownPlayer = 7200, -- Cooldown so the player can do a heist (seconds, nil = disabled)
        Alert = { -- Configuring lspd Alerts
            state = true, -- Enable or disabled
            timeAfterEntry = 5, -- How long before the notification will be sent after entry (seconds)
            listJob = { -- List job for alert
                "police",
                "gn"
            }
        }, 
        AccessLSPD = {
            {
                job = "police", -- Name job
                requiredItem = nil -- Required item to enter (nil = item disabled)
            },
            {
                job = "gn", -- Name job
                requiredItem = nil -- Required item to enter (nil = item disabled)
            },
        }
    }, 
    {
        PositionEntry = vector4(967.266724, -451.901337, 62.789562, 245.4257), -- Position for entering the house vec3(vec3(967.266724, -451.901337, 62.789562))
        PositionInterior = vector4(346.49142456055, -1013.0520019531, -99.196220397949, 357.85238647461), -- Interior position
        PositionObject = { -- Position of objects to be stolen
            [1] = {
                time = 10, -- Time to retrieve the item (seconds)
                coords = vector3(346.17364501953, -1001.7052001953, -99.196220397949), -- Position of interaction
                randomItem = true, -- If you want there to be 1 element per list otherwise the whole list
                items = { -- List of items and quantity
                    ["black_money"] = {599, 1202},
                    ["energy"] = 1,
                    ["cigarette"] = 1,
                    ["cartebanque"] = 1,
                    ["burger"] = 1,
                    ["bread"] = 1,
                    ["menubestof"] = 1,
                    ["wrapchevre"] = 1,
                    ["orangina"] = 1,
                    ["schweppes"] = 1,
                    ["cristaline"] = 1,
                    ["mms"] = 1,
                    ["sandwichtriangle"] = 1,
                    ["saucisson"] = 1,
                    ["vodka"] = 1,
                    ["energy"] = 1,
                    ["mojito"] = 1,
                    ["mozzarella"] = 1,
                    ["telhack"] = 1,
                    ["jewels"] = 1,
                    ["money"] = {300, 1150},
                    ["kinder"] = 1,
                    ["weapon_molotov"] = 1,
                    ["ammo-9"] = {11, 59},
                    ["vinblancbar"] = 1,
                    ["fishingrod"] = 1,
                    ["pochondebeuh"] = 1,
                    ["lockpick"] = 1,
                    ["pochoncoke"] = 1,
                    ["meth_pooch"] = 1,
                }
            }, 
            [2] = {
                time = 10, 
                coords = vector3(345.30035400391, -996.89947509766, -99.196220397949), 
                randomItem = true,
                items = {
                    ["black_money"] = {599, 1202},
                    ["energy"] = 1,
                    ["cigarette"] = 1,
                    ["cartebijouterie"] = 1,
                    ["burger"] = 1,
                    ["bread"] = 1,
                    ["menubestof"] = 1,
                    ["wrapchevre"] = 1,
                    ["orangina"] = 1,
                    ["schweppes"] = 1,
                    ["cristaline"] = 1,
                    ["mms"] = 1,
                    ["sandwichtriangle"] = 1,
                    ["saucisson"] = 1,
                    ["vodka"] = 1,
                    ["energy"] = 1,
                    ["mojito"] = 1,
                    ["mozzarella"] = 1,
                    ["telhack"] = 1,
                    ["jewels"] = 1,
                    ["money"] = {300, 1150},
                    ["kinder"] = 1,
                    ["weapon_molotov"] = 1,
                    ["ammo-9"] = {11, 59},
                    ["vinblancbar"] = 1,
                    ["fishingrod"] = 1,
                    ["pochondebeuh"] = 1,
                    ["lockpick"] = 1,
                    ["pochoncoke"] = 1,
                    ["meth_pooch"] = 1,
                }
            }, 
            [3] = {
                time = 10, 
                coords = vector3(345.34729003906, -994.37469482422, -99.196220397949), 
                randomItem = true,
                items = {
                    ["black_money"] = {599, 1202},
                }
            }, 
            [4] = {
                time = 10, 
                coords = vector3(342.14682006836, -1003.2014160156, -99.196220397949), 
                randomItem = true,
                items = {
                    ["black_money"] = {599, 1202},
                }
            }, 
            [5] = {
                time = 10, 
                coords = vector3(338.21282958984, -994.93927001953, -99.196220397949), 
                randomItem = true,
                items = {
                    ["black_money"] = {599, 1202},
                }
            }, 
            [6] = {
                time = 10, 
                coords = vector3(350.6774, -993.7347, -99.19615),
                randomItem = true,
                items = {
                    ["black_money"] = {599, 1202},
                }
            }, 
            [7] = {
                time = 10, 
                coords = vector3(351.2581, -999.1771, -99.19614), 
                randomItem = true,
                items = {
                    ["black_money"] = {599, 1202},
                }
            },
        }, 
        SkillCheck = { -- Interaction to enter
            difficulty = { "easy", "easy", "easy", "easy" }, 
            keys = { "Z", "Q", "S", "D" }
        },
        AnimationEntry = { -- Animation to enter
            dict = "mp_arresting", 
            clip = "a_uncuff"
        },
        AnimationRob = { -- Interaction to steal items
            dict = "mp_arresting", 
            clip = "a_uncuff"
        },
        RequiredItemForRob = { -- Item required to complete the heist
            ["lockpick"] = 1
        },
        cooldownRob = 7200, -- Cooldown to re-burgle the house (seconds)
        cooldownPlayer = 7200, -- Cooldown so the player can do a heist (seconds, nil = disabled)
        Alert = { -- Configuring lspd Alerts
            state = true, -- Enable or disabled
            timeAfterEntry = 5, -- How long before the notification will be sent after entry (seconds)
            listJob = { -- List job for alert
                "police",
                "gn"
            }
        }, 
        AccessLSPD = {
            {
                job = "police", -- Name job
                requiredItem = nil -- Required item to enter (nil = item disabled)
            },
            {
                job = "gn", -- Name job
                requiredItem = nil -- Required item to enter (nil = item disabled)
            },
        }
    }, 
    {
        PositionEntry = vector4(943.882263, -463.591553, 61.395748, 248.2486), -- Position for entering the house vec3(943.882263, -463.591553, 61.395748)
        PositionInterior = vector4(346.49142456055, -1013.0520019531, -99.196220397949, 357.85238647461), -- Interior position
        PositionObject = { -- Position of objects to be stolen
            [1] = {
                time = 10, -- Time to retrieve the item (seconds)
                coords = vector3(346.17364501953, -1001.7052001953, -99.196220397949), -- Position of interaction
                randomItem = true, -- If you want there to be 1 element per list otherwise the whole list
                items = { -- List of items and quantity
                    ["black_money"] = {599, 1202},
                    ["energy"] = 1,
                    ["cigarette"] = 1,
                    ["cartebanque"] = 1,
                    ["burger"] = 1,
                    ["bread"] = 1,
                    ["menubestof"] = 1,
                    ["wrapchevre"] = 1,
                    ["orangina"] = 1,
                    ["schweppes"] = 1,
                    ["cristaline"] = 1,
                    ["mms"] = 1,
                    ["sandwichtriangle"] = 1,
                    ["saucisson"] = 1,
                    ["vodka"] = 1,
                    ["energy"] = 1,
                    ["mojito"] = 1,
                    ["mozzarella"] = 1,
                    ["telhack"] = 1,
                    ["jewels"] = 1,
                    ["money"] = {300, 1150},
                    ["kinder"] = 1,
                    ["weapon_molotov"] = 1,
                    ["ammo-9"] = {11, 59},
                    ["vinblancbar"] = 1,
                    ["fishingrod"] = 1,
                    ["pochondebeuh"] = 1,
                    ["lockpick"] = 1,
                    ["pochoncoke"] = 1,
                    ["meth_pooch"] = 1,
                }
            }, 
            [2] = {
                time = 10, 
                coords = vector3(345.30035400391, -996.89947509766, -99.196220397949), 
                randomItem = true,
                items = {
                    ["black_money"] = {599, 1202},
                    ["energy"] = 1,
                    ["cigarette"] = 1,
                    ["cartebijouterie"] = 1,
                    ["burger"] = 1,
                    ["bread"] = 1,
                    ["menubestof"] = 1,
                    ["wrapchevre"] = 1,
                    ["orangina"] = 1,
                    ["schweppes"] = 1,
                    ["cristaline"] = 1,
                    ["mms"] = 1,
                    ["sandwichtriangle"] = 1,
                    ["saucisson"] = 1,
                    ["vodka"] = 1,
                    ["energy"] = 1,
                    ["mojito"] = 1,
                    ["mozzarella"] = 1,
                    ["telhack"] = 1,
                    ["jewels"] = 1,
                    ["money"] = {300, 1150},
                    ["kinder"] = 1,
                    ["weapon_molotov"] = 1,
                    ["ammo-9"] = {11, 59},
                    ["vinblancbar"] = 1,
                    ["fishingrod"] = 1,
                    ["pochondebeuh"] = 1,
                    ["lockpick"] = 1,
                    ["pochoncoke"] = 1,
                    ["meth_pooch"] = 1,
                }
            }, 
            [3] = {
                time = 10, 
                coords = vector3(345.34729003906, -994.37469482422, -99.196220397949), 
                randomItem = true,
                items = {
                    ["black_money"] = {599, 1202},
                }
            }, 
            [4] = {
                time = 10, 
                coords = vector3(342.14682006836, -1003.2014160156, -99.196220397949), 
                randomItem = true,
                items = {
                    ["black_money"] = {599, 1202},
                }
            }, 
            [5] = {
                time = 10, 
                coords = vector3(338.21282958984, -994.93927001953, -99.196220397949), 
                randomItem = true,
                items = {
                    ["black_money"] = {599, 1202},
                }
            }, 
            [6] = {
                time = 10, 
                coords = vector3(350.6774, -993.7347, -99.19615),
                randomItem = true,
                items = {
                    ["black_money"] = {599, 1202},
                }
            }, 
            [7] = {
                time = 10, 
                coords = vector3(351.2581, -999.1771, -99.19614), 
                randomItem = true,
                items = {
                    ["black_money"] = {599, 1202},
                }
            },
        }, 
        SkillCheck = { -- Interaction to enter
            difficulty = { "easy", "easy", "easy", "easy" }, 
            keys = { "Z", "Q", "S", "D" }
        },
        AnimationEntry = { -- Animation to enter
            dict = "mp_arresting", 
            clip = "a_uncuff"
        },
        AnimationRob = { -- Interaction to steal items
            dict = "mp_arresting", 
            clip = "a_uncuff"
        },
        RequiredItemForRob = { -- Item required to complete the heist
            ["lockpick"] = 1
        },
        cooldownRob = 7200, -- Cooldown to re-burgle the house (seconds)
        cooldownPlayer = 7200, -- Cooldown so the player can do a heist (seconds, nil = disabled)
        Alert = { -- Configuring lspd Alerts
            state = true, -- Enable or disabled
            timeAfterEntry = 5, -- How long before the notification will be sent after entry (seconds)
            listJob = { -- List job for alert
                "police",
                "gn"
            }
        }, 
        AccessLSPD = {
            {
                job = "police", -- Name job
                requiredItem = nil -- Required item to enter (nil = item disabled)
            },
            {
                job = "gn", -- Name job
                requiredItem = nil -- Required item to enter (nil = item disabled)
            },
        }
    }, 
    {
        PositionEntry = vector4(922.083069, -478.181580, 61.083607, 247.2808), -- Position for entering the house vec3(922.083069, -478.181580, 61.083607)
        PositionInterior = vector4(346.49142456055, -1013.0520019531, -99.196220397949, 357.85238647461), -- Interior position
        PositionObject = { -- Position of objects to be stolen
            [1] = {
                time = 10, -- Time to retrieve the item (seconds)
                coords = vector3(346.17364501953, -1001.7052001953, -99.196220397949), -- Position of interaction
                randomItem = true, -- If you want there to be 1 element per list otherwise the whole list
                items = { -- List of items and quantity
                    ["black_money"] = {599, 1202},
                    ["energy"] = 1,
                    ["cigarette"] = 1,
                    ["cartebanque"] = 1,
                    ["burger"] = 1,
                    ["bread"] = 1,
                    ["menubestof"] = 1,
                    ["wrapchevre"] = 1,
                    ["orangina"] = 1,
                    ["schweppes"] = 1,
                    ["cristaline"] = 1,
                    ["mms"] = 1,
                    ["sandwichtriangle"] = 1,
                    ["saucisson"] = 1,
                    ["vodka"] = 1,
                    ["energy"] = 1,
                    ["mojito"] = 1,
                    ["mozzarella"] = 1,
                    ["telhack"] = 1,
                    ["jewels"] = 1,
                    ["money"] = {300, 1150},
                    ["kinder"] = 1,
                    ["weapon_molotov"] = 1,
                    ["ammo-9"] = {11, 59},
                    ["vinblancbar"] = 1,
                    ["fishingrod"] = 1,
                    ["pochondebeuh"] = 1,
                    ["lockpick"] = 1,
                    ["pochoncoke"] = 1,
                    ["meth_pooch"] = 1,
                }
            }, 
            [2] = {
                time = 10, 
                coords = vector3(345.30035400391, -996.89947509766, -99.196220397949), 
                randomItem = true,
                items = {
                    ["black_money"] = {599, 1202},
                    ["energy"] = 1,
                    ["cigarette"] = 1,
                    ["cartebijouterie"] = 1,
                    ["burger"] = 1,
                    ["bread"] = 1,
                    ["menubestof"] = 1,
                    ["wrapchevre"] = 1,
                    ["orangina"] = 1,
                    ["schweppes"] = 1,
                    ["cristaline"] = 1,
                    ["mms"] = 1,
                    ["sandwichtriangle"] = 1,
                    ["saucisson"] = 1,
                    ["vodka"] = 1,
                    ["energy"] = 1,
                    ["mojito"] = 1,
                    ["mozzarella"] = 1,
                    ["telhack"] = 1,
                    ["jewels"] = 1,
                    ["money"] = {300, 1150},
                    ["kinder"] = 1,
                    ["weapon_molotov"] = 1,
                    ["ammo-9"] = {11, 59},
                    ["vinblancbar"] = 1,
                    ["fishingrod"] = 1,
                    ["pochondebeuh"] = 1,
                    ["lockpick"] = 1,
                    ["pochoncoke"] = 1,
                    ["meth_pooch"] = 1,
                }
            }, 
            [3] = {
                time = 10, 
                coords = vector3(345.34729003906, -994.37469482422, -99.196220397949), 
                randomItem = true,
                items = {
                    ["black_money"] = {599, 1202},
                }
            }, 
            [4] = {
                time = 10, 
                coords = vector3(342.14682006836, -1003.2014160156, -99.196220397949), 
                randomItem = true,
                items = {
                    ["black_money"] = {599, 1202},
                }
            }, 
            [5] = {
                time = 10, 
                coords = vector3(338.21282958984, -994.93927001953, -99.196220397949), 
                randomItem = true,
                items = {
                    ["black_money"] = {599, 1202},
                }
            }, 
            [6] = {
                time = 10, 
                coords = vector3(350.6774, -993.7347, -99.19615),
                randomItem = true,
                items = {
                    ["black_money"] = {599, 1202},
                }
            }, 
            [7] = {
                time = 10, 
                coords = vector3(351.2581, -999.1771, -99.19614), 
                randomItem = true,
                items = {
                    ["black_money"] = {599, 1202},
                }
            },
        }, 
        SkillCheck = { -- Interaction to enter
            difficulty = { "easy", "easy", "easy", "easy" }, 
            keys = { "Z", "Q", "S", "D" }
        },
        AnimationEntry = { -- Animation to enter
            dict = "mp_arresting", 
            clip = "a_uncuff"
        },
        AnimationRob = { -- Interaction to steal items
            dict = "mp_arresting", 
            clip = "a_uncuff"
        },
        RequiredItemForRob = { -- Item required to complete the heist
            ["lockpick"] = 1
        },
        cooldownRob = 7200, -- Cooldown to re-burgle the house (seconds)
        cooldownPlayer = 7200, -- Cooldown so the player can do a heist (seconds, nil = disabled)
        Alert = { -- Configuring lspd Alerts
            state = true, -- Enable or disabled
            timeAfterEntry = 5, -- How long before the notification will be sent after entry (seconds)
            listJob = { -- List job for alert
                "police",
                "gn"
            }
        }, 
        AccessLSPD = {
            {
                job = "police", -- Name job
                requiredItem = nil -- Required item to enter (nil = item disabled)
            },
            {
                job = "gn", -- Name job
                requiredItem = nil -- Required item to enter (nil = item disabled)
            },
        }
    }, 
    {
        PositionEntry = vector4(906.582275, -489.966278, 59.436260, 249.2951), -- Position for entering the house vec3(906.582275, -489.966278, 59.436260)
        PositionInterior = vector4(346.49142456055, -1013.0520019531, -99.196220397949, 357.85238647461), -- Interior position
        PositionObject = { -- Position of objects to be stolen
            [1] = {
                time = 10, -- Time to retrieve the item (seconds)
                coords = vector3(346.17364501953, -1001.7052001953, -99.196220397949), -- Position of interaction
                randomItem = true, -- If you want there to be 1 element per list otherwise the whole list
                items = { -- List of items and quantity
                    ["black_money"] = {599, 1202},
                    ["energy"] = 1,
                    ["cigarette"] = 1,
                    ["cartebanque"] = 1,
                    ["burger"] = 1,
                    ["bread"] = 1,
                    ["menubestof"] = 1,
                    ["wrapchevre"] = 1,
                    ["orangina"] = 1,
                    ["schweppes"] = 1,
                    ["cristaline"] = 1,
                    ["mms"] = 1,
                    ["sandwichtriangle"] = 1,
                    ["saucisson"] = 1,
                    ["vodka"] = 1,
                    ["energy"] = 1,
                    ["mojito"] = 1,
                    ["mozzarella"] = 1,
                    ["telhack"] = 1,
                    ["jewels"] = 1,
                    ["money"] = {300, 1150},
                    ["kinder"] = 1,
                    ["weapon_molotov"] = 1,
                    ["ammo-9"] = {11, 59},
                    ["vinblancbar"] = 1,
                    ["fishingrod"] = 1,
                    ["pochondebeuh"] = 1,
                    ["lockpick"] = 1,
                    ["pochoncoke"] = 1,
                    ["meth_pooch"] = 1,
                }
            }, 
            [2] = {
                time = 10, 
                coords = vector3(345.30035400391, -996.89947509766, -99.196220397949), 
                randomItem = true,
                items = {
                    ["black_money"] = {599, 1202},
                    ["energy"] = 1,
                    ["cigarette"] = 1,
                    ["cartebijouterie"] = 1,
                    ["burger"] = 1,
                    ["bread"] = 1,
                    ["menubestof"] = 1,
                    ["wrapchevre"] = 1,
                    ["orangina"] = 1,
                    ["schweppes"] = 1,
                    ["cristaline"] = 1,
                    ["mms"] = 1,
                    ["sandwichtriangle"] = 1,
                    ["saucisson"] = 1,
                    ["vodka"] = 1,
                    ["energy"] = 1,
                    ["mojito"] = 1,
                    ["mozzarella"] = 1,
                    ["telhack"] = 1,
                    ["jewels"] = 1,
                    ["money"] = {300, 1150},
                    ["kinder"] = 1,
                    ["weapon_molotov"] = 1,
                    ["ammo-9"] = {11, 59},
                    ["vinblancbar"] = 1,
                    ["fishingrod"] = 1,
                    ["pochondebeuh"] = 1,
                    ["lockpick"] = 1,
                    ["pochoncoke"] = 1,
                    ["meth_pooch"] = 1,
                }
            }, 
            [3] = {
                time = 10, 
                coords = vector3(345.34729003906, -994.37469482422, -99.196220397949), 
                randomItem = true,
                items = {
                    ["black_money"] = {599, 1202},
                }
            }, 
            [4] = {
                time = 10, 
                coords = vector3(342.14682006836, -1003.2014160156, -99.196220397949), 
                randomItem = true,
                items = {
                    ["black_money"] = {599, 1202},
                }
            }, 
            [5] = {
                time = 10, 
                coords = vector3(338.21282958984, -994.93927001953, -99.196220397949), 
                randomItem = true,
                items = {
                    ["black_money"] = {599, 1202},
                }
            }, 
            [6] = {
                time = 10, 
                coords = vector3(350.6774, -993.7347, -99.19615),
                randomItem = true,
                items = {
                    ["black_money"] = {599, 1202},
                }
            }, 
            [7] = {
                time = 10, 
                coords = vector3(351.2581, -999.1771, -99.19614), 
                randomItem = true,
                items = {
                    ["black_money"] = {599, 1202},
                }
            },
        }, 
        SkillCheck = { -- Interaction to enter
            difficulty = { "easy", "easy", "easy", "easy" }, 
            keys = { "Z", "Q", "S", "D" }
        },
        AnimationEntry = { -- Animation to enter
            dict = "mp_arresting", 
            clip = "a_uncuff"
        },
        AnimationRob = { -- Interaction to steal items
            dict = "mp_arresting", 
            clip = "a_uncuff"
        },
        RequiredItemForRob = { -- Item required to complete the heist
            ["lockpick"] = 1
        },
        cooldownRob = 7200, -- Cooldown to re-burgle the house (seconds)
        cooldownPlayer = 7200, -- Cooldown so the player can do a heist (seconds, nil = disabled)
        Alert = { -- Configuring lspd Alerts
            state = true, -- Enable or disabled
            timeAfterEntry = 5, -- How long before the notification will be sent after entry (seconds)
            listJob = { -- List job for alert
                "police",
                "gn"
            }
        }, 
        AccessLSPD = {
            {
                job = "police", -- Name job
                requiredItem = nil -- Required item to enter (nil = item disabled)
            },
            {
                job = "gn", -- Name job
                requiredItem = nil -- Required item to enter (nil = item disabled)
            },
        }
    }, 
    {
        PositionEntry = vector4(878.505859, -497.882202, 58.093346, 163.6550), -- Position for entering the house vec3(878.505859, -497.882202, 58.093346)
        PositionInterior = vector4(346.49142456055, -1013.0520019531, -99.196220397949, 357.85238647461), -- Interior position
        PositionObject = { -- Position of objects to be stolen
            [1] = {
                time = 10, -- Time to retrieve the item (seconds)
                coords = vector3(346.17364501953, -1001.7052001953, -99.196220397949), -- Position of interaction
                randomItem = true, -- If you want there to be 1 element per list otherwise the whole list
                items = { -- List of items and quantity
                    ["black_money"] = {599, 1202},
                    ["energy"] = 1,
                    ["cigarette"] = 1,
                    ["cartebanque"] = 1,
                    ["burger"] = 1,
                    ["bread"] = 1,
                    ["menubestof"] = 1,
                    ["wrapchevre"] = 1,
                    ["orangina"] = 1,
                    ["schweppes"] = 1,
                    ["cristaline"] = 1,
                    ["mms"] = 1,
                    ["sandwichtriangle"] = 1,
                    ["saucisson"] = 1,
                    ["vodka"] = 1,
                    ["energy"] = 1,
                    ["mojito"] = 1,
                    ["mozzarella"] = 1,
                    ["telhack"] = 1,
                    ["jewels"] = 1,
                    ["money"] = {300, 1150},
                    ["kinder"] = 1,
                    ["weapon_molotov"] = 1,
                    ["ammo-9"] = {11, 59},
                    ["vinblancbar"] = 1,
                    ["fishingrod"] = 1,
                    ["pochondebeuh"] = 1,
                    ["lockpick"] = 1,
                    ["pochoncoke"] = 1,
                    ["meth_pooch"] = 1,
                }
            }, 
            [2] = {
                time = 10, 
                coords = vector3(345.30035400391, -996.89947509766, -99.196220397949), 
                randomItem = true,
                items = {
                    ["black_money"] = {599, 1202},
                    ["energy"] = 1,
                    ["cigarette"] = 1,
                    ["cartebijouterie"] = 1,
                    ["burger"] = 1,
                    ["bread"] = 1,
                    ["menubestof"] = 1,
                    ["wrapchevre"] = 1,
                    ["orangina"] = 1,
                    ["schweppes"] = 1,
                    ["cristaline"] = 1,
                    ["mms"] = 1,
                    ["sandwichtriangle"] = 1,
                    ["saucisson"] = 1,
                    ["vodka"] = 1,
                    ["energy"] = 1,
                    ["mojito"] = 1,
                    ["mozzarella"] = 1,
                    ["telhack"] = 1,
                    ["jewels"] = 1,
                    ["money"] = {300, 1150},
                    ["kinder"] = 1,
                    ["weapon_molotov"] = 1,
                    ["ammo-9"] = {11, 59},
                    ["vinblancbar"] = 1,
                    ["fishingrod"] = 1,
                    ["pochondebeuh"] = 1,
                    ["lockpick"] = 1,
                    ["pochoncoke"] = 1,
                    ["meth_pooch"] = 1,
                }
            }, 
            [3] = {
                time = 10, 
                coords = vector3(345.34729003906, -994.37469482422, -99.196220397949), 
                randomItem = true,
                items = {
                    ["black_money"] = {599, 1202},
                }
            }, 
            [4] = {
                time = 10, 
                coords = vector3(342.14682006836, -1003.2014160156, -99.196220397949), 
                randomItem = true,
                items = {
                    ["black_money"] = {599, 1202},
                }
            }, 
            [5] = {
                time = 10, 
                coords = vector3(338.21282958984, -994.93927001953, -99.196220397949), 
                randomItem = true,
                items = {
                    ["black_money"] = {599, 1202},
                }
            }, 
            [6] = {
                time = 10, 
                coords = vector3(350.6774, -993.7347, -99.19615),
                randomItem = true,
                items = {
                    ["black_money"] = {599, 1202},
                }
            }, 
            [7] = {
                time = 10, 
                coords = vector3(351.2581, -999.1771, -99.19614), 
                randomItem = true,
                items = {
                    ["black_money"] = {599, 1202},
                }
            },
        }, 
        SkillCheck = { -- Interaction to enter
            difficulty = { "easy", "easy", "easy", "easy" }, 
            keys = { "Z", "Q", "S", "D" }
        },
        AnimationEntry = { -- Animation to enter
            dict = "mp_arresting", 
            clip = "a_uncuff"
        },
        AnimationRob = { -- Interaction to steal items
            dict = "mp_arresting", 
            clip = "a_uncuff"
        },
        RequiredItemForRob = { -- Item required to complete the heist
            ["lockpick"] = 1
        },
        cooldownRob = 7200, -- Cooldown to re-burgle the house (seconds)
        cooldownPlayer = 7200, -- Cooldown so the player can do a heist (seconds, nil = disabled)
        Alert = { -- Configuring lspd Alerts
            state = true, -- Enable or disabled
            timeAfterEntry = 5, -- How long before the notification will be sent after entry (seconds)
            listJob = { -- List job for alert
                "police",
                "gn"
            }
        }, 
        AccessLSPD = {
            {
                job = "police", -- Name job
                requiredItem = nil -- Required item to enter (nil = item disabled)
            },
            {
                job = "gn", -- Name job
                requiredItem = nil -- Required item to enter (nil = item disabled)
            },
        }
    }, 
    {
        PositionEntry = vector4(861.692139, -509.018707, 57.719837, 160.8278), -- Position for entering the house vec3(861.692139, -509.018707, 57.719837)
        PositionInterior = vector4(346.49142456055, -1013.0520019531, -99.196220397949, 357.85238647461), -- Interior position
        PositionObject = { -- Position of objects to be stolen
            [1] = {
                time = 10, -- Time to retrieve the item (seconds)
                coords = vector3(346.17364501953, -1001.7052001953, -99.196220397949), -- Position of interaction
                randomItem = true, -- If you want there to be 1 element per list otherwise the whole list
                items = { -- List of items and quantity
                    ["black_money"] = {599, 1202},
                    ["energy"] = 1,
                    ["cigarette"] = 1,
                    ["cartebanque"] = 1,
                    ["burger"] = 1,
                    ["bread"] = 1,
                    ["menubestof"] = 1,
                    ["wrapchevre"] = 1,
                    ["orangina"] = 1,
                    ["schweppes"] = 1,
                    ["cristaline"] = 1,
                    ["mms"] = 1,
                    ["sandwichtriangle"] = 1,
                    ["saucisson"] = 1,
                    ["vodka"] = 1,
                    ["energy"] = 1,
                    ["mojito"] = 1,
                    ["mozzarella"] = 1,
                    ["telhack"] = 1,
                    ["jewels"] = 1,
                    ["money"] = {300, 1150},
                    ["kinder"] = 1,
                    ["weapon_molotov"] = 1,
                    ["ammo-9"] = {11, 59},
                    ["vinblancbar"] = 1,
                    ["fishingrod"] = 1,
                    ["pochondebeuh"] = 1,
                    ["lockpick"] = 1,
                    ["pochoncoke"] = 1,
                    ["meth_pooch"] = 1,
                }
            }, 
            [2] = {
                time = 10, 
                coords = vector3(345.30035400391, -996.89947509766, -99.196220397949), 
                randomItem = true,
                items = {
                    ["black_money"] = {599, 1202},
                    ["energy"] = 1,
                    ["cigarette"] = 1,
                    ["cartebijouterie"] = 1,
                    ["burger"] = 1,
                    ["bread"] = 1,
                    ["menubestof"] = 1,
                    ["wrapchevre"] = 1,
                    ["orangina"] = 1,
                    ["schweppes"] = 1,
                    ["cristaline"] = 1,
                    ["mms"] = 1,
                    ["sandwichtriangle"] = 1,
                    ["saucisson"] = 1,
                    ["vodka"] = 1,
                    ["energy"] = 1,
                    ["mojito"] = 1,
                    ["mozzarella"] = 1,
                    ["telhack"] = 1,
                    ["jewels"] = 1,
                    ["money"] = {300, 1150},
                    ["kinder"] = 1,
                    ["weapon_molotov"] = 1,
                    ["ammo-9"] = {11, 59},
                    ["vinblancbar"] = 1,
                    ["fishingrod"] = 1,
                    ["pochondebeuh"] = 1,
                    ["lockpick"] = 1,
                    ["pochoncoke"] = 1,
                    ["meth_pooch"] = 1,
                }
            }, 
            [3] = {
                time = 10, 
                coords = vector3(345.34729003906, -994.37469482422, -99.196220397949), 
                randomItem = true,
                items = {
                    ["black_money"] = {599, 1202},
                }
            }, 
            [4] = {
                time = 10, 
                coords = vector3(342.14682006836, -1003.2014160156, -99.196220397949), 
                randomItem = true,
                items = {
                    ["black_money"] = {599, 1202},
                }
            }, 
            [5] = {
                time = 10, 
                coords = vector3(338.21282958984, -994.93927001953, -99.196220397949), 
                randomItem = true,
                items = {
                    ["black_money"] = {599, 1202},
                }
            }, 
            [6] = {
                time = 10, 
                coords = vector3(350.6774, -993.7347, -99.19615),
                randomItem = true,
                items = {
                    ["black_money"] = {599, 1202},
                }
            }, 
            [7] = {
                time = 10, 
                coords = vector3(351.2581, -999.1771, -99.19614), 
                randomItem = true,
                items = {
                    ["black_money"] = {599, 1202},
                }
            },
        }, 
        SkillCheck = { -- Interaction to enter
            difficulty = { "easy", "easy", "easy", "easy" }, 
            keys = { "Z", "Q", "S", "D" }
        },
        AnimationEntry = { -- Animation to enter
            dict = "mp_arresting", 
            clip = "a_uncuff"
        },
        AnimationRob = { -- Interaction to steal items
            dict = "mp_arresting", 
            clip = "a_uncuff"
        },
        RequiredItemForRob = { -- Item required to complete the heist
            ["lockpick"] = 1
        },
        cooldownRob = 7200, -- Cooldown to re-burgle the house (seconds)
        cooldownPlayer = 7200, -- Cooldown so the player can do a heist (seconds, nil = disabled)
        Alert = { -- Configuring lspd Alerts
            state = true, -- Enable or disabled
            timeAfterEntry = 5, -- How long before the notification will be sent after entry (seconds)
            listJob = { -- List job for alert
                "police",
                "gn"
            }
        }, 
        AccessLSPD = {
            {
                job = "police", -- Name job
                requiredItem = nil -- Required item to enter (nil = item disabled)
            },
            {
                job = "gn", -- Name job
                requiredItem = nil -- Required item to enter (nil = item disabled)
            },
        }
    }, 
    {
        PositionEntry = vector4(850.842285, -532.551331, 57.925331, 252.0432), -- Position for entering the house vec3(850.842285, -532.551331, 57.925331)
        PositionInterior = vector4(346.49142456055, -1013.0520019531, -99.196220397949, 357.85238647461), -- Interior position
        PositionObject = { -- Position of objects to be stolen
            [1] = {
                time = 10, -- Time to retrieve the item (seconds)
                coords = vector3(346.17364501953, -1001.7052001953, -99.196220397949), -- Position of interaction
                randomItem = true, -- If you want there to be 1 element per list otherwise the whole list
                items = { -- List of items and quantity
                    ["black_money"] = {599, 1202},
                    ["energy"] = 1,
                    ["cigarette"] = 1,
                    ["cartebanque"] = 1,
                    ["burger"] = 1,
                    ["bread"] = 1,
                    ["menubestof"] = 1,
                    ["wrapchevre"] = 1,
                    ["orangina"] = 1,
                    ["schweppes"] = 1,
                    ["cristaline"] = 1,
                    ["mms"] = 1,
                    ["sandwichtriangle"] = 1,
                    ["saucisson"] = 1,
                    ["vodka"] = 1,
                    ["energy"] = 1,
                    ["mojito"] = 1,
                    ["mozzarella"] = 1,
                    ["telhack"] = 1,
                    ["jewels"] = 1,
                    ["money"] = {300, 1150},
                    ["kinder"] = 1,
                    ["weapon_molotov"] = 1,
                    ["ammo-9"] = {11, 59},
                    ["vinblancbar"] = 1,
                    ["fishingrod"] = 1,
                    ["pochondebeuh"] = 1,
                    ["lockpick"] = 1,
                    ["pochoncoke"] = 1,
                    ["meth_pooch"] = 1,
                }
            }, 
            [2] = {
                time = 10, 
                coords = vector3(345.30035400391, -996.89947509766, -99.196220397949), 
                randomItem = true,
                items = {
                    ["black_money"] = {599, 1202},
                    ["energy"] = 1,
                    ["cigarette"] = 1,
                    ["cartebijouterie"] = 1,
                    ["burger"] = 1,
                    ["bread"] = 1,
                    ["menubestof"] = 1,
                    ["wrapchevre"] = 1,
                    ["orangina"] = 1,
                    ["schweppes"] = 1,
                    ["cristaline"] = 1,
                    ["mms"] = 1,
                    ["sandwichtriangle"] = 1,
                    ["saucisson"] = 1,
                    ["vodka"] = 1,
                    ["energy"] = 1,
                    ["mojito"] = 1,
                    ["mozzarella"] = 1,
                    ["telhack"] = 1,
                    ["jewels"] = 1,
                    ["money"] = {300, 1150},
                    ["kinder"] = 1,
                    ["weapon_molotov"] = 1,
                    ["ammo-9"] = {11, 59},
                    ["vinblancbar"] = 1,
                    ["fishingrod"] = 1,
                    ["pochondebeuh"] = 1,
                    ["lockpick"] = 1,
                    ["pochoncoke"] = 1,
                    ["meth_pooch"] = 1,
                }
            }, 
            [3] = {
                time = 10, 
                coords = vector3(345.34729003906, -994.37469482422, -99.196220397949), 
                randomItem = true,
                items = {
                    ["black_money"] = {599, 1202},
                }
            }, 
            [4] = {
                time = 10, 
                coords = vector3(342.14682006836, -1003.2014160156, -99.196220397949), 
                randomItem = true,
                items = {
                    ["black_money"] = {599, 1202},
                }
            }, 
            [5] = {
                time = 10, 
                coords = vector3(338.21282958984, -994.93927001953, -99.196220397949), 
                randomItem = true,
                items = {
                    ["black_money"] = {599, 1202},
                }
            }, 
            [6] = {
                time = 10, 
                coords = vector3(350.6774, -993.7347, -99.19615),
                randomItem = true,
                items = {
                    ["black_money"] = {599, 1202},
                }
            }, 
            [7] = {
                time = 10, 
                coords = vector3(351.2581, -999.1771, -99.19614), 
                randomItem = true,
                items = {
                    ["black_money"] = {599, 1202},
                }
            },
        }, 
        SkillCheck = { -- Interaction to enter
            difficulty = { "easy", "easy", "easy", "easy" }, 
            keys = { "Z", "Q", "S", "D" }
        },
        AnimationEntry = { -- Animation to enter
            dict = "mp_arresting", 
            clip = "a_uncuff"
        },
        AnimationRob = { -- Interaction to steal items
            dict = "mp_arresting", 
            clip = "a_uncuff"
        },
        RequiredItemForRob = { -- Item required to complete the heist
            ["lockpick"] = 1
        },
        cooldownRob = 7200, -- Cooldown to re-burgle the house (seconds)
        cooldownPlayer = 7200, -- Cooldown so the player can do a heist (seconds, nil = disabled)
        Alert = { -- Configuring lspd Alerts
            state = true, -- Enable or disabled
            timeAfterEntry = 5, -- How long before the notification will be sent after entry (seconds)
            listJob = { -- List job for alert
                "police",
                "gn"
            }
        }, 
        AccessLSPD = {
            {
                job = "police", -- Name job
                requiredItem = nil -- Required item to enter (nil = item disabled)
            },
            {
                job = "gn", -- Name job
                requiredItem = nil -- Required item to enter (nil = item disabled)
            },
        }
    }, 
    {
        PositionEntry = vector4(893.011475, -540.739380, 58.506527, 252.3785), -- Position for entering the house vec3(893.011475, -540.739380, 58.506527)
        PositionInterior = vector4(346.49142456055, -1013.0520019531, -99.196220397949, 357.85238647461), -- Interior position
        PositionObject = { -- Position of objects to be stolen
            [1] = {
                time = 10, -- Time to retrieve the item (seconds)
                coords = vector3(346.17364501953, -1001.7052001953, -99.196220397949), -- Position of interaction
                randomItem = true, -- If you want there to be 1 element per list otherwise the whole list
                items = { -- List of items and quantity
                    ["black_money"] = {599, 1202},
                    ["energy"] = 1,
                    ["cigarette"] = 1,
                    ["cartebanque"] = 1,
                    ["burger"] = 1,
                    ["bread"] = 1,
                    ["menubestof"] = 1,
                    ["wrapchevre"] = 1,
                    ["orangina"] = 1,
                    ["schweppes"] = 1,
                    ["cristaline"] = 1,
                    ["mms"] = 1,
                    ["sandwichtriangle"] = 1,
                    ["saucisson"] = 1,
                    ["vodka"] = 1,
                    ["energy"] = 1,
                    ["mojito"] = 1,
                    ["mozzarella"] = 1,
                    ["telhack"] = 1,
                    ["jewels"] = 1,
                    ["money"] = {300, 1150},
                    ["kinder"] = 1,
                    ["weapon_molotov"] = 1,
                    ["ammo-9"] = {11, 59},
                    ["vinblancbar"] = 1,
                    ["fishingrod"] = 1,
                    ["pochondebeuh"] = 1,
                    ["lockpick"] = 1,
                    ["pochoncoke"] = 1,
                    ["meth_pooch"] = 1,
                }
            }, 
            [2] = {
                time = 10, 
                coords = vector3(345.30035400391, -996.89947509766, -99.196220397949), 
                randomItem = true,
                items = {
                    ["black_money"] = {599, 1202},
                    ["energy"] = 1,
                    ["cigarette"] = 1,
                    ["cartebijouterie"] = 1,
                    ["burger"] = 1,
                    ["bread"] = 1,
                    ["menubestof"] = 1,
                    ["wrapchevre"] = 1,
                    ["orangina"] = 1,
                    ["schweppes"] = 1,
                    ["cristaline"] = 1,
                    ["mms"] = 1,
                    ["sandwichtriangle"] = 1,
                    ["saucisson"] = 1,
                    ["vodka"] = 1,
                    ["energy"] = 1,
                    ["mojito"] = 1,
                    ["mozzarella"] = 1,
                    ["telhack"] = 1,
                    ["jewels"] = 1,
                    ["money"] = {300, 1150},
                    ["kinder"] = 1,
                    ["weapon_molotov"] = 1,
                    ["ammo-9"] = {11, 59},
                    ["vinblancbar"] = 1,
                    ["fishingrod"] = 1,
                    ["pochondebeuh"] = 1,
                    ["lockpick"] = 1,
                    ["pochoncoke"] = 1,
                    ["meth_pooch"] = 1,
                }
            }, 
            [3] = {
                time = 10, 
                coords = vector3(345.34729003906, -994.37469482422, -99.196220397949), 
                randomItem = true,
                items = {
                    ["black_money"] = {599, 1202},
                }
            }, 
            [4] = {
                time = 10, 
                coords = vector3(342.14682006836, -1003.2014160156, -99.196220397949), 
                randomItem = true,
                items = {
                    ["black_money"] = {599, 1202},
                }
            }, 
            [5] = {
                time = 10, 
                coords = vector3(338.21282958984, -994.93927001953, -99.196220397949), 
                randomItem = true,
                items = {
                    ["black_money"] = {599, 1202},
                }
            }, 
            [6] = {
                time = 10, 
                coords = vector3(350.6774, -993.7347, -99.19615),
                randomItem = true,
                items = {
                    ["black_money"] = {599, 1202},
                }
            }, 
            [7] = {
                time = 10, 
                coords = vector3(351.2581, -999.1771, -99.19614), 
                randomItem = true,
                items = {
                    ["black_money"] = {599, 1202},
                }
            },
        }, 
        SkillCheck = { -- Interaction to enter
            difficulty = { "easy", "easy", "easy", "easy" }, 
            keys = { "Z", "Q", "S", "D" }
        },
        AnimationEntry = { -- Animation to enter
            dict = "mp_arresting", 
            clip = "a_uncuff"
        },
        AnimationRob = { -- Interaction to steal items
            dict = "mp_arresting", 
            clip = "a_uncuff"
        },
        RequiredItemForRob = { -- Item required to complete the heist
            ["lockpick"] = 1
        },
        cooldownRob = 7200, -- Cooldown to re-burgle the house (seconds)
        cooldownPlayer = 7200, -- Cooldown so the player can do a heist (seconds, nil = disabled)
        Alert = { -- Configuring lspd Alerts
            state = true, -- Enable or disabled
            timeAfterEntry = 5, -- How long before the notification will be sent after entry (seconds)
            listJob = { -- List job for alert
                "police",
                "gn"
            }
        }, 
        AccessLSPD = {
            {
                job = "police", -- Name job
                requiredItem = nil -- Required item to enter (nil = item disabled)
            },
            {
                job = "gn", -- Name job
                requiredItem = nil -- Required item to enter (nil = item disabled)
            },
        }
    }, 

    {
        PositionEntry = vector4(924.390442, -526.021240, 59.791092, 251.4656), -- Position for entering the house vec3(924.390442, -526.021240, 59.791092)
        PositionInterior = vector4(346.49142456055, -1013.0520019531, -99.196220397949, 357.85238647461), -- Interior position
        PositionObject = { -- Position of objects to be stolen
            [1] = {
                time = 10, -- Time to retrieve the item (seconds)
                coords = vector3(346.17364501953, -1001.7052001953, -99.196220397949), -- Position of interaction
                randomItem = true, -- If you want there to be 1 element per list otherwise the whole list
                items = { -- List of items and quantity
                    ["black_money"] = {599, 1202},
                    ["energy"] = 1,
                    ["cigarette"] = 1,
                    ["cartebanque"] = 1,
                    ["burger"] = 1,
                    ["bread"] = 1,
                    ["menubestof"] = 1,
                    ["wrapchevre"] = 1,
                    ["orangina"] = 1,
                    ["schweppes"] = 1,
                    ["cristaline"] = 1,
                    ["mms"] = 1,
                    ["sandwichtriangle"] = 1,
                    ["saucisson"] = 1,
                    ["vodka"] = 1,
                    ["energy"] = 1,
                    ["mojito"] = 1,
                    ["mozzarella"] = 1,
                    ["telhack"] = 1,
                    ["jewels"] = 1,
                    ["money"] = {300, 1150},
                    ["kinder"] = 1,
                    ["weapon_molotov"] = 1,
                    ["ammo-9"] = {11, 59},
                    ["vinblancbar"] = 1,
                    ["fishingrod"] = 1,
                    ["pochondebeuh"] = 1,
                    ["lockpick"] = 1,
                    ["pochoncoke"] = 1,
                    ["meth_pooch"] = 1,
                }
            }, 
            [2] = {
                time = 10, 
                coords = vector3(345.30035400391, -996.89947509766, -99.196220397949), 
                randomItem = true,
                items = {
                    ["black_money"] = {599, 1202},
                    ["energy"] = 1,
                    ["cigarette"] = 1,
                    ["cartebijouterie"] = 1,
                    ["burger"] = 1,
                    ["bread"] = 1,
                    ["menubestof"] = 1,
                    ["wrapchevre"] = 1,
                    ["orangina"] = 1,
                    ["schweppes"] = 1,
                    ["cristaline"] = 1,
                    ["mms"] = 1,
                    ["sandwichtriangle"] = 1,
                    ["saucisson"] = 1,
                    ["vodka"] = 1,
                    ["energy"] = 1,
                    ["mojito"] = 1,
                    ["mozzarella"] = 1,
                    ["telhack"] = 1,
                    ["jewels"] = 1,
                    ["money"] = {300, 1150},
                    ["kinder"] = 1,
                    ["weapon_molotov"] = 1,
                    ["ammo-9"] = {11, 59},
                    ["vinblancbar"] = 1,
                    ["fishingrod"] = 1,
                    ["pochondebeuh"] = 1,
                    ["lockpick"] = 1,
                    ["pochoncoke"] = 1,
                    ["meth_pooch"] = 1,
                }
            }, 
            [3] = {
                time = 10, 
                coords = vector3(345.34729003906, -994.37469482422, -99.196220397949), 
                randomItem = true,
                items = {
                    ["black_money"] = {599, 1202},
                }
            }, 
            [4] = {
                time = 10, 
                coords = vector3(342.14682006836, -1003.2014160156, -99.196220397949), 
                randomItem = true,
                items = {
                    ["black_money"] = {599, 1202},
                }
            }, 
            [5] = {
                time = 10, 
                coords = vector3(338.21282958984, -994.93927001953, -99.196220397949), 
                randomItem = true,
                items = {
                    ["black_money"] = {599, 1202},
                }
            }, 
            [6] = {
                time = 10, 
                coords = vector3(350.6774, -993.7347, -99.19615),
                randomItem = true,
                items = {
                    ["black_money"] = {599, 1202},
                }
            }, 
            [7] = {
                time = 10, 
                coords = vector3(351.2581, -999.1771, -99.19614), 
                randomItem = true,
                items = {
                    ["black_money"] = {599, 1202},
                }
            },
        }, 
        SkillCheck = { -- Interaction to enter
            difficulty = { "easy", "easy", "easy", "easy" }, 
            keys = { "Z", "Q", "S", "D" }
        },
        AnimationEntry = { -- Animation to enter
            dict = "mp_arresting", 
            clip = "a_uncuff"
        },
        AnimationRob = { -- Interaction to steal items
            dict = "mp_arresting", 
            clip = "a_uncuff"
        },
        RequiredItemForRob = { -- Item required to complete the heist
            ["lockpick"] = 1
        },
        cooldownRob = 7200, -- Cooldown to re-burgle the house (seconds)
        cooldownPlayer = 7200, -- Cooldown so the player can do a heist (seconds, nil = disabled)
        Alert = { -- Configuring lspd Alerts
            state = true, -- Enable or disabled
            timeAfterEntry = 5, -- How long before the notification will be sent after entry (seconds)
            listJob = { -- List job for alert
                "police",
                "gn"
            }
        }, 
        AccessLSPD = {
            {
                job = "police", -- Name job
                requiredItem = nil -- Required item to enter (nil = item disabled)
            },
            {
                job = "gn", -- Name job
                requiredItem = nil -- Required item to enter (nil = item disabled)
            },
        }
    }, 
    {
        PositionEntry = vector4(946.074829, -518.769592, 60.625515, 245.2218), -- Position for entering the house vec3(946.074829, -518.769592, 60.625515)
        PositionInterior = vector4(346.49142456055, -1013.0520019531, -99.196220397949, 357.85238647461), -- Interior position
        PositionObject = { -- Position of objects to be stolen
            [1] = {
                time = 10, -- Time to retrieve the item (seconds)
                coords = vector3(346.17364501953, -1001.7052001953, -99.196220397949), -- Position of interaction
                randomItem = true, -- If you want there to be 1 element per list otherwise the whole list
                items = { -- List of items and quantity
                    ["black_money"] = {599, 1202},
                    ["energy"] = 1,
                    ["cigarette"] = 1,
                    ["cartebanque"] = 1,
                    ["burger"] = 1,
                    ["bread"] = 1,
                    ["menubestof"] = 1,
                    ["wrapchevre"] = 1,
                    ["orangina"] = 1,
                    ["schweppes"] = 1,
                    ["cristaline"] = 1,
                    ["mms"] = 1,
                    ["sandwichtriangle"] = 1,
                    ["saucisson"] = 1,
                    ["vodka"] = 1,
                    ["energy"] = 1,
                    ["mojito"] = 1,
                    ["mozzarella"] = 1,
                    ["telhack"] = 1,
                    ["jewels"] = 1,
                    ["money"] = {300, 1150},
                    ["kinder"] = 1,
                    ["weapon_molotov"] = 1,
                    ["ammo-9"] = {11, 59},
                    ["vinblancbar"] = 1,
                    ["fishingrod"] = 1,
                    ["pochondebeuh"] = 1,
                    ["lockpick"] = 1,
                    ["pochoncoke"] = 1,
                    ["meth_pooch"] = 1,
                }
            }, 
            [2] = {
                time = 10, 
                coords = vector3(345.30035400391, -996.89947509766, -99.196220397949), 
                randomItem = true,
                items = {
                    ["black_money"] = {599, 1202},
                    ["energy"] = 1,
                    ["cigarette"] = 1,
                    ["cartebijouterie"] = 1,
                    ["burger"] = 1,
                    ["bread"] = 1,
                    ["menubestof"] = 1,
                    ["wrapchevre"] = 1,
                    ["orangina"] = 1,
                    ["schweppes"] = 1,
                    ["cristaline"] = 1,
                    ["mms"] = 1,
                    ["sandwichtriangle"] = 1,
                    ["saucisson"] = 1,
                    ["vodka"] = 1,
                    ["energy"] = 1,
                    ["mojito"] = 1,
                    ["mozzarella"] = 1,
                    ["telhack"] = 1,
                    ["jewels"] = 1,
                    ["money"] = {300, 1150},
                    ["kinder"] = 1,
                    ["weapon_molotov"] = 1,
                    ["ammo-9"] = {11, 59},
                    ["vinblancbar"] = 1,
                    ["fishingrod"] = 1,
                    ["pochondebeuh"] = 1,
                    ["lockpick"] = 1,
                    ["pochoncoke"] = 1,
                    ["meth_pooch"] = 1,
                }
            }, 
            [3] = {
                time = 10, 
                coords = vector3(345.34729003906, -994.37469482422, -99.196220397949), 
                randomItem = true,
                items = {
                    ["black_money"] = {599, 1202},
                }
            }, 
            [4] = {
                time = 10, 
                coords = vector3(342.14682006836, -1003.2014160156, -99.196220397949), 
                randomItem = true,
                items = {
                    ["black_money"] = {599, 1202},
                }
            }, 
            [5] = {
                time = 10, 
                coords = vector3(338.21282958984, -994.93927001953, -99.196220397949), 
                randomItem = true,
                items = {
                    ["black_money"] = {599, 1202},
                }
            }, 
            [6] = {
                time = 10, 
                coords = vector3(350.6774, -993.7347, -99.19615),
                randomItem = true,
                items = {
                    ["black_money"] = {599, 1202},
                }
            }, 
            [7] = {
                time = 10, 
                coords = vector3(351.2581, -999.1771, -99.19614), 
                randomItem = true,
                items = {
                    ["black_money"] = {599, 1202},
                }
            },
        }, 
        SkillCheck = { -- Interaction to enter
            difficulty = { "easy", "easy", "easy", "easy" }, 
            keys = { "Z", "Q", "S", "D" }
        },
        AnimationEntry = { -- Animation to enter
            dict = "mp_arresting", 
            clip = "a_uncuff"
        },
        AnimationRob = { -- Interaction to steal items
            dict = "mp_arresting", 
            clip = "a_uncuff"
        },
        RequiredItemForRob = { -- Item required to complete the heist
            ["lockpick"] = 1
        },
        cooldownRob = 7200, -- Cooldown to re-burgle the house (seconds)
        cooldownPlayer = 7200, -- Cooldown so the player can do a heist (seconds, nil = disabled)
        Alert = { -- Configuring lspd Alerts
            state = true, -- Enable or disabled
            timeAfterEntry = 5, -- How long before the notification will be sent after entry (seconds)
            listJob = { -- List job for alert
                "police",
                "gn"
            }
        }, 
        AccessLSPD = {
            {
                job = "police", -- Name job
                requiredItem = nil -- Required item to enter (nil = item disabled)
            },
            {
                job = "gn", -- Name job
                requiredItem = nil -- Required item to enter (nil = item disabled)
            },
        }
    }, 
    {
        PositionEntry = vector4(970.218689, -502.330017, 62.140888, 248.2001), -- Position for entering the house vec3(970.218689, -502.330017, 62.140888)
        PositionInterior = vector4(346.49142456055, -1013.0520019531, -99.196220397949, 357.85238647461), -- Interior position
        PositionObject = { -- Position of objects to be stolen
            [1] = {
                time = 10, -- Time to retrieve the item (seconds)
                coords = vector3(346.17364501953, -1001.7052001953, -99.196220397949), -- Position of interaction
                randomItem = true, -- If you want there to be 1 element per list otherwise the whole list
                items = { -- List of items and quantity
                    ["black_money"] = {599, 1202},
                    ["energy"] = 1,
                    ["cigarette"] = 1,
                    ["cartebanque"] = 1,
                    ["burger"] = 1,
                    ["bread"] = 1,
                    ["menubestof"] = 1,
                    ["wrapchevre"] = 1,
                    ["orangina"] = 1,
                    ["schweppes"] = 1,
                    ["cristaline"] = 1,
                    ["mms"] = 1,
                    ["sandwichtriangle"] = 1,
                    ["saucisson"] = 1,
                    ["vodka"] = 1,
                    ["energy"] = 1,
                    ["mojito"] = 1,
                    ["mozzarella"] = 1,
                    ["telhack"] = 1,
                    ["jewels"] = 1,
                    ["money"] = {300, 1150},
                    ["kinder"] = 1,
                    ["weapon_molotov"] = 1,
                    ["ammo-9"] = {11, 59},
                    ["vinblancbar"] = 1,
                    ["fishingrod"] = 1,
                    ["pochondebeuh"] = 1,
                    ["lockpick"] = 1,
                    ["pochoncoke"] = 1,
                    ["meth_pooch"] = 1,
                }
            }, 
            [2] = {
                time = 10, 
                coords = vector3(345.30035400391, -996.89947509766, -99.196220397949), 
                randomItem = true,
                items = {
                    ["black_money"] = {599, 1202},
                    ["energy"] = 1,
                    ["cigarette"] = 1,
                    ["cartebijouterie"] = 1,
                    ["burger"] = 1,
                    ["bread"] = 1,
                    ["menubestof"] = 1,
                    ["wrapchevre"] = 1,
                    ["orangina"] = 1,
                    ["schweppes"] = 1,
                    ["cristaline"] = 1,
                    ["mms"] = 1,
                    ["sandwichtriangle"] = 1,
                    ["saucisson"] = 1,
                    ["vodka"] = 1,
                    ["energy"] = 1,
                    ["mojito"] = 1,
                    ["mozzarella"] = 1,
                    ["telhack"] = 1,
                    ["jewels"] = 1,
                    ["money"] = {300, 1150},
                    ["kinder"] = 1,
                    ["weapon_molotov"] = 1,
                    ["ammo-9"] = {11, 59},
                    ["vinblancbar"] = 1,
                    ["fishingrod"] = 1,
                    ["pochondebeuh"] = 1,
                    ["lockpick"] = 1,
                    ["pochoncoke"] = 1,
                    ["meth_pooch"] = 1,
                }
            }, 
            [3] = {
                time = 10, 
                coords = vector3(345.34729003906, -994.37469482422, -99.196220397949), 
                randomItem = true,
                items = {
                    ["black_money"] = {599, 1202},
                }
            }, 
            [4] = {
                time = 10, 
                coords = vector3(342.14682006836, -1003.2014160156, -99.196220397949), 
                randomItem = true,
                items = {
                    ["black_money"] = {599, 1202},
                }
            }, 
            [5] = {
                time = 10, 
                coords = vector3(338.21282958984, -994.93927001953, -99.196220397949), 
                randomItem = true,
                items = {
                    ["black_money"] = {599, 1202},
                }
            }, 
            [6] = {
                time = 10, 
                coords = vector3(350.6774, -993.7347, -99.19615),
                randomItem = true,
                items = {
                    ["black_money"] = {599, 1202},
                }
            }, 
            [7] = {
                time = 10, 
                coords = vector3(351.2581, -999.1771, -99.19614), 
                randomItem = true,
                items = {
                    ["black_money"] = {599, 1202},
                }
            },
        }, 
        SkillCheck = { -- Interaction to enter
            difficulty = { "easy", "easy", "easy", "easy" }, 
            keys = { "Z", "Q", "S", "D" }
        },
        AnimationEntry = { -- Animation to enter
            dict = "mp_arresting", 
            clip = "a_uncuff"
        },
        AnimationRob = { -- Interaction to steal items
            dict = "mp_arresting", 
            clip = "a_uncuff"
        },
        RequiredItemForRob = { -- Item required to complete the heist
            ["lockpick"] = 1
        },
        cooldownRob = 7200, -- Cooldown to re-burgle the house (seconds)
        cooldownPlayer = 7200, -- Cooldown so the player can do a heist (seconds, nil = disabled)
        Alert = { -- Configuring lspd Alerts
            state = true, -- Enable or disabled
            timeAfterEntry = 5, -- How long before the notification will be sent after entry (seconds)
            listJob = { -- List job for alert
                "police",
                "gn"
            }
        }, 
        AccessLSPD = {
            {
                job = "police", -- Name job
                requiredItem = nil -- Required item to enter (nil = item disabled)
            },
            {
                job = "gn", -- Name job
                requiredItem = nil -- Required item to enter (nil = item disabled)
            },
        }
    }, 
    {
        PositionEntry = vector4(1014.291626, -469.115814, 64.502983, 246.6849), -- Position for entering the house vec3(1014.291626, -469.115814, 64.502983)
        PositionInterior = vector4(346.49142456055, -1013.0520019531, -99.196220397949, 357.85238647461), -- Interior position
        PositionObject = { -- Position of objects to be stolen
            [1] = {
                time = 10, -- Time to retrieve the item (seconds)
                coords = vector3(346.17364501953, -1001.7052001953, -99.196220397949), -- Position of interaction
                randomItem = true, -- If you want there to be 1 element per list otherwise the whole list
                items = { -- List of items and quantity
                    ["black_money"] = {599, 1202},
                    ["energy"] = 1,
                    ["cigarette"] = 1,
                    ["cartebanque"] = 1,
                    ["burger"] = 1,
                    ["bread"] = 1,
                    ["menubestof"] = 1,
                    ["wrapchevre"] = 1,
                    ["orangina"] = 1,
                    ["schweppes"] = 1,
                    ["cristaline"] = 1,
                    ["mms"] = 1,
                    ["sandwichtriangle"] = 1,
                    ["saucisson"] = 1,
                    ["vodka"] = 1,
                    ["energy"] = 1,
                    ["mojito"] = 1,
                    ["mozzarella"] = 1,
                    ["telhack"] = 1,
                    ["jewels"] = 1,
                    ["money"] = {300, 1150},
                    ["kinder"] = 1,
                    ["weapon_molotov"] = 1,
                    ["ammo-9"] = {11, 59},
                    ["vinblancbar"] = 1,
                    ["fishingrod"] = 1,
                    ["pochondebeuh"] = 1,
                    ["lockpick"] = 1,
                    ["pochoncoke"] = 1,
                    ["meth_pooch"] = 1,
                }
            }, 
            [2] = {
                time = 10, 
                coords = vector3(345.30035400391, -996.89947509766, -99.196220397949), 
                randomItem = true,
                items = {
                    ["black_money"] = {599, 1202},
                    ["energy"] = 1,
                    ["cigarette"] = 1,
                    ["cartebijouterie"] = 1,
                    ["burger"] = 1,
                    ["bread"] = 1,
                    ["menubestof"] = 1,
                    ["wrapchevre"] = 1,
                    ["orangina"] = 1,
                    ["schweppes"] = 1,
                    ["cristaline"] = 1,
                    ["mms"] = 1,
                    ["sandwichtriangle"] = 1,
                    ["saucisson"] = 1,
                    ["vodka"] = 1,
                    ["energy"] = 1,
                    ["mojito"] = 1,
                    ["mozzarella"] = 1,
                    ["telhack"] = 1,
                    ["jewels"] = 1,
                    ["money"] = {300, 1150},
                    ["kinder"] = 1,
                    ["weapon_molotov"] = 1,
                    ["ammo-9"] = {11, 59},
                    ["vinblancbar"] = 1,
                    ["fishingrod"] = 1,
                    ["pochondebeuh"] = 1,
                    ["lockpick"] = 1,
                    ["pochoncoke"] = 1,
                    ["meth_pooch"] = 1,
                }
            }, 
            [3] = {
                time = 10, 
                coords = vector3(345.34729003906, -994.37469482422, -99.196220397949), 
                randomItem = true,
                items = {
                    ["black_money"] = {599, 1202},
                }
            }, 
            [4] = {
                time = 10, 
                coords = vector3(342.14682006836, -1003.2014160156, -99.196220397949), 
                randomItem = true,
                items = {
                    ["black_money"] = {599, 1202},
                }
            }, 
            [5] = {
                time = 10, 
                coords = vector3(338.21282958984, -994.93927001953, -99.196220397949), 
                randomItem = true,
                items = {
                    ["black_money"] = {599, 1202},
                }
            }, 
            [6] = {
                time = 10, 
                coords = vector3(350.6774, -993.7347, -99.19615),
                randomItem = true,
                items = {
                    ["black_money"] = {599, 1202},
                }
            }, 
            [7] = {
                time = 10, 
                coords = vector3(351.2581, -999.1771, -99.19614), 
                randomItem = true,
                items = {
                    ["black_money"] = {599, 1202},
                }
            },
        }, 
        SkillCheck = { -- Interaction to enter
            difficulty = { "easy", "easy", "easy", "easy" }, 
            keys = { "Z", "Q", "S", "D" }
        },
        AnimationEntry = { -- Animation to enter
            dict = "mp_arresting", 
            clip = "a_uncuff"
        },
        AnimationRob = { -- Interaction to steal items
            dict = "mp_arresting", 
            clip = "a_uncuff"
        },
        RequiredItemForRob = { -- Item required to complete the heist
            ["lockpick"] = 1
        },
        cooldownRob = 7200, -- Cooldown to re-burgle the house (seconds)
        cooldownPlayer = 7200, -- Cooldown so the player can do a heist (seconds, nil = disabled)
        Alert = { -- Configuring lspd Alerts
            state = true, -- Enable or disabled
            timeAfterEntry = 5, -- How long before the notification will be sent after entry (seconds)
            listJob = { -- List job for alert
                "police",
                "gn"
            }
        }, 
        AccessLSPD = {
            {
                job = "police", -- Name job
                requiredItem = nil -- Required item to enter (nil = item disabled)
            },
            {
                job = "gn", -- Name job
                requiredItem = nil -- Required item to enter (nil = item disabled)
            },
        }
    }, 
    {
        PositionEntry = vector4(1044.397217, -449.112305, 66.257133, 160.3972), -- Position for entering the house vec3(1044.397217, -449.112305, 66.257133)
        PositionInterior = vector4(346.49142456055, -1013.0520019531, -99.196220397949, 357.85238647461), -- Interior position
        PositionObject = { -- Position of objects to be stolen
            [1] = {
                time = 10, -- Time to retrieve the item (seconds)
                coords = vector3(346.17364501953, -1001.7052001953, -99.196220397949), -- Position of interaction
                randomItem = true, -- If you want there to be 1 element per list otherwise the whole list
                items = { -- List of items and quantity
                    ["black_money"] = {599, 1202},
                    ["energy"] = 1,
                    ["cigarette"] = 1,
                    ["cartebanque"] = 1,
                    ["burger"] = 1,
                    ["bread"] = 1,
                    ["menubestof"] = 1,
                    ["wrapchevre"] = 1,
                    ["orangina"] = 1,
                    ["schweppes"] = 1,
                    ["cristaline"] = 1,
                    ["mms"] = 1,
                    ["sandwichtriangle"] = 1,
                    ["saucisson"] = 1,
                    ["vodka"] = 1,
                    ["energy"] = 1,
                    ["mojito"] = 1,
                    ["mozzarella"] = 1,
                    ["telhack"] = 1,
                    ["jewels"] = 1,
                    ["money"] = {300, 1150},
                    ["kinder"] = 1,
                    ["weapon_molotov"] = 1,
                    ["ammo-9"] = {11, 59},
                    ["vinblancbar"] = 1,
                    ["fishingrod"] = 1,
                    ["pochondebeuh"] = 1,
                    ["lockpick"] = 1,
                    ["pochoncoke"] = 1,
                    ["meth_pooch"] = 1,
                }
            }, 
            [2] = {
                time = 10, 
                coords = vector3(345.30035400391, -996.89947509766, -99.196220397949), 
                randomItem = true,
                items = {
                    ["black_money"] = {599, 1202},
                    ["energy"] = 1,
                    ["cigarette"] = 1,
                    ["cartebijouterie"] = 1,
                    ["burger"] = 1,
                    ["bread"] = 1,
                    ["menubestof"] = 1,
                    ["wrapchevre"] = 1,
                    ["orangina"] = 1,
                    ["schweppes"] = 1,
                    ["cristaline"] = 1,
                    ["mms"] = 1,
                    ["sandwichtriangle"] = 1,
                    ["saucisson"] = 1,
                    ["vodka"] = 1,
                    ["energy"] = 1,
                    ["mojito"] = 1,
                    ["mozzarella"] = 1,
                    ["telhack"] = 1,
                    ["jewels"] = 1,
                    ["money"] = {300, 1150},
                    ["kinder"] = 1,
                    ["weapon_molotov"] = 1,
                    ["ammo-9"] = {11, 59},
                    ["vinblancbar"] = 1,
                    ["fishingrod"] = 1,
                    ["pochondebeuh"] = 1,
                    ["lockpick"] = 1,
                    ["pochoncoke"] = 1,
                    ["meth_pooch"] = 1,
                }
            }, 
            [3] = {
                time = 10, 
                coords = vector3(345.34729003906, -994.37469482422, -99.196220397949), 
                randomItem = true,
                items = {
                    ["black_money"] = {599, 1202},
                }
            }, 
            [4] = {
                time = 10, 
                coords = vector3(342.14682006836, -1003.2014160156, -99.196220397949), 
                randomItem = true,
                items = {
                    ["black_money"] = {599, 1202},
                }
            }, 
            [5] = {
                time = 10, 
                coords = vector3(338.21282958984, -994.93927001953, -99.196220397949), 
                randomItem = true,
                items = {
                    ["black_money"] = {599, 1202},
                }
            }, 
            [6] = {
                time = 10, 
                coords = vector3(350.6774, -993.7347, -99.19615),
                randomItem = true,
                items = {
                    ["black_money"] = {599, 1202},
                }
            }, 
            [7] = {
                time = 10, 
                coords = vector3(351.2581, -999.1771, -99.19614), 
                randomItem = true,
                items = {
                    ["black_money"] = {599, 1202},
                }
            },
        }, 
        SkillCheck = { -- Interaction to enter
            difficulty = { "easy", "easy", "easy", "easy" }, 
            keys = { "Z", "Q", "S", "D" }
        },
        AnimationEntry = { -- Animation to enter
            dict = "mp_arresting", 
            clip = "a_uncuff"
        },
        AnimationRob = { -- Interaction to steal items
            dict = "mp_arresting", 
            clip = "a_uncuff"
        },
        RequiredItemForRob = { -- Item required to complete the heist
            ["lockpick"] = 1
        },
        cooldownRob = 7200, -- Cooldown to re-burgle the house (seconds)
        cooldownPlayer = 7200, -- Cooldown so the player can do a heist (seconds, nil = disabled)
        Alert = { -- Configuring lspd Alerts
            state = true, -- Enable or disabled
            timeAfterEntry = 5, -- How long before the notification will be sent after entry (seconds)
            listJob = { -- List job for alert
                "police",
                "gn"
            }
        }, 
        AccessLSPD = {
            {
                job = "police", -- Name job
                requiredItem = nil -- Required item to enter (nil = item disabled)
            },
            {
                job = "gn", -- Name job
                requiredItem = nil -- Required item to enter (nil = item disabled)
            },
        }
    }, 
        {
        PositionEntry = vector4(919.957520, -569.823425, 58.366413, 160.3972), -- Position for entering the house vec3(919.957520, -569.823425, 58.366413)
        PositionInterior = vector4(346.49142456055, -1013.0520019531, -99.196220397949, 357.85238647461), -- Interior position
        PositionObject = { -- Position of objects to be stolen
            [1] = {
                time = 10, -- Time to retrieve the item (seconds)
                coords = vector3(346.17364501953, -1001.7052001953, -99.196220397949), -- Position of interaction
                randomItem = true, -- If you want there to be 1 element per list otherwise the whole list
                items = { -- List of items and quantity
                    ["black_money"] = {599, 1202},
                    ["energy"] = 1,
                    ["cigarette"] = 1,
                    ["cartebanque"] = 1,
                    ["burger"] = 1,
                    ["bread"] = 1,
                    ["menubestof"] = 1,
                    ["wrapchevre"] = 1,
                    ["orangina"] = 1,
                    ["schweppes"] = 1,
                    ["cristaline"] = 1,
                    ["mms"] = 1,
                    ["sandwichtriangle"] = 1,
                    ["saucisson"] = 1,
                    ["vodka"] = 1,
                    ["energy"] = 1,
                    ["mojito"] = 1,
                    ["mozzarella"] = 1,
                    ["telhack"] = 1,
                    ["jewels"] = 1,
                    ["money"] = {300, 1150},
                    ["kinder"] = 1,
                    ["weapon_molotov"] = 1,
                    ["ammo-9"] = {11, 59},
                    ["vinblancbar"] = 1,
                    ["fishingrod"] = 1,
                    ["pochondebeuh"] = 1,
                    ["lockpick"] = 1,
                    ["pochoncoke"] = 1,
                    ["meth_pooch"] = 1,
                }
            }, 
            [2] = {
                time = 10, 
                coords = vector3(345.30035400391, -996.89947509766, -99.196220397949), 
                randomItem = true,
                items = {
                    ["black_money"] = {599, 1202},
                    ["energy"] = 1,
                    ["cigarette"] = 1,
                    ["cartebijouterie"] = 1,
                    ["burger"] = 1,
                    ["bread"] = 1,
                    ["menubestof"] = 1,
                    ["wrapchevre"] = 1,
                    ["orangina"] = 1,
                    ["schweppes"] = 1,
                    ["cristaline"] = 1,
                    ["mms"] = 1,
                    ["sandwichtriangle"] = 1,
                    ["saucisson"] = 1,
                    ["vodka"] = 1,
                    ["energy"] = 1,
                    ["mojito"] = 1,
                    ["mozzarella"] = 1,
                    ["telhack"] = 1,
                    ["jewels"] = 1,
                    ["money"] = {300, 1150},
                    ["kinder"] = 1,
                    ["weapon_molotov"] = 1,
                    ["ammo-9"] = {11, 59},
                    ["vinblancbar"] = 1,
                    ["fishingrod"] = 1,
                    ["pochondebeuh"] = 1,
                    ["lockpick"] = 1,
                    ["pochoncoke"] = 1,
                    ["meth_pooch"] = 1,
                }
            }, 
            [3] = {
                time = 10, 
                coords = vector3(345.34729003906, -994.37469482422, -99.196220397949), 
                randomItem = true,
                items = {
                    ["black_money"] = {599, 1202},
                }
            }, 
            [4] = {
                time = 10, 
                coords = vector3(342.14682006836, -1003.2014160156, -99.196220397949), 
                randomItem = true,
                items = {
                    ["black_money"] = {599, 1202},
                }
            }, 
            [5] = {
                time = 10, 
                coords = vector3(338.21282958984, -994.93927001953, -99.196220397949), 
                randomItem = true,
                items = {
                    ["black_money"] = {599, 1202},
                }
            }, 
            [6] = {
                time = 10, 
                coords = vector3(350.6774, -993.7347, -99.19615),
                randomItem = true,
                items = {
                    ["black_money"] = {599, 1202},
                }
            }, 
            [7] = {
                time = 10, 
                coords = vector3(351.2581, -999.1771, -99.19614), 
                randomItem = true,
                items = {
                    ["black_money"] = {599, 1202},
                }
            },
        }, 
        SkillCheck = { -- Interaction to enter
            difficulty = { "easy", "easy", "easy", "easy" }, 
            keys = { "Z", "Q", "S", "D" }
        },
        AnimationEntry = { -- Animation to enter
            dict = "mp_arresting", 
            clip = "a_uncuff"
        },
        AnimationRob = { -- Interaction to steal items
            dict = "mp_arresting", 
            clip = "a_uncuff"
        },
        RequiredItemForRob = { -- Item required to complete the heist
            ["lockpick"] = 1
        },
        cooldownRob = 7200, -- Cooldown to re-burgle the house (seconds)
        cooldownPlayer = 7200, -- Cooldown so the player can do a heist (seconds, nil = disabled)
        Alert = { -- Configuring lspd Alerts
            state = true, -- Enable or disabled
            timeAfterEntry = 5, -- How long before the notification will be sent after entry (seconds)
            listJob = { -- List job for alert
                "police",
                "gn"
            }
        }, 
        AccessLSPD = {
            {
                job = "police", -- Name job
                requiredItem = nil -- Required item to enter (nil = item disabled)
            },
            {
                job = "gn", -- Name job
                requiredItem = nil -- Required item to enter (nil = item disabled)
            },
        }
    },
     {
        PositionEntry = vector4(956.680725, -547.074890, 59.359295, 160.3972), --vec3(956.680725, -547.074890, 59.359295)
        PositionInterior = vector4(346.49142456055, -1013.0520019531, -99.196220397949, 357.85238647461), -- Interior position
        PositionObject = { -- Position of objects to be stolen
            [1] = {
                time = 10, -- Time to retrieve the item (seconds)
                coords = vector3(346.17364501953, -1001.7052001953, -99.196220397949), -- Position of interaction
                randomItem = true, -- If you want there to be 1 element per list otherwise the whole list
                items = { -- List of items and quantity
                    ["black_money"] = {599, 1202},
                    ["energy"] = 1,
                    ["cigarette"] = 1,
                    ["cartebanque"] = 1,
                    ["burger"] = 1,
                    ["bread"] = 1,
                    ["menubestof"] = 1,
                    ["wrapchevre"] = 1,
                    ["orangina"] = 1,
                    ["schweppes"] = 1,
                    ["cristaline"] = 1,
                    ["mms"] = 1,
                    ["sandwichtriangle"] = 1,
                    ["saucisson"] = 1,
                    ["vodka"] = 1,
                    ["energy"] = 1,
                    ["mojito"] = 1,
                    ["mozzarella"] = 1,
                    ["telhack"] = 1,
                    ["jewels"] = 1,
                    ["money"] = {300, 1150},
                    ["kinder"] = 1,
                    ["weapon_molotov"] = 1,
                    ["ammo-9"] = {11, 59},
                    ["vinblancbar"] = 1,
                    ["fishingrod"] = 1,
                    ["pochondebeuh"] = 1,
                    ["lockpick"] = 1,
                    ["pochoncoke"] = 1,
                    ["meth_pooch"] = 1,
                }
            }, 
            [2] = {
                time = 10, 
                coords = vector3(345.30035400391, -996.89947509766, -99.196220397949), 
                randomItem = true,
                items = {
                    ["black_money"] = {599, 1202},
                    ["energy"] = 1,
                    ["cigarette"] = 1,
                    ["cartebijouterie"] = 1,
                    ["burger"] = 1,
                    ["bread"] = 1,
                    ["menubestof"] = 1,
                    ["wrapchevre"] = 1,
                    ["orangina"] = 1,
                    ["schweppes"] = 1,
                    ["cristaline"] = 1,
                    ["mms"] = 1,
                    ["sandwichtriangle"] = 1,
                    ["saucisson"] = 1,
                    ["vodka"] = 1,
                    ["energy"] = 1,
                    ["mojito"] = 1,
                    ["mozzarella"] = 1,
                    ["telhack"] = 1,
                    ["jewels"] = 1,
                    ["money"] = {300, 1150},
                    ["kinder"] = 1,
                    ["weapon_molotov"] = 1,
                    ["ammo-9"] = {11, 59},
                    ["vinblancbar"] = 1,
                    ["fishingrod"] = 1,
                    ["pochondebeuh"] = 1,
                    ["lockpick"] = 1,
                    ["pochoncoke"] = 1,
                    ["meth_pooch"] = 1,
                }
            }, 
            [3] = {
                time = 10, 
                coords = vector3(345.34729003906, -994.37469482422, -99.196220397949), 
                randomItem = true,
                items = {
                    ["black_money"] = {599, 1202},
                }
            }, 
            [4] = {
                time = 10, 
                coords = vector3(342.14682006836, -1003.2014160156, -99.196220397949), 
                randomItem = true,
                items = {
                    ["black_money"] = {599, 1202},
                }
            }, 
            [5] = {
                time = 10, 
                coords = vector3(338.21282958984, -994.93927001953, -99.196220397949), 
                randomItem = true,
                items = {
                    ["black_money"] = {599, 1202},
                }
            }, 
            [6] = {
                time = 10, 
                coords = vector3(350.6774, -993.7347, -99.19615),
                randomItem = true,
                items = {
                    ["black_money"] = {599, 1202},
                }
            }, 
            [7] = {
                time = 10, 
                coords = vector3(351.2581, -999.1771, -99.19614), 
                randomItem = true,
                items = {
                    ["black_money"] = {599, 1202},
                }
            },
        }, 
        SkillCheck = { -- Interaction to enter
            difficulty = { "easy", "easy", "easy", "easy" }, 
            keys = { "Z", "Q", "S", "D" }
        },
        AnimationEntry = { -- Animation to enter
            dict = "mp_arresting", 
            clip = "a_uncuff"
        },
        AnimationRob = { -- Interaction to steal items
            dict = "mp_arresting", 
            clip = "a_uncuff"
        },
        RequiredItemForRob = { -- Item required to complete the heist
            ["lockpick"] = 1
        },
        cooldownRob = 7200, -- Cooldown to re-burgle the house (seconds)
        cooldownPlayer = 7200, -- Cooldown so the player can do a heist (seconds, nil = disabled)
        Alert = { -- Configuring lspd Alerts
            state = true, -- Enable or disabled
            timeAfterEntry = 5, -- How long before the notification will be sent after entry (seconds)
            listJob = { -- List job for alert
                "police",
                "gn"
            }
        }, 
        AccessLSPD = {
            {
                job = "police", -- Name job
                requiredItem = nil -- Required item to enter (nil = item disabled)
            },
            {
                job = "gn", -- Name job
                requiredItem = nil -- Required item to enter (nil = item disabled)
            },
        }
    },

     {
        PositionEntry = vector4(988.138062, -526.097900, 60.690907, 160.3972), --vec3(988.138062, -526.097900, 60.690907)
        PositionInterior = vector4(346.49142456055, -1013.0520019531, -99.196220397949, 357.85238647461), -- Interior position
        PositionObject = { -- Position of objects to be stolen
            [1] = {
                time = 10, -- Time to retrieve the item (seconds)
                coords = vector3(346.17364501953, -1001.7052001953, -99.196220397949), -- Position of interaction
                randomItem = true, -- If you want there to be 1 element per list otherwise the whole list
                items = { -- List of items and quantity
                    ["black_money"] = {599, 1202},
                    ["energy"] = 1,
                    ["cigarette"] = 1,
                    ["cartebanque"] = 1,
                    ["burger"] = 1,
                    ["bread"] = 1,
                    ["menubestof"] = 1,
                    ["wrapchevre"] = 1,
                    ["orangina"] = 1,
                    ["schweppes"] = 1,
                    ["cristaline"] = 1,
                    ["mms"] = 1,
                    ["sandwichtriangle"] = 1,
                    ["saucisson"] = 1,
                    ["vodka"] = 1,
                    ["energy"] = 1,
                    ["mojito"] = 1,
                    ["mozzarella"] = 1,
                    ["telhack"] = 1,
                    ["jewels"] = 1,
                    ["money"] = {300, 1150},
                    ["kinder"] = 1,
                    ["weapon_molotov"] = 1,
                    ["ammo-9"] = {11, 59},
                    ["vinblancbar"] = 1,
                    ["fishingrod"] = 1,
                    ["pochondebeuh"] = 1,
                    ["lockpick"] = 1,
                    ["pochoncoke"] = 1,
                    ["meth_pooch"] = 1,
                }
            }, 
            [2] = {
                time = 10, 
                coords = vector3(345.30035400391, -996.89947509766, -99.196220397949), 
                randomItem = true,
                items = {
                    ["black_money"] = {599, 1202},
                    ["energy"] = 1,
                    ["cigarette"] = 1,
                    ["cartebijouterie"] = 1,
                    ["burger"] = 1,
                    ["bread"] = 1,
                    ["menubestof"] = 1,
                    ["wrapchevre"] = 1,
                    ["orangina"] = 1,
                    ["schweppes"] = 1,
                    ["cristaline"] = 1,
                    ["mms"] = 1,
                    ["sandwichtriangle"] = 1,
                    ["saucisson"] = 1,
                    ["vodka"] = 1,
                    ["energy"] = 1,
                    ["mojito"] = 1,
                    ["mozzarella"] = 1,
                    ["telhack"] = 1,
                    ["jewels"] = 1,
                    ["money"] = {300, 1150},
                    ["kinder"] = 1,
                    ["weapon_molotov"] = 1,
                    ["ammo-9"] = {11, 59},
                    ["vinblancbar"] = 1,
                    ["fishingrod"] = 1,
                    ["pochondebeuh"] = 1,
                    ["lockpick"] = 1,
                    ["pochoncoke"] = 1,
                    ["meth_pooch"] = 1,
                }
            }, 
            [3] = {
                time = 10, 
                coords = vector3(345.34729003906, -994.37469482422, -99.196220397949), 
                randomItem = true,
                items = {
                    ["black_money"] = {599, 1202},
                }
            }, 
            [4] = {
                time = 10, 
                coords = vector3(342.14682006836, -1003.2014160156, -99.196220397949), 
                randomItem = true,
                items = {
                    ["black_money"] = {599, 1202},
                }
            }, 
            [5] = {
                time = 10, 
                coords = vector3(338.21282958984, -994.93927001953, -99.196220397949), 
                randomItem = true,
                items = {
                    ["black_money"] = {599, 1202},
                }
            }, 
            [6] = {
                time = 10, 
                coords = vector3(350.6774, -993.7347, -99.19615),
                randomItem = true,
                items = {
                    ["black_money"] = {599, 1202},
                }
            }, 
            [7] = {
                time = 10, 
                coords = vector3(351.2581, -999.1771, -99.19614), 
                randomItem = true,
                items = {
                    ["black_money"] = {599, 1202},
                }
            },
        }, 
        SkillCheck = { -- Interaction to enter
            difficulty = { "easy", "easy", "easy", "easy" }, 
            keys = { "Z", "Q", "S", "D" }
        },
        AnimationEntry = { -- Animation to enter
            dict = "mp_arresting", 
            clip = "a_uncuff"
        },
        AnimationRob = { -- Interaction to steal items
            dict = "mp_arresting", 
            clip = "a_uncuff"
        },
        RequiredItemForRob = { -- Item required to complete the heist
            ["lockpick"] = 1
        },
        cooldownRob = 7200, -- Cooldown to re-burgle the house (seconds)
        cooldownPlayer = 7200, -- Cooldown so the player can do a heist (seconds, nil = disabled)
        Alert = { -- Configuring lspd Alerts
            state = true, -- Enable or disabled
            timeAfterEntry = 5, -- How long before the notification will be sent after entry (seconds)
            listJob = { -- List job for alert
                "police",
                "gn"
            }
        }, 
        AccessLSPD = {
            {
                job = "police", -- Name job
                requiredItem = nil -- Required item to enter (nil = item disabled)
            },
            {
                job = "gn", -- Name job
                requiredItem = nil -- Required item to enter (nil = item disabled)
            },
        }
    },
    {
        PositionEntry = vector4(1006.455017, -511.079651, 60.990616, 160.3972), --vec3(1006.455017, -511.079651, 60.990616)
        PositionInterior = vector4(346.49142456055, -1013.0520019531, -99.196220397949, 357.85238647461), -- Interior position
        PositionObject = { -- Position of objects to be stolen
            [1] = {
                time = 10, -- Time to retrieve the item (seconds)
                coords = vector3(346.17364501953, -1001.7052001953, -99.196220397949), -- Position of interaction
                randomItem = true, -- If you want there to be 1 element per list otherwise the whole list
                items = { -- List of items and quantity
                    ["black_money"] = {599, 1202},
                    ["energy"] = 1,
                    ["cigarette"] = 1,
                    ["cartebanque"] = 1,
                    ["burger"] = 1,
                    ["bread"] = 1,
                    ["menubestof"] = 1,
                    ["wrapchevre"] = 1,
                    ["orangina"] = 1,
                    ["schweppes"] = 1,
                    ["cristaline"] = 1,
                    ["mms"] = 1,
                    ["sandwichtriangle"] = 1,
                    ["saucisson"] = 1,
                    ["vodka"] = 1,
                    ["energy"] = 1,
                    ["mojito"] = 1,
                    ["mozzarella"] = 1,
                    ["telhack"] = 1,
                    ["jewels"] = 1,
                    ["money"] = {300, 1150},
                    ["kinder"] = 1,
                    ["weapon_molotov"] = 1,
                    ["ammo-9"] = {11, 59},
                    ["vinblancbar"] = 1,
                    ["fishingrod"] = 1,
                    ["pochondebeuh"] = 1,
                    ["lockpick"] = 1,
                    ["pochoncoke"] = 1,
                    ["meth_pooch"] = 1,
                }
            }, 
            [2] = {
                time = 10, 
                coords = vector3(345.30035400391, -996.89947509766, -99.196220397949), 
                randomItem = true,
                items = {
                    ["black_money"] = {599, 1202},
                    ["energy"] = 1,
                    ["cigarette"] = 1,
                    ["cartebijouterie"] = 1,
                    ["burger"] = 1,
                    ["bread"] = 1,
                    ["menubestof"] = 1,
                    ["wrapchevre"] = 1,
                    ["orangina"] = 1,
                    ["schweppes"] = 1,
                    ["cristaline"] = 1,
                    ["mms"] = 1,
                    ["sandwichtriangle"] = 1,
                    ["saucisson"] = 1,
                    ["vodka"] = 1,
                    ["energy"] = 1,
                    ["mojito"] = 1,
                    ["mozzarella"] = 1,
                    ["telhack"] = 1,
                    ["jewels"] = 1,
                    ["money"] = {300, 1150},
                    ["kinder"] = 1,
                    ["weapon_molotov"] = 1,
                    ["ammo-9"] = {11, 59},
                    ["vinblancbar"] = 1,
                    ["fishingrod"] = 1,
                    ["pochondebeuh"] = 1,
                    ["lockpick"] = 1,
                    ["pochoncoke"] = 1,
                    ["meth_pooch"] = 1,
                }
            }, 
            [3] = {
                time = 10, 
                coords = vector3(345.34729003906, -994.37469482422, -99.196220397949), 
                randomItem = true,
                items = {
                    ["black_money"] = {599, 1202},
                }
            }, 
            [4] = {
                time = 10, 
                coords = vector3(342.14682006836, -1003.2014160156, -99.196220397949), 
                randomItem = true,
                items = {
                    ["black_money"] = {599, 1202},
                }
            }, 
            [5] = {
                time = 10, 
                coords = vector3(338.21282958984, -994.93927001953, -99.196220397949), 
                randomItem = true,
                items = {
                    ["black_money"] = {599, 1202},
                }
            }, 
            [6] = {
                time = 10, 
                coords = vector3(350.6774, -993.7347, -99.19615),
                randomItem = true,
                items = {
                    ["black_money"] = {599, 1202},
                }
            }, 
            [7] = {
                time = 10, 
                coords = vector3(351.2581, -999.1771, -99.19614), 
                randomItem = true,
                items = {
                    ["black_money"] = {599, 1202},
                }
            },
        }, 
        SkillCheck = { -- Interaction to enter
            difficulty = { "easy", "easy", "easy", "easy" }, 
            keys = { "Z", "Q", "S", "D" }
        },
        AnimationEntry = { -- Animation to enter
            dict = "mp_arresting", 
            clip = "a_uncuff"
        },
        AnimationRob = { -- Interaction to steal items
            dict = "mp_arresting", 
            clip = "a_uncuff"
        },
        RequiredItemForRob = { -- Item required to complete the heist
            ["lockpick"] = 1
        },
        cooldownRob = 7200, -- Cooldown to re-burgle the house (seconds)
        cooldownPlayer = 7200, -- Cooldown so the player can do a heist (seconds, nil = disabled)
        Alert = { -- Configuring lspd Alerts
            state = true, -- Enable or disabled
            timeAfterEntry = 5, -- How long before the notification will be sent after entry (seconds)
            listJob = { -- List job for alert
                "police",
                "gn"
            }
        }, 
        AccessLSPD = {
            {
                job = "police", -- Name job
                requiredItem = nil -- Required item to enter (nil = item disabled)
            },
            {
                job = "gn", -- Name job
                requiredItem = nil -- Required item to enter (nil = item disabled)
            },
        }
    },
     {
        PositionEntry = vector4(976.324341, -580.077942, 59.635540, 160.3972), --vec3(1006.455017, -511.079651, 60.990616) vec3(976.324341, -580.077942, 59.635540)
        PositionInterior = vector4(346.49142456055, -1013.0520019531, -99.196220397949, 357.85238647461), -- Interior position
        PositionObject = { -- Position of objects to be stolen
            [1] = {
                time = 10, -- Time to retrieve the item (seconds)
                coords = vector3(346.17364501953, -1001.7052001953, -99.196220397949), -- Position of interaction
                randomItem = true, -- If you want there to be 1 element per list otherwise the whole list
                items = { -- List of items and quantity
                    ["black_money"] = {599, 1202},
                    ["energy"] = 1,
                    ["cigarette"] = 1,
                    ["cartebanque"] = 1,
                    ["burger"] = 1,
                    ["bread"] = 1,
                    ["menubestof"] = 1,
                    ["wrapchevre"] = 1,
                    ["orangina"] = 1,
                    ["schweppes"] = 1,
                    ["cristaline"] = 1,
                    ["mms"] = 1,
                    ["sandwichtriangle"] = 1,
                    ["saucisson"] = 1,
                    ["vodka"] = 1,
                    ["energy"] = 1,
                    ["mojito"] = 1,
                    ["mozzarella"] = 1,
                    ["telhack"] = 1,
                    ["jewels"] = 1,
                    ["money"] = {300, 1150},
                    ["kinder"] = 1,
                    ["weapon_molotov"] = 1,
                    ["ammo-9"] = {11, 59},
                    ["vinblancbar"] = 1,
                    ["fishingrod"] = 1,
                    ["pochondebeuh"] = 1,
                    ["lockpick"] = 1,
                    ["pochoncoke"] = 1,
                    ["meth_pooch"] = 1,
                }
            }, 
            [2] = {
                time = 10, 
                coords = vector3(345.30035400391, -996.89947509766, -99.196220397949), 
                randomItem = true,
                items = {
                    ["black_money"] = {599, 1202},
                    ["energy"] = 1,
                    ["cigarette"] = 1,
                    ["cartebijouterie"] = 1,
                    ["burger"] = 1,
                    ["bread"] = 1,
                    ["menubestof"] = 1,
                    ["wrapchevre"] = 1,
                    ["orangina"] = 1,
                    ["schweppes"] = 1,
                    ["cristaline"] = 1,
                    ["mms"] = 1,
                    ["sandwichtriangle"] = 1,
                    ["saucisson"] = 1,
                    ["vodka"] = 1,
                    ["energy"] = 1,
                    ["mojito"] = 1,
                    ["mozzarella"] = 1,
                    ["telhack"] = 1,
                    ["jewels"] = 1,
                    ["money"] = {300, 1150},
                    ["kinder"] = 1,
                    ["weapon_molotov"] = 1,
                    ["ammo-9"] = {11, 59},
                    ["vinblancbar"] = 1,
                    ["fishingrod"] = 1,
                    ["pochondebeuh"] = 1,
                    ["lockpick"] = 1,
                    ["pochoncoke"] = 1,
                    ["meth_pooch"] = 1,
                }
            }, 
            [3] = {
                time = 10, 
                coords = vector3(345.34729003906, -994.37469482422, -99.196220397949), 
                randomItem = true,
                items = {
                    ["black_money"] = {599, 1202},
                }
            }, 
            [4] = {
                time = 10, 
                coords = vector3(342.14682006836, -1003.2014160156, -99.196220397949), 
                randomItem = true,
                items = {
                    ["black_money"] = {599, 1202},
                }
            }, 
            [5] = {
                time = 10, 
                coords = vector3(338.21282958984, -994.93927001953, -99.196220397949), 
                randomItem = true,
                items = {
                    ["black_money"] = {599, 1202},
                }
            }, 
            [6] = {
                time = 10, 
                coords = vector3(350.6774, -993.7347, -99.19615),
                randomItem = true,
                items = {
                    ["black_money"] = {599, 1202},
                }
            }, 
            [7] = {
                time = 10, 
                coords = vector3(351.2581, -999.1771, -99.19614), 
                randomItem = true,
                items = {
                    ["black_money"] = {599, 1202},
                }
            },
        }, 
        SkillCheck = { -- Interaction to enter
            difficulty = { "easy", "easy", "easy", "easy" }, 
            keys = { "Z", "Q", "S", "D" }
        },
        AnimationEntry = { -- Animation to enter
            dict = "mp_arresting", 
            clip = "a_uncuff"
        },
        AnimationRob = { -- Interaction to steal items
            dict = "mp_arresting", 
            clip = "a_uncuff"
        },
        RequiredItemForRob = { -- Item required to complete the heist
            ["lockpick"] = 1
        },
        cooldownRob = 7200, -- Cooldown to re-burgle the house (seconds)
        cooldownPlayer = 7200, -- Cooldown so the player can do a heist (seconds, nil = disabled)
        Alert = { -- Configuring lspd Alerts
            state = true, -- Enable or disabled
            timeAfterEntry = 5, -- How long before the notification will be sent after entry (seconds)
            listJob = { -- List job for alert
                "police",
                "gn"
            }
        }, 
        AccessLSPD = {
            {
                job = "police", -- Name job
                requiredItem = nil -- Required item to enter (nil = item disabled)
            },
            {
                job = "gn", -- Name job
                requiredItem = nil -- Required item to enter (nil = item disabled)
            },
        }
    },
     {
        PositionEntry = vector4(964.006531, -595.942078, 59.902702, 160.3972), --vec3vec3(964.006531, -595.942078, 59.902702)
        PositionInterior = vector4(346.49142456055, -1013.0520019531, -99.196220397949, 357.85238647461), -- Interior position
        PositionObject = { -- Position of objects to be stolen
            [1] = {
                time = 10, -- Time to retrieve the item (seconds)
                coords = vector3(346.17364501953, -1001.7052001953, -99.196220397949), -- Position of interaction
                randomItem = true, -- If you want there to be 1 element per list otherwise the whole list
                items = { -- List of items and quantity
                    ["black_money"] = {599, 1202},
                    ["energy"] = 1,
                    ["cigarette"] = 1,
                    ["cartebanque"] = 1,
                    ["burger"] = 1,
                    ["bread"] = 1,
                    ["menubestof"] = 1,
                    ["wrapchevre"] = 1,
                    ["orangina"] = 1,
                    ["schweppes"] = 1,
                    ["cristaline"] = 1,
                    ["mms"] = 1,
                    ["sandwichtriangle"] = 1,
                    ["saucisson"] = 1,
                    ["vodka"] = 1,
                    ["energy"] = 1,
                    ["mojito"] = 1,
                    ["mozzarella"] = 1,
                    ["telhack"] = 1,
                    ["jewels"] = 1,
                    ["money"] = {300, 1150},
                    ["kinder"] = 1,
                    ["weapon_molotov"] = 1,
                    ["ammo-9"] = {11, 59},
                    ["vinblancbar"] = 1,
                    ["fishingrod"] = 1,
                    ["pochondebeuh"] = 1,
                    ["lockpick"] = 1,
                    ["pochoncoke"] = 1,
                    ["meth_pooch"] = 1,
                }
            }, 
            [2] = {
                time = 10, 
                coords = vector3(345.30035400391, -996.89947509766, -99.196220397949), 
                randomItem = true,
                items = {
                    ["black_money"] = {599, 1202},
                    ["energy"] = 1,
                    ["cigarette"] = 1,
                    ["cartebijouterie"] = 1,
                    ["burger"] = 1,
                    ["bread"] = 1,
                    ["menubestof"] = 1,
                    ["wrapchevre"] = 1,
                    ["orangina"] = 1,
                    ["schweppes"] = 1,
                    ["cristaline"] = 1,
                    ["mms"] = 1,
                    ["sandwichtriangle"] = 1,
                    ["saucisson"] = 1,
                    ["vodka"] = 1,
                    ["energy"] = 1,
                    ["mojito"] = 1,
                    ["mozzarella"] = 1,
                    ["telhack"] = 1,
                    ["jewels"] = 1,
                    ["money"] = {300, 1150},
                    ["kinder"] = 1,
                    ["weapon_molotov"] = 1,
                    ["ammo-9"] = {11, 59},
                    ["vinblancbar"] = 1,
                    ["fishingrod"] = 1,
                    ["pochondebeuh"] = 1,
                    ["lockpick"] = 1,
                    ["pochoncoke"] = 1,
                    ["meth_pooch"] = 1,
                }
            }, 
            [3] = {
                time = 10, 
                coords = vector3(345.34729003906, -994.37469482422, -99.196220397949), 
                randomItem = true,
                items = {
                    ["black_money"] = {599, 1202},
                }
            }, 
            [4] = {
                time = 10, 
                coords = vector3(342.14682006836, -1003.2014160156, -99.196220397949), 
                randomItem = true,
                items = {
                    ["black_money"] = {599, 1202},
                }
            }, 
            [5] = {
                time = 10, 
                coords = vector3(338.21282958984, -994.93927001953, -99.196220397949), 
                randomItem = true,
                items = {
                    ["black_money"] = {599, 1202},
                }
            }, 
            [6] = {
                time = 10, 
                coords = vector3(350.6774, -993.7347, -99.19615),
                randomItem = true,
                items = {
                    ["black_money"] = {599, 1202},
                }
            }, 
            [7] = {
                time = 10, 
                coords = vector3(351.2581, -999.1771, -99.19614), 
                randomItem = true,
                items = {
                    ["black_money"] = {599, 1202},
                }
            },
        }, 
        SkillCheck = { -- Interaction to enter
            difficulty = { "easy", "easy", "easy", "easy" }, 
            keys = { "Z", "Q", "S", "D" }
        },
        AnimationEntry = { -- Animation to enter
            dict = "mp_arresting", 
            clip = "a_uncuff"
        },
        AnimationRob = { -- Interaction to steal items
            dict = "mp_arresting", 
            clip = "a_uncuff"
        },
        RequiredItemForRob = { -- Item required to complete the heist
            ["lockpick"] = 1
        },
        cooldownRob = 7200, -- Cooldown to re-burgle the house (seconds)
        cooldownPlayer = 7200, -- Cooldown so the player can do a heist (seconds, nil = disabled)
        Alert = { -- Configuring lspd Alerts
            state = true, -- Enable or disabled
            timeAfterEntry = 5, -- How long before the notification will be sent after entry (seconds)
            listJob = { -- List job for alert
                "police",
                "gn"
            }
        }, 
        AccessLSPD = {
            {
                job = "police", -- Name job
                requiredItem = nil -- Required item to enter (nil = item disabled)
            },
            {
                job = "gn", -- Name job
                requiredItem = nil -- Required item to enter (nil = item disabled)
            },
        }
    },








}

 
-- ParislifeRP : notifications dNotif (sous-titre « Cambriolage »)
clientNotification = function(message, time, type)
    PRLF_HouseNotify(message, time or 5000)
end 

serverNotification = function(playerId, message, time, type)
    TriggerClientEvent('skHouseRobbery:prlfNotify', playerId, message, time or 5000)
end 

-- ParislifeRP : appel police par le système d'appels de PRLF_discordRPC
-- (notif dNotif Police / Gendarmerie, [E] pour prendre l'appel, un seul agent, point GPS)
serverAlertPolice = function(position, streetName, listJob)
    if GetResourceState('PRLF_discordRPC') ~= 'started' then return end
    local coords = vector3(position.x, position.y, position.z)
    for _, job in pairs(listJob or { 'police', 'gn' }) do
        exports['PRLF_discordRPC']:AddDispatch({
            job = job,
            priority = 'high',
            title = 'Cambriolage',
            description = 'Un cambriolage a été repéré près de cette position !',
            code = '10-90',
            location = { label = streetName or 'Maison', coords = coords },
            time = 600,
        })
    end
end

cheaterDetected = function(playerId, reason)
    print(("^7[^1CHEATER DETECTED^7] Player Id : %s. Reason : %s"):format(playerId, reason))
end 