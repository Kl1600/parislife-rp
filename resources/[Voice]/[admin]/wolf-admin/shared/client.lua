WolfAdmin = {}

WolfAdmin.DoYouUseESX = "yes" --"yes" or "no"

WolfAdmin.ESX = function()
    ESX = exports['es_extended']:getSharedObject()
end

RegisterKeyMapping("staff", "Parislife Admin", "keyboard", "F9")
RegisterKeyMapping("RyzeNoclip", "No Clip", "keyboard", "I")
RegisterKeyMapping("adminNames", "Afficher les noms des joueurs", "keyboard", "F12")


-- =====================================================================
--  Notifications : toutes en dNotif Parislife (logo Paris)
--  (remplacent les « bulletins » GTA au-dessus de la minimap)
-- =====================================================================
WolfNotify = function(msg, subtitle, time)
    msg = tostring(msg or '')
    if msg:gsub('~%a~', ''):gsub('%s', '') == '' then return end
    if GetResourceState('dNotif') == 'started' then
        exports['dNotif']:SendBrandNotif(msg, time or 6000, subtitle or 'Staff')
    elseif ESX then
        ESX.ShowNotification(msg)
    end
end

ShowNotification = function(msg)
    WolfNotify(msg)
end

ShowAdvancedNotification = function(title, subject, msg, icon, iconType)
    local sub = tostring(subject or title or 'Staff'):gsub('~%a~', '')
    WolfNotify(msg, sub ~= '' and sub or 'Staff', 8000)
end

RegisterNetEvent('WolfAdmin:notify', function(msg)
    WolfNotify(msg)
end)

