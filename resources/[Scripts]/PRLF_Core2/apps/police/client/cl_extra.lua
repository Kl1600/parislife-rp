local _ENV = PRLF2_Env('police') -- PRLF_Core2 : environnement isolé (ryze_police)
local openMenu = false
local WhitelistCharacter = {
    ["0"] = true,
    ["1"] = true,
    ["2"] = true,
    ["3"] = true,
    ["4"] = true,
    ["5"] = true,
    ["6"] = true,
    ["7"] = true,
    ["8"] = true,
    ["9"] = true
}


local MatriculeModByModel = {
    default = { mods = { [1] = 43, [2] = 44, [3] = 45 }, rtl = false },
    [GetHashKey('gbpoldominatorgsx')] = { mods = { [1] = 43, [2] = 44, [3] = 45 }, rtl = false },
    [GetHashKey('gbpolsolace')] = { mods = { [1] = 6, [2] = 5, [3] = 2 }, rtl = true },
    [GetHashKey('pd4')] = { mods = { [1] = 6, [2] = 5, [3] = 2 }, rtl = true },
    [GetHashKey('pd1')] = { mods = { [1] = 6, [2] = 5, [3] = 2 }, rtl = true },
    [GetHashKey('bs1')] = { mods = { [1] = 6, [2] = 5, [3] = 2 }, rtl = true },
    [GetHashKey('bs4')] = { mods = { [1] = 6, [2] = 5, [3] = 2 }, rtl = true },
    [GetHashKey('gbpolbisonhf')] = { mods = { [1] = 6, [2] = 5, [3] = 2 }, rtl = true },
    [GetHashKey('gbpolsultanrsx')] = { mods = { [1] = 10, [2] = 6, [3] = 5 }, rtl = true },
    [GetHashKey('gbpolcomets2r')] = { mods = { [1] = 10, [2] = 6, [3] = 5 }, rtl = true },
    [GetHashKey('gbpolstarlight')] = { mods = { [1] = 45, [2] = 44, [3] = 43 }, rtl = true },
    [GetHashKey('tolpchar')] = { mods = { [1] = 45, [2] = 44, [3] = 43 }, rtl = true },
    [GetHashKey('tolpstang24')] = { mods = { [1] = 45, [2] = 44, [3] = 43 }, rtl = true },
}

function CheckCanMatricule(hashKey)
    return MatriculeModByModel[hashKey]
end

local function getMatriculeCfg(vehicle)
    local modelHash = GetEntityModel(vehicle)
    return MatriculeModByModel[modelHash] or MatriculeModByModel.default
end

local VehicleMod = { [1] = 43, [2] = 44, [3] = 45 }

local function ensureModKit(vehicle)
    SetVehicleModKit(vehicle, 0)
end

local function clamp(x, minv, maxv)
    if x < minv then return minv end
    if x > maxv then return maxv end
    return x
end

local VehicleColors = {
    { label = "Noir",              id = 0 },
    { label = "Graphite",          id = 1 },
    { label = "Noir Métallisé",    id = 2 },
    { label = "Acier Sombre",      id = 3 },
    { label = "Argent",            id = 4 },
    { label = "Gris Bleu",         id = 5 },
    { label = "Acier Roulé",       id = 6 },
    { label = "Argent Foncé",      id = 7 },
    { label = "Argent Pierre",     id = 8 },
    { label = "Argent Minuit",     id = 9 },
    { label = "Gris Armure",       id = 10 },
    { label = "Noir Anthracite",   id = 11 },
    { label = "Noir Mat",          id = 12 },
    { label = "Gris Mat",          id = 13 },
    { label = "Gris Clair Mat",    id = 14 },
    { label = "Noir Utilitaire",   id = 15 },
    { label = "Noir Poly",         id = 21 },
    { label = "Charbon",           id = 96 },
    { label = "Argent Brossé",     id = 117 },
    { label = "Acier Brossé",      id = 118 },
    { label = "Aluminium Brossé",  id = 119 },
    { label = "Chrome",            id = 120 },
    { label = "Gris Usé",          id = 144 },

    { label = "Blanc Glacé",       id = 111 },
    { label = "Blanc Givre",       id = 112 },
    { label = "Blanc Mat",         id = 131 },
    { label = "Blanc Usé",         id = 121 },
    { label = "Blanc Sale",        id = 122 },
    { label = "Blanc Pur",         id = 134 },

    { label = "Rouge",             id = 27 },
    { label = "Rouge Torino",      id = 30 },
    { label = "Rouge Formule",     id = 28 },
    { label = "Rouge Blaze",       id = 29 },
    { label = "Rouge Grace",       id = 31 },
    { label = "Rouge Grenat",      id = 32 },
    { label = "Rouge Désert",      id = 33 },
    { label = "Rouge Cabernet",    id = 34 },
    { label = "Rouge Bonbon",      id = 35 },
    { label = "Rouge Mat",         id = 39 },
    { label = "Rouge Foncé Mat",   id = 40 },
    { label = "Rouge Très Foncé",  id = 43 },
    { label = "Rouge Lave",        id = 150 },
    { label = "Rouge Vin Mat",     id = 143 },

    { label = "Rose",              id = 135 },
    { label = "Rose Saumon",       id = 136 },
    { label = "Rose Pfister",      id = 137 },
    { label = "Violet Foncé",      id = 145 },
    { label = "Violet Nuit",       id = 142 },
    { label = "Bleu Nuit",         id = 84 },
    { label = "Violet Schafter",   id = 148 },
    { label = "Violet Spinnaker",  id = 149 },

    { label = "Bleu Ardoise",      id = 81 },
    { label = "Bleu Foncé",        id = 62 },
    { label = "Bleu",              id = 64 },
    { label = "Bleu Marine",       id = 63 },
    { label = "Bleu Galaxie",      id = 61 },
    { label = "Bleu Mariner",      id = 65 },
    { label = "Bleu Port",         id = 66 },
    { label = "Bleu Diamant",      id = 67 },
    { label = "Bleu Surf",         id = 68 },
    { label = "Bleu Nautique",     id = 69 },
    { label = "Bleu Ultra",        id = 73 },
    { label = "Bleu Brillant",     id = 70 },
    { label = "Bleu Police",       id = 79 },
    { label = "Bleu Mat",          id = 83 },
    { label = "Bleu Nuit Mat",     id = 82 },
    { label = "Bleu Bébé",         id = 87 },
    { label = "Bleu Taxi",         id = 75 },
    { label = "Bleu Epsilon",      id = 157 },

    { label = "Vert Foncé",        id = 49 },
    { label = "Vert Course",       id = 50 },
    { label = "Vert Mer",          id = 51 },
    { label = "Vert Olive",        id = 52 },
    { label = "Vert",              id = 53 },
    { label = "Vert Essence",      id = 54 },
    { label = "Vert Lime",         id = 55 },
    { label = "Vert Chasseur",     id = 144 },
    { label = "Vert Sec",          id = 151 },
    { label = "Vert Olive Mat",    id = 152 },
    { label = "Vert Mat",          id = 128 },
    { label = "Vert Lime Mat",     id = 92 },

    { label = "Jaune",             id = 89 },
    { label = "Jaune Race",        id = 88 },
    { label = "Jaune Taxi",        id = 126 },
    { label = "Jaune Oiseau",      id = 91 },
    { label = "Jaune Mat",         id = 42 },
    { label = "Orange",            id = 38 },
    { label = "Orange Sunrise",    id = 36 },
    { label = "Orange Mat",        id = 41 },

    { label = "Marron",            id = 105 },
    { label = "Marron Bison",      id = 101 },
    { label = "Marron Hêtre",      id = 100 },
    { label = "Marron Mousse",     id = 104 },
    { label = "Marron Sable",      id = 103 },
    { label = "Marron Paille",     id = 99 },
    { label = "Beige",             id = 106 },
    { label = "Crème",             id = 107 },
    { label = "Marron Mat",        id = 47 },
    { label = "Marron Désert Mat", id = 48 },
    { label = "Bronze",            id = 90 },
    { label = "Bois",              id = 109 },

    { label = "Or",                id = 37 },
    { label = "Or Brossé",         id = 158 },
    { label = "Or Satiné",         id = 160 },
    { label = "Or Pur",            id = 158 },
    { label = "Aluminium",         id = 159 },
    { label = "Cuivre",            id = 154 },
}

local MOD_LABEL = {
    [0] = "Aileron",
    [1] = "Pare-chocs Avant",
    [2] = "Pare-chocs Arrière",
    [3] = "Bas de caisse",
    [4] = "Échappement",
    [5] = "Arceau/Châssis",
    [6] = "Calandre",
    [7] = "Capot",
    [8] = "Aile Gauche",
    [9] = "Aile Droite",
    [10] = "Toit",
    [22] = "Xénon",
    [25] = "Plaques de porte",
    [27] = "Ornements",
    [28] = "Cadrans",
    [29] = "Haut-parleurs",
    [30] = "Coffre audio",
    [31] = "Hydraulique",
    [32] = "Moteur de secours",
    [33] = "Filtre à air",
    [34] = "Entretoises",
    [35] = "Cache de ressort",
    [36] = "Plaques (style)",
    [37] = "Portes",
    [38] = "Garde-boue",
    [39] = "Arche de roue",
    [40] = "Échappement secondaire",
    [41] = "Capot secondaire",
    [42] = "Capot intérieur",
    [46] = "Fenêtres",
    [47] = "Éclairage décoratif",
}

local TINTS = {
    [0] = "Aucun",
    [1] = "Foncé",
    [2] = "Foncé clair",
    [3] = "Limo",
    [4] = "Vert",
    [5] = "Inconnu1",
    [6] = "Inconnu2"
}


local function clearAllMatriculeMods(vehicle)
    ensureModKit(vehicle)
    local cfg = getMatriculeCfg(vehicle)
    for i = 1, 3 do
        local modType = cfg.mods[i]
        if modType then RemoveVehicleMod(vehicle, modType) end
    end
end
function ChangeMatricule(stringNumber)
    if type(stringNumber) ~= "string" then
        return false, PoliceNotify("~r~Entrée invalide.")
    end

    local stringLen = string.len(stringNumber)
    if stringLen < 1 or stringLen > 3 then
        return false, PoliceNotify("~r~Le numéro de matricule doit contenir entre 1 et 3 chiffres.")
    end

    for i = 1, stringLen do
        local ch = stringNumber:sub(i, i)
        if ch == " " or not WhitelistCharacter[ch] then
            return false, PoliceNotify("~r~Seulement des chiffres, sans espaces.")
        end
    end

    if not IsPedInAnyVehicle(PlayerPedId(), false) then
        return false, PoliceNotify("~r~Vous devez être dans un véhicule.")
    end

    local vehicle = GetVehiclePedIsIn(PlayerPedId(), false)
    ensureModKit(vehicle)
    clearAllMatriculeMods(vehicle)

    local padded = (stringLen == 1 and "00" .. stringNumber) or (stringLen == 2 and "0" .. stringNumber) or stringNumber

    local cfg = getMatriculeCfg(vehicle)
    local d = {}
    if cfg.rtl then
        d[1] = tonumber(padded:sub(3, 3))
        d[2] = tonumber(padded:sub(2, 2))
        d[3] = tonumber(padded:sub(1, 1))
    else
        d[1] = tonumber(padded:sub(1, 1))
        d[2] = tonumber(padded:sub(2, 2))
        d[3] = tonumber(padded:sub(3, 3))
    end

    for i = 1, 3 do
        local modType = cfg.mods[i]
        local idx = d[i] or 0
        if modType then
            local max = GetNumVehicleMods(vehicle, modType)
            if max and max > 0 then
                SetVehicleMod(vehicle, modType, math.min(idx, max - 1), false)
            end
        end
    end

    return true
end

