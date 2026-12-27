----------------------------------------------------------------------------------------------
-------------------------------------| BRUTAL BOWLING :) |------------------------------------
----------------------------------------------------------------------------------------------

--[[
Hi, thank you for buying our script, We are very grateful!

For help join our Discord server:     https://discord.gg/85u2u5c8q9
More informations about the script:   https://docs.brutalscripts.com
--]]

Config = {
    Core = 'ESX',  -- 'ESX' / 'QBCORE' | Other core setting on the 'core' folder.
    TextUI = 'ESXTextUI', -- 'brutal_textui' / 'ox_lib' / 'okokTextUI' / 'ESXTextUI' / 'QBDrawText' // Custom can be add in the cl_utils.lua!!!
    BrutalNotify = false, -- Buy here: (4€+VAT) https://store.brutalscripts.com | Or set up your own notify >> cl_utils.lua
    SteamName = false, -- true = Steam name | false = character name

    Marker = {use = true, marker = 20, bobUpAndDown = false, rotate = false, size = {0.3, 0.2, 0.2}, rgb = {15, 100, 210}},
    DisableControls = {22}, -- These controls will blocked during the boxing match. (Except: Key Bindings)
    EnableSounds = true, --Enable additional sounds while players play bowling

    Blips = {
        {label = 'Bowling', coords = vector3(-144.3393, -251.9991, 44.0516), color = 46, sprite = 614, size = 0.6},
        -- more can be added
    },

    BowlingPlaces = {

        {
            Menu = vector3(-145.9858, -260.1666, 44.1441),
            Throw = vector4(-146.5048, -261.6450, 44.1441, 160.00),
            BowlingPins = vector4(-152.588, -278.86, 44.164, 180.0),
        },

        {
            Menu = vector3(-149.0443, -259.1628, 44.1441),
            Throw = vector4(-149.4865, -260.5309, 44.1441, 160.00),
            BowlingPins = vector4(-155.567, -277.789, 44.164, 180.0),
        },

        {
            Menu = vector3(-151.5322, -258.2912, 44.1441),
            Throw = vector4(-152.1418, -259.6562, 44.1441, 160.00),
            BowlingPins = vector4(-158.152, -276.909, 44.164, 180.0),
        },

        {
            Menu = vector3(-154.6945, -257.1477, 44.1441),
            Throw = vector4(-155.1330, -258.5301, 44.1441, 160.00),
            BowlingPins = vector4(-161.179, -275.844, 44.164, 180.0),
        },

        {
            Menu = vector3(-158.3694, -255.9084, 44.1441),
            Throw = vector4(-158.9667, -257.2711, 44.1441, 160.00),
            BowlingPins = vector4(-164.988, -274.506, 44.164, 180.0),
        },

        {
            Menu = vector3(-161.5182, -254.8898, 44.1441),
            Throw = vector4(-161.9705, -256.2455, 44.1441, 160.00),
            BowlingPins = vector4(-167.93, -273.431, 44.164, 180.0),
        },

        {
            Menu = vector3(-164.0538, -253.9752, 44.1441),
            Throw = vector4(-164.6469, -255.2912, 44.1441, 160.00),
            BowlingPins = vector4(-170.578, -272.434, 44.164, 180.0),
        },

        {
            Menu = vector3(-167.1449, -252.9530, 44.1441),
            Throw = vector4(-167.5867, -254.1502, 44.1441, 160.00),
            BowlingPins = vector4(-173.614, -271.477, 44.164, 180.0),
        },
    },
   
    -----------------------------------------------------------
    -----------------------| TRANSLATE |-----------------------
    -----------------------------------------------------------

    MoneyForm = '€', -- Money form

    MenuOpen = {'[E] - Bowling Menu', 38}, -- Label, control
    
    -- Notify function EDITABLE >> cl_utils.lua
    Notify = { 
        [1] = {"Bowling", "La partie est pleine!", 5000, "error"},
        [2] = {"Bowling", "Vous avez été expulsé ! (Pas assez d'argent)", 5000, "error"},
        [3] = {"Bowling", "Vous êtes déjà dans une autre partie.", 5000, "error"},
        [4] = {"Bowling", "Vous avez obtenu :", 5000, "info"},
        [5] = {"Bowling", "Vous avez payé :", 5000, "info"},
        [6] = {"Bowling", "Vous avez été expulsé du jeu!", 5000, "error"},        
    }
}