-- ancienne notif « avancée » envoyée par le serveur (n'avait pas de réception)
RegisterNetEvent('notification_adv_admin', function(title, subject, msg, icon, iconType)
    ShowAdvancedNotification(title, subject, msg, icon, iconType)
end)

local savedX = GetResourceKvpInt("wolfadmin_menupos_x")
local screenX, screenY = GetActiveScreenResolution()

if savedX and savedX ~= 0 then
    WolfAdmin.MenuPosition = savedX
else
    if screenX > 3000 then
        WolfAdmin.MenuPosition = 1250
    else
        WolfAdmin.MenuPosition = 1400
    end
end

-- ParislifeRP : true = le mode STAFF ne change plus la tenue (le personnage garde la sienne).
-- Mettre false pour réactiver les tenues ci-dessous.
WolfAdmin.DisableStaffOutfit = true

WolfAdmin.TenuStaff = {
    ["m"] = {     -- Si la tenue du grade n'est pas détecté !
        ["h"] = { -- Homme
            torso_1 = 178,
            torso_2 = 6,
            pants_1 = 77,
            pants_2 = 6,
            shoes_1 = 55,
            shoes_2 = 6,
            tshirt_1 = 15,
            tshirt_2 = 0,
            bproof_1 = 0,
            bproof_2 = 0,
            decals_1 = 0,
            decals_2 = 0,
            glasses_1 = 0,
            glasses_2 = 0,
            chain_1 = 0,
            chain_2 = 0,
            watches_1 = -1,
            bags_1 = 0,
            bags_2 = 0,
            helmet_1 = 91,
            helmet_2 = 6
        },
        ["f"] = { -- Meuf
            torso_1 = 180,
            torso_2 = 4,
            pants_1 = 79,
            pants_2 = 4,
            shoes_1 = 58,
            shoes_2 = 4,
            tshirt_1 = 2,
            tshirt_2 = 0,
            helmet_1 = 90,
            helmet_2 = 5
        },
    },
    ["ge"] = {    -- Si la tenue du grade n'est pas détecté !
        ["h"] = { -- Homme
            torso_1 = 178,
            torso_2 = 3,
            pants_1 = 77,
            pants_2 = 3,
            shoes_1 = 55,
            shoes_2 = 3,
            tshirt_1 = 15,
            tshirt_2 = 0,
            bproof_1 = 0,
            bproof_2 = 0,
            decals_1 = 0,
            decals_2 = 0,
            glasses_1 = 0,
            glasses_2 = 0,
            chain_1 = 0,
            chain_2 = 0,
            watches_1 = -1,
            bags_1 = 0,
            bags_2 = 0,
            helmet_1 = 91,
            helmet_2 = 3
        },
        ["f"] = { -- Meuf
            torso_1 = 180,
            torso_2 = 3,
            pants_1 = 79,
            pants_2 = 3,
            shoes_1 = 58,
            shoes_2 = 3,
            tshirt_1 = 14,
            tshirt_2 = 0
        },
    },
    ["gm"] = {    -- Si la tenue du grade n'est pas détecté !
        ["h"] = { -- Homme
            torso_1 = 178,
            torso_2 = 3,
            pants_1 = 77,
            pants_2 = 3,
            shoes_1 = 55,
            shoes_2 = 3,
            tshirt_1 = 15,
            tshirt_2 = 0,
            bproof_1 = 0,
            bproof_2 = 0,
            decals_1 = 0,
            decals_2 = 0,
            glasses_1 = 0,
            glasses_2 = 0,
            chain_1 = 0,
            chain_2 = 0,
            watches_1 = -1,
            bags_1 = 0,
            bags_2 = 0,
            helmet_1 = 91,
            helmet_2 = 3
        },
        ["f"] = { -- Meuf
            torso_1 = 180,
            torso_2 = 4,
            pants_1 = 79,
            pants_2 = 4,
            shoes_1 = 58,
            shoes_2 = 4,
            tshirt_1 = 14,
            tshirt_2 = 0
        },
    },
    ["gs"] = {    -- Si la tenue du grade n'est pas détecté !
        ["h"] = { -- Homme
            torso_1 = 178,
            torso_2 = 8,
            pants_1 = 77,
            pants_2 = 8,
            shoes_1 = 55,
            shoes_2 = 8,
            tshirt_1 = 15,
            tshirt_2 = 0,
            bproof_1 = 0,
            bproof_2 = 0,
            decals_1 = 0,
            decals_2 = 0,
            glasses_1 = 0,
            glasses_2 = 0,
            chain_1 = 0,
            chain_2 = 0,
            watches_1 = -1,
            bags_1 = 0,
            bags_2 = 0,
            helmet_1 = 91,
            helmet_2 = 8
        },
        ["f"] = { -- Meuf
            torso_1 = 180,
            torso_2 = 8,
            pants_1 = 79,
            pants_2 = 8,
            shoes_1 = 58,
            shoes_2 = 8,
            tshirt_1 = 14,
            tshirt_2 = 0
        },
    },
    ["cm"] = {    -- Si la tenue du grade n'est pas détecté !
        ["h"] = { -- Homme
            torso_1 = 178,
            torso_2 = 2,
            pants_1 = 77,
            pants_2 = 2,
            shoes_1 = 55,
            shoes_2 = 2,
            tshirt_1 = 15,
            tshirt_2 = 0,
            bproof_1 = 0,
            bproof_2 = 0,
            decals_1 = 0,
            decals_2 = 0,
            glasses_1 = 0,
            glasses_2 = 0,
            chain_1 = 0,
            chain_2 = 0,
            watches_1 = -1,
            bags_1 = 0,
            bags_2 = 0,
            helmet_1 = 91,
            helmet_2 = 2
        },
        ["f"] = { -- Meuf
            torso_1 = 180,
            torso_2 = 2,
            pants_1 = 79,
            pants_2 = 2,
            shoes_1 = 58,
            shoes_2 = 2,
            tshirt_1 = 14,
            tshirt_2 = 0
        },
    },
    ["cmplus"] = {    -- Si la tenue du grade n'est pas détecté !
        ["h"] = { -- Homme
            torso_1 = 178,
            torso_2 = 2,
            pants_1 = 77,
            pants_2 = 2,
            shoes_1 = 55,
            shoes_2 = 2,
            tshirt_1 = 15,
            tshirt_2 = 0,
            bproof_1 = 0,
            bproof_2 = 0,
            decals_1 = 0,
            decals_2 = 0,
            glasses_1 = 0,
            glasses_2 = 0,
            chain_1 = 0,
            chain_2 = 0,
            watches_1 = -1,
            bags_1 = 0,
            bags_2 = 0,
            helmet_1 = 91,
            helmet_2 = 2
        },
        ["f"] = { -- Meuf
            torso_1 = 180,
            torso_2 = 2,
            pants_1 = 79,
            pants_2 = 2,
            shoes_1 = 58,
            shoes_2 = 2,
            tshirt_1 = 14,
            tshirt_2 = 0
        },
    },
    ["f"] = {     -- Si la tenue du grade n'est pas détecté !
        ["h"] = { -- Homme
            torso_1 = 178,
            torso_2 = 5,
            pants_1 = 77,
            pants_2 = 5,
            shoes_1 = 55,
            shoes_2 = 5,
            tshirt_1 = 15,
            tshirt_2 = 0,
            bproof_1 = 0,
            bproof_2 = 0,
            decals_1 = 0,
            decals_2 = 0,
            glasses_1 = 0,
            glasses_2 = 0,
            chain_1 = 0,
            chain_2 = 0,
            watches_1 = -1,
            bags_1 = 0,
            bags_2 = 0,
            helmet_1 = 91,
            helmet_2 = 5
        },
        ["f"] = { -- Meuf
            torso_1 = 180,
            torso_2 = 5,
            pants_1 = 79,
            pants_2 = 5,
            shoes_1 = 58,
            shoes_2 = 5,
            tshirt_1 = 14,
            tshirt_2 = 0
        },
    },
    ["mtnoir"] = {    -- Si la tenue du grade n'est pas détecté !
        ["h"] = { -- Homme
            torso_1 = 178,
            torso_2 = 2,
            pants_1 = 77,
            pants_2 = 2,
            shoes_1 = 55,
            shoes_2 = 2,
            tshirt_1 = 15,
            tshirt_2 = 0,
            bproof_1 = 0,
            bproof_2 = 0,
            decals_1 = 0,
            decals_2 = 0,
            glasses_1 = 0,
            glasses_2 = 0,
            chain_1 = 0,
            chain_2 = 0,
            watches_1 = -1,
            bags_1 = 0,
            bags_2 = 0,
            helmet_1 = 91,
            helmet_2 = 2
        },
        ["f"] = { -- Meuf
            torso_1 = 180,
            torso_2 = 2,
            pants_1 = 79,
            pants_2 = 2,
            shoes_1 = 58,
            shoes_2 = 2,
            tshirt_1 = 14,
            tshirt_2 = 0
        },
    },
}

WolfAdmin.FastTravel = {
    {
        Name = "Parking Place des Cubes",
        Position = vec3(216, -810, 30),
    },
    {
        Name = "Parking Fourrière",
        Position = vec3(-320.087, -887.999, 31.07268),
    },
    {
        Name = "Parking Plage Fourrière",
        Position = vec3(-2032.966309, -463.559143, 11.419054),
    },
}

WolfAdmin.PedList = {
    { label = 'Sécurité',       model = 's_m_m_security_01' },
    { label = 'Police (Homme)', model = 's_m_y_cop_01' },
    { label = 'Police (Femme)', model = 's_f_y_cop_01' },
    { label = 'Police (Gros)',  model = 'P1_cop' },
    { label = 'Paramedic',      model = 's_m_m_paramedic_01' },
    { label = 'Freemode Homme', model = 'mp_m_freemode_01' },
    { label = 'Freemode Femme', model = 'mp_f_freemode_01' },
}

WolfAdmin.VehicleCatalogue = {
    {
        label = "Motos",
        vehicles = {
            { label = "Faggio", model = "faggio" },
            { label = "Sanchez", model = "sanchez" },
            { label = "BF400", model = "bf400" },
            { label = "Cross", model = "kk450" },
        }
    },
}

WolfAdmin.Menu = {
    R = 245,
    G = 82,
    B = 255,
    A = 180,
    Bannierperso = false,
    BannerPerso = "commonmenu",
    BannerPerso2 = "interaction_bgd",
}