local function buildVehicleProfile(vehicle)
    ensureModKit(vehicle)

    local profile = {
        mods = {},        -- { {type=modType, count=N} ... } (count = variations)
        hasXenon = false, -- mod 22 via ToggleVehicleMod
        extras = {},      -- list of existing extra ids
        options = { tint = GetVehicleWindowTint(vehicle) or 0 },
        isBike = IsThisModelABike(GetEntityModel(vehicle))
    }

    -- Mods 0..70 : on garde ceux avec variations >0
    for modType = 0, 70 do
        local n = GetNumVehicleMods(vehicle, modType)
        if n and n > 0 then
            table.insert(profile.mods, { type = modType, count = n })
        end
    end

    -- Xénon (ToggleVehicleMod)
    profile.hasXenon = IsToggleModOn(vehicle, 22) or (GetNumVehicleMods(vehicle, 22) >= 0)

    -- Extras
    for i = 0, 20 do
        if DoesExtraExist(vehicle, i) then
            table.insert(profile.extras, i)
        end
    end

    return profile
end

local function applyModIndex(vehicle, modType, index)
    ensureModKit(vehicle)
    local max = GetNumVehicleMods(vehicle, modType)
    if not max or max <= 0 then return false end
    index = clamp(index, 0, max - 1)
    SetVehicleMod(vehicle, modType, index, false)
    return true
end

local function toggleXenon(vehicle, enable)
    ensureModKit(vehicle)
    ToggleVehicleMod(vehicle, 22, enable and 1 or 0)
end


local function setWindowTint(vehicle, idx)
    SetVehicleWindowTint(vehicle, idx)
end

