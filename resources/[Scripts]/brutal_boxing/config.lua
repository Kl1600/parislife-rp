----------------------------------------------------------------------------------------------
-------------------------------------| BRUTAL BOXING :) |-------------------------------------
----------------------------------------------------------------------------------------------

--[[
Hi, thank you for buying our script, We are very grateful!

For help join our Discord server:     https://discord.gg/85u2u5c8q9
More informations about the script:   https://docs.brutalscripts.com
--]]

Config = {
    Core = 'ESX',  -- 'ESX' / 'QBCORE' | Other core setting on the 'core' folder.
    TextUI = 'ESXTextUI', -- false / 'brutal_textui' / 'ox_lib' / 'okokTextUI' / 'ESXTextUI' / 'QBDrawText' // Custom can be add in the cl_utils.lua!!!
    Target = 'oxtarget', -- 'oxtarget' / 'qb-target' // if the TextUI is set to false target will step its place. 
    BrutalNotify = true, -- Buy here: (4€+VAT) https://store.brutalscripts.com | Or set up your own notify >> cl_utils.lua
    SteamName = true, -- true = Steam name | false = character name

    Marker = {use = true, marker = 20, bobUpAndDown = true, rotate = false, size = {0.3, 0.2, 0.2}, rgb = {15, 100, 210}},
    DisableControls = {22}, -- These controls will blocked during the boxing match.
    DemageModifier = {Use = true, Basic = 0.25, Glove = 0.15},
    TimeToBet = 30, -- After the start there is this time to bet.

    Areas = {
        -- INFO: The ring names can't be same. Each one should have a different name.--

        ['Tequila Boxing Club'] = { -- MLO [FREE]: https://www.gta5-mods.com/maps/mlo-underground-box-ring-at-tequilala-sp-fivem
            Time = 60,
            Blip = {use = true, color = 3, sprite = 546, size = 0.6},
            Start = vector3(-561.2779, 283.9954, 77.6763),
            Player1 = vector4(-554.7122, 281.7168, 78.5265, 38.8104),
            Player2 = vector4(-558.6957, 286.1812, 78.5265, 221.8874),
        },
    },
   
    -----------------------------------------------------------
    -----------------------| TRANSLATE |-----------------------
    -----------------------------------------------------------

    MoneyForm = '€', -- Money form

    Locales = {
        Male = 'Male',
        Female = 'Female',
    },

    MenuOpen = {'[E] - Boxing Menu', 38, 'Ouvrir Menu Boxe', 'fa-solid fa-hand-fist'},
    
    -- Notify function EDITABLE >> cl_utils.lua
    Notify = { 
[1] = {"Boxe", "Tu as déjà rejoint !", 5000, "error"},
[2] = {"Boxe", "Ton adversaire a quitté le combat.", 5000, "info"},
[3] = {"Boxe", "Tu as déjà parié !", 5000, "error"},
[4] = {"Boxe", "Tu as fait un pari avec succès : <b>", 5000, "success"},
[5] = {"Boxe", "Tu as récupéré le montant du pari :", 5000, "info"},
[6] = {"Boxe", "Tu n’as pas assez d’argent.", 5000, "error"},
[7] = {"Boxe", "Tu as gagné :", 5000, "success"},
[8] = {"Boxe", "Tu n’as pas gagné.", 5000, "error"},

    }
}
