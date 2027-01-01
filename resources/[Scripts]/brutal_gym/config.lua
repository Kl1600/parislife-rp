


----------------------------------------------------------------------------------------------
-----------------------------------| BRUTAL GYM SYSTEM :) |-----------------------------------
----------------------------------------------------------------------------------------------

--[[

Hi, thank you for buying our script, We are very grateful!

For help join our Discord server:     https://discord.gg/85u2u5c8q9
More informations about the script:   https://docs.brutalscripts.com

--]]

-- You can add your own notify here >> [gym-cl_utils.lua]

Config = {
    DeveloperMode = false, -- Developer mode (for support)

    Core = 'ESX',  -- ESX / QBCORE  | Other core setting on the 'core' folder
    BrutalNotify = true, -- Buy here: (4€+VAT) https://store.brutalscripts.com | Or set up your own notify >> cl_utils.lua
    MINIGAME = false,  -- Download here: https://github.com/firestix77/taskbarskill   (You can edit in the [gym-cl_utils.lua])
    GYMDistance = 60,  -- This is the distance from which membership is broken
    PressKey = 38,  -- If you want to change: https://docs.fivem.net/docs/game-references/controls/

    DisableControls = {}, -- These controls will blocked during the exercises
    ShootWeponsBlackList = {'WEAPON_PETROLCAN'},

    Skills = {
        SkillMenu = {Enabled = false, Label = 'Menu Sport', Command = 'sport', Control = 'Z'},  -- ParislifeRP : Enabled = false désactive la commande /sport et sa touche (les exercices restent actifs)  -- SETTINGS > KEYBINDINGS
        SkillNotifyTime = 5000, -- in milisec | 1000 = 1 sec
        SaveFrequency = 5, -- in minutes | Save in the SQL after that time
        RemoveTime = 60,  -- in munites | Remove one skill from player after that time

        SprintSpeedIncrease = 'MEDIUM', -- ('FAST', 'MEDIUM', 'SLOWLY') At what rate should you increase the run speed?
        SwimSpeedIncrease = 'MEDIUM', -- ('FAST', 'MEDIUM', 'SLOWLY') At what rate should you increase the swimming speed?

        SkillTypes = {
            -- ⬇️ DO not edit this FIRST element! [You can edit the Skill Name with the Label]
            ['Stamina']  = {Use = true, Label = 'Stamina', Color = 'rgb(24, 191, 238)', Description = 'Affecte la capacité de sprinter, de faire du vélo et de nager, l\'endurance maximale est une endurance illimitée.'},
            ['Running']  = {Use = true, Label = 'Vitesse', Color = 'rgb(24, 237, 148)', Description = 'Augmente la vitesse de course. Cela apporte un certain nombre d’avantages.'},
            ['Strength'] = {Use = true, Label = 'Force', Color = 'rgb(237, 24, 24)', Description = 'Augmente la capacité de mêlée, augmente la vitesse sur les échelles/escalades, augmente la maîtrise du sport, réduit les dégâts subis.'},
            ['Swimming'] = {Use = true, Label = 'Nage', Color = 'rgb(52, 24, 237)', Description = 'Augmente la capacité pulmonaire, vous pouvez rester sous l\'eau plus longtemps.'},
            ['Shooting'] = {Use = true, Label = 'Tir', Color = 'rgb(212, 24, 237)', Description = 'Augmente la précision, réduit le recul des armes à feu, augmente la capacité de munitions.'},
        }
    },

    Exersices = {
        -- Only use these [Stamina / Running / Driving / Strength / Swimming / Shooting] to the skill value.
        ['running'] = {label = "Travailler l'endurance", anim = "running", time = 30, skill = 'Running'},
        ['pushups'] = {label = "Faire des pompes", anim = "pushups", time = 30, skill = 'Strength'},
        ['situps'] = {label = "Faire des abdos", anim = "situps", time = 30, skill = 'Stamina'},
        ['weightlifting'] = {label = "Se muscler", anim = "world_human_muscle_free_weights", time = 30, skill = 'Strength'},
        ['yoga'] = {label = "Faire du yoga", anim = "world_human_yoga", time = 30, skill = 'Stamina'},
        ['pullup'] = {label = "Faire des tractions", anim = "prop_human_muscle_chin_ups", time = 30, skill = 'Strength'},
        -- You can add more...
    },
    
    Gyms = {
        ['Sport'] = {
            ItemRequired = {Use = false, Item = '', Time = 30, RemoveItem = false},
            Distances = {Marker = 10, Text = 1.0},
            GYMCoords = { x = -1200.3149, y = -1568.4581, z = 4.6123},
            Marker = { Distance = 15, Sprite = 30, Rotation = true, UpAndDown = false, Brightness = 100, r = 240, g = 221, b = 12, sizes = {x = 0.25, y = 0.3, z = 0.3}},  -- More sprites: https://docs.fivem.net/docs/game-references/markers/
            Blip = { Use = true, colour = 33, size = 0.7, sprite = 311 },
            Exersices = {
                [1]  = { type = 'weightlifting', x = -1197.0083, y = -1573.0277, z = 4.6125, heading = 29.5812},
                [2]  = { type = 'weightlifting', x = -1210.0604, y = -1561.3734, z = 4.6080, heading = 76.0602},
                [3]  = { type = 'pullup', x = -1204.6512, y = -1564.4742, z = 4.6096, heading = 36.2476},
                [4]  = { type = 'pullup', x = -1200.1077, y = -1570.9010, z = 4.6097, heading = 216.9520},
                [5]  = { type = 'yoga', x = -1204.6547, y = -1560.7797, z = 4.6143, heading = 35.4453},
                [6]  = { type = 'pushups', x = -1207.3629, y = -1565.8481, z = 4.6080, heading = 125.5502},
                [7]  = { type = 'situps', x = -1202.0811, y = -1567.2975, z = 4.6106,heading =  209.7822},
                -- You can add more...
            }
        },
        ['Sportbspp'] = {
            ItemRequired = {Use = false, Item = '', Time = 30, RemoveItem = false},
            Distances = {Marker = 10, Text = 1.0},
            GYMCoords = { x = -1200.3149, y = -1568.4581, z = 4.6123},
            Marker = { Distance = 15, Sprite = 30, Rotation = true, UpAndDown = false, Brightness = 100, r = 240, g = 221, b = 12, sizes = {x = 0.25, y = 0.3, z = 0.3}},  -- More sprites: https://docs.fivem.net/docs/game-references/markers/
            Blip = { Use = false, colour = 33, size = 0.7, sprite = 311 },
            Exersices = {
                [1]  = { type = 'pullup', x = -730.477783, y = -1467.629272, z = 16.181862, heading = 235.7024},
                [2]  = { type = 'pushups', x = -738.514648, y = -1486.036987, z = 16.185896, heading = 54.5004}, 
                [3]  = { type = 'weightlifting', x = -734.424805, y = -1475.324829, z = 16.181835 ,heading = 52.4951},
                [4]  = { type = 'situps', x = -736.750793, y = -1478.500732, z = 16.181845 ,heading = 234.1400},
                -- You can add more...
            }
        },
        ['pn'] = {
            ItemRequired = {Use = false, Item = '', Time = 30, RemoveItem = false},
            Distances = {Marker = 10, Text = 1.0},
            GYMCoords = { x = -1200.3149, y = -1568.4581, z = 4.6123},
            Marker = { Distance = 15, Sprite = 30, Rotation = true, UpAndDown = false, Brightness = 100, r = 240, g = 221, b = 12, sizes = {x = 0.25, y = 0.3, z = 0.3}},  -- More sprites: https://docs.fivem.net/docs/game-references/markers/
            Blip = { Use = false, colour = 33, size = 0.7, sprite = 311 },
            Exersices = {
                [1]  = { type = 'pullup', x = -1082.712646, y = -842.032471, z = 26.832306, heading = 132.8966},
                [2]  = { type = 'pushups', x = -1084.864502, y = -843.812683, z = 26.831696, heading = 216.5452},
                [3]  = { type = 'weightlifting', x = -1080.674316, y = -837.015686, z = 26.833391 ,heading = 34.4190},
                [4]  = { type = 'situps', x = -1077.811890, y = -841.479248, z = 26.833357 ,heading = 42.0673},
                -- You can add more...
            }
        },
        ['gn'] = {
            ItemRequired = {Use = false, Item = '', Time = 30, RemoveItem = false},
            Distances = {Marker = 10, Text = 1.0},
            GYMCoords = { x = -1200.3149, y = -1568.4581, z = 4.6123},
            Marker = { Distance = 15, Sprite = 30, Rotation = true, UpAndDown = false, Brightness = 100, r = 240, g = 221, b = 12, sizes = {x = 0.25, y = 0.3, z = 0.3}},  -- More sprites: https://docs.fivem.net/docs/game-references/markers/
            Blip = { Use = false, colour = 33, size = 0.7, sprite = 311 },
            Exersices = {
                [1]  = { type = 'pullup', x = -465.311249, y = 5983.004395, z = 38.132755, heading = 310.4106}, 
                [2]  = { type = 'pushups', x = -464.893738, y = 5989.102539, z = 38.132751, heading = 218.2625},
                [3]  = { type = 'weightlifting', x = -454.678070, y = 5983.550781, z = 38.132729 ,heading = 228.7427},
                [4]  = { type = 'situps', x = -458.971893, y = 5989.291504, z = 38.132736 ,heading = 129.5196},
                -- You can add more...
            }
        },

        -- You can add more GYM's...
    },
    

    -----------------------------------------------------------
    -----------------------| TRANSLATE |-----------------------
    -----------------------------------------------------------

    Text3D = {'~r~', '~w~appuyer sur ~w~[~g~E~w~]'}, 

    Notify = {
        [1] = {'Brutal GYM', "Vous n'avez pas de carte GYM !", 5000, 'error'},
        [2] = {'Brutal GYM', "Le temps est écoulé !", 5000, 'warning'},
        [3] = {'Brutal GYM', "Vous avez quitté le GYM !", 5000, 'warning'},
        [4] = {'Brutal GYM', "Vous ne pouvez pas faire cela dans un véhicule !", 5000, 'error'},
    }
}