function ExtraMenu(coords)
    if openMenu then
        RageUI.CloseAll()
        openMenu = false
    else
        openMenu = true

        local vehicle = GetVehiclePedIsIn(PlayerPedId(), false)
        local playerJob = ESX.PlayerData.job.name
        local jobConfig = Config.Jobs[playerJob]
        if not jobConfig or not jobConfig.Extra then
            PoliceNotify("~r~Vous n'avez pas de menu extra attribué à votre métier.")
            return
        end

        local profile = buildVehicleProfile(vehicle)

        -- ====== ÉTAT UI (indices RageUI.List 1-based) ======
        local state = {
            mods              = {},
            -- Options
            tintPos           = 1,                                     -- position dans TINTS
            xenonPos          = IsToggleModOn(vehicle, 22) and 2 or 1, -- 1=OFF 2=ON
            -- Extras
            extraPos          = {},                                    -- [extraId] = 1 OFF / 2 ON
            -- Couleurs
            primaryColorPos   = 1,
            secondaryColorPos = 1
        }

        -- Hydrate état initial
        SetVehicleModKit(vehicle, 0)

        -- Mods → position actuelle
        for _, m in ipairs(profile.mods) do
            local cur = GetVehicleMod(vehicle, m.type) -- -1 stock
            state.mods[m.type] = (cur >= 0) and (cur + 2) or 1
        end

        -- Teinte (Tints)
        do
            local tkeys = {}
            for k, _ in pairs(TINTS) do table.insert(tkeys, k) end
            table.sort(tkeys)
            local curt = GetVehicleWindowTint(vehicle) or 0
            state.tintKeys = tkeys
            state.tintPos = 1
            for i, k in ipairs(tkeys) do
                if k == curt then
                    state.tintPos = i
                    break
                end
            end
        end

        -- Extras
        for _, extraId in ipairs(profile.extras) do
            local isOn = (IsVehicleExtraTurnedOn(vehicle, extraId) == 1)
            state.extraPos[extraId] = isOn and 2 or 1
        end

        -- Couleurs (Récupération état actuel)
        do
            local cPrim, cSec = GetVehicleColours(vehicle)
            for k, v in ipairs(VehicleColors) do
                if v.id == cPrim then state.primaryColorPos = k end
                if v.id == cSec then state.secondaryColorPos = k end
            end
        end

        -- Création des menus
        RyzeExtra        = RageUI.CreateMenu("Menu Extra", "Intéractions")
        RyzeExtra_menu   = RageUI.CreateSubMenu(RyzeExtra, "Extras", "Gérer les extras du véhicule")
        SubMods          = RageUI.CreateSubMenu(RyzeExtra, "Mods", "Carrosserie & performance")
        SubExtras        = RageUI.CreateSubMenu(RyzeExtra, "Extras", "Éléments on/off")
        SubColors        = RageUI.CreateSubMenu(RyzeExtra, "Peintures", "Changer la couleur du véhicule") -- NOUVEAU
        SubOptions       = RageUI.CreateSubMenu(RyzeExtra, "Options", "Plaque, vitres, xénon, turbo")

        RyzeExtra.Closed = function()
            local data = ESX.Game.GetVehicleProperties(vehicle)
            ESX.Game.SetVehicleProperties(vehicle, data)
        end
        RageUI.Visible(RyzeExtra, not RageUI.Visible(RyzeExtra))

        Citizen.CreateThread(function()
            while openMenu do
                Citizen.Wait(1)

                if not IsPedInAnyVehicle(PlayerPedId()) then
                    openMenu = false
                    RageUI.CloseAll()
                    return
                end

                local distance = #(GetEntityCoords(PlayerPedId()) - vector3(coords.x, coords.y, coords.z))
                if distance > 3.0 then
                    PoliceNotify("~r~Vous êtes trop loin du point d'accès au menu.")
                    openMenu = false
                    RageUI.CloseAll()
                    return
                end
                -- Root
                RageUI.IsVisible(RyzeExtra, function()
                    RageUI.Button("Extras", nil, { RightLabel = "→" }, true, {}, RyzeExtra_menu)
                    RageUI.Button("Esthétique", nil, { RightLabel = "→" }, #profile.mods > 0, {}, SubMods)

                    -- BOUTON AJOUTÉ
                    RageUI.Button("Peintures", "Changer la couleur principale et secondaire",
                        { RightLabel = "→" }, true, {}, SubColors)

                    RageUI.Button("Options", "~b~Sans couleurs~s~ : plaque, vitres, xénon, turbo.",
                        { RightLabel = "→" }, true, {}, SubOptions)
                end)

                RageUI.IsVisible(SubMods, function()
                    for _, m in ipairs(profile.mods) do
                        local label = MOD_LABEL[m.type]
                        if label then
                            local items = { "Origine" }
                            for i = 0, m.count - 1 do table.insert(items, ("n°%d"):format(i)) end
                            local pos = state.mods[m.type] or 1
                            RageUI.List(label, items, pos, "", {}, true, {
                                onListChange = function(Index, Item)
                                    state.mods[m.type] = Index
                                    if Index == 1 then
                                        RemoveVehicleMod(vehicle, m.type)
                                    else
                                        applyModIndex(vehicle, m.type, Index - 2 + 0)
                                    end
                                end
                            })
                        end
                    end
                end)

                -- EXTRAS → RageUI.List
                RageUI.IsVisible(SubExtras, function()
                    local opts = { "OFF", "ON" }
                    for _, extraId in ipairs(profile.extras) do
                        local pos = state.extraPos[extraId] or 1
                        RageUI.List(("Extra n°%d"):format(extraId), opts, pos, nil, {}, true, {
                            onListChange = function(Index, Item)
                                state.extraPos[extraId] = Index
                                if Index == 2 then
                                    SetVehicleExtra(vehicle, extraId, 0)
                                else
                                    SetVehicleExtra(vehicle, extraId, 1)
                                end
                            end
                        })
                    end
                end)

                -- NOUVEAU SOUS-MENU PEINTURES
                RageUI.IsVisible(SubColors, function()
                    -- Préparation de la liste des noms pour RageUI
                    local colorNames = {}
                    for _, v in ipairs(VehicleColors) do table.insert(colorNames, v.label) end

                    -- Couleur Principale
                    RageUI.List("Couleur Principale", colorNames, state.primaryColorPos, nil, {}, true, {
                        onListChange = function(Index, Item)
                            state.primaryColorPos = Index
                            local newPrim = VehicleColors[Index].id
                            local _, currentSec = GetVehicleColours(vehicle)
                            SetVehicleColours(vehicle, newPrim, currentSec)
                        end
                    })

                    -- Couleur Secondaire
                    RageUI.List("Couleur Secondaire", colorNames, state.secondaryColorPos, nil, {}, true, {
                        onListChange = function(Index, Item)
                            state.secondaryColorPos = Index
                            local currentPrim, _ = GetVehicleColours(vehicle)
                            local newSec = VehicleColors[Index].id
                            SetVehicleColours(vehicle, currentPrim, newSec)
                        end
                    })
                end)

                -- OPTIONS → RageUI.List (plaque, vitres, xénon, turbo)
                RageUI.IsVisible(SubOptions, function()
                    -- Vitres
                    local tintItems = {}
                    for _, k in ipairs(state.tintKeys) do table.insert(tintItems, TINTS[k] or ("Index " .. k)) end
                    RageUI.List("Teinte des vitres", tintItems, state.tintPos, "~c~Pas de couleur.", {}, true, {
                        onListChange = function(Index, Item)
                            state.tintPos = Index
                            setWindowTint(vehicle, state.tintKeys[Index])
                        end,
                        onSelected = function(Index, Item)
                            state.tintPos = Index
                            setWindowTint(vehicle, state.tintKeys[Index])
                        end
                    })

                    -- Xénon
                    local onoff = { "OFF", "ON" }
                    RageUI.List("Phares xénon", onoff, state.xenonPos, nil, {}, true, {
                        onListChange = function(Index, Item)
                            state.xenonPos = Index
                            toggleXenon(vehicle, Index == 2)
                        end,
                        onSelected = function(Index, Item)
                            state.xenonPos = Index
                            toggleXenon(vehicle, Index == 2)
                        end
                    })
                end)

                RageUI.IsVisible(RyzeExtra_menu, function()
                    local extras = {}
                    for i = 0, 20 do if DoesExtraExist(vehicle, i) then table.insert(extras, i) end end
                    for _, extraId in ipairs(extras) do
                        local isEnabled = IsVehicleExtraTurnedOn(vehicle, extraId) == 1
                        RageUI.Button("Extra n°" .. extraId, nil,
                            { RightLabel = (isEnabled and " ~g~[Activé]" or " ~r~[Désactivé]") }, true, {
                                onSelected = function()
                                    SetVehicleExtra(vehicle, extraId, isEnabled and 1 or 0)
                                end
                            })
                    end
                end)

                -- Fermeture
                if not RageUI.Visible(RyzeExtra)
                    and not RageUI.Visible(RyzeExtra_menu)
                    and not RageUI.Visible(SubMods)
                    and not RageUI.Visible(SubExtras)
                    and not RageUI.Visible(SubColors) -- AJOUT
                    and not RageUI.Visible(SubOptions) then
                    openMenu = false
                    RyzeExtra = RMenu:DeleteType("RyzeExtra", true)
                end
            end
        end)
    end
end

Citizen.CreateThread(function()
    while true do
        local waitTime = 1500
        if ESX and ESX.PlayerData and ESX.PlayerData.job then
            local playerJob = ESX.PlayerData.job.name
            local jobConfig = Config.Jobs[playerJob]
            if jobConfig and jobConfig.Extra and jobConfig.Extra.Position and IsPedInAnyVehicle(PlayerPedId(), false) and not openMenu then
                local playerCoords = GetEntityCoords(PlayerPedId())
                for k, v in pairs(jobConfig.Extra.Position) do
                    local distance = #(playerCoords - vector3(v.x, v.y, v.z))
                    if distance <= 10.0 then
                        waitTime = 0
                        PRLF_DrawZone(v.x, v.y, v.z - 0.97, 1.2)
                        if distance <= 1.0 then
                            PRLF_HelpPrompt("Appuyez sur [~r~E~w~] pour ouvrir le menu.", vector3(v.x, v.y, v.z))
                            if IsControlJustReleased(1, 51) then
                                Citizen.Wait(1)
                                ExtraMenu(vector3(v.x, v.y, v.z))
                            end
                        end
                    end
                end
            end
        end

        Citizen.Wait(waitTime)
    end
end)

PRLF2_Done('police') -- PRLF_Core2 : fichier chargé jusqu'au bout
