local _ENV = PRLF_Core.Env("barber") -- environnement isolé du module (évite les conflits de variables)
if not PRLF_Core.IsEnabled("barber") then return end

-- =====================================================================
--  COIFFEUR — même design et mêmes options que le barber de la base :
--  Cheveux (+ dégradés), Barbe, Corps, Sourcils, Maquillage, Visage,
--  réinitialisation, paiement par banque, mode métier « coiffeur ».
-- =====================================================================
ESX = exports["es_extended"]:getSharedObject()

local menuOpen = false
local cam = nil
local original = nil      -- skin au moment de l'ouverture
local decorations = {}    -- tatouages / dégradés possédés (pour l'aperçu)
local currentFade = nil   -- dégradé choisi dans le menu (hash) ou false = aucun

-- ---------------------------------------------------------------------
--  Dégradés (ZONE_HAIR de data/tattoos.json, comme la base)
-- ---------------------------------------------------------------------
local AllDecorations = json.decode(LoadResourceFile(GetCurrentResourceName(), 'data/tattoos.json') or '[]') or {}
local HairFades = { male = {}, female = {} }
local HairFadeSet = {}
for _, t in ipairs(AllDecorations) do
    if t.Zone == "ZONE_HAIR" then
        if t.HashNameMale and t.HashNameMale ~= "" then
            HairFades.male[#HairFades.male + 1] = { hash = t.HashNameMale, collection = t.Collection, name = t.Name }
            HairFadeSet[t.HashNameMale] = t.Collection
        end
        if t.HashNameFemale and t.HashNameFemale ~= "" then
            HairFades.female[#HairFades.female + 1] = { hash = t.HashNameFemale, collection = t.Collection, name = t.Name }
            HairFadeSet[t.HashNameFemale] = t.Collection
        end
    end
end

local function IsMale() return GetEntityModel(PlayerPedId()) == `mp_m_freemode_01` end
local function FadeList() return IsMale() and HairFades.male or HairFades.female end

-- ---------------------------------------------------------------------
--  Réglages par catégorie (mêmes catégories que la base)
--  type : style (‹ n / max ›), opacity (0-10), palette (couleurs du jeu), fade
-- ---------------------------------------------------------------------
local function overlay(i) return function() return GetNumHeadOverlayValues(i) end end

local CATEGORIES = {
    { id = "hair", label = "Cheveux", icon = "hair", fields = {
        { key = "hair_1",       label = "Style de cheveux",     type = "style",   count = function(ped) return GetNumberOfPedDrawableVariations(ped, 2) end },
        { key = "hair_color_1", label = "Couleur primaire",     type = "palette", palette = "hair" },
        { key = "hair_color_2", label = "Couleur secondaire",   type = "palette", palette = "hair" },
        { key = "fade",         label = "Dégradé",              type = "fade" },
    } },
    { id = "beard", label = "Barbe", icon = "beard", fields = {
        { key = "beard_1", label = "Style de barbe", type = "style", opacityKey = "beard_2", count = overlay(1) },
        { key = "beard_2", label = "Opacité",        type = "opacity" },
        { key = "beard_3", label = "Couleur",        type = "palette", palette = "hair" },
    } },
    { id = "body", label = "Corps", icon = "body", fields = {
        { key = "chest_1", label = "Pilosité du torse",      type = "style", opacityKey = "chest_2", count = overlay(10) },
        { key = "chest_2", label = "Opacité",                type = "opacity" },
        { key = "chest_3", label = "Couleur",                type = "palette", palette = "hair" },
        { key = "bodyb_1", label = "Imperfections du corps", type = "style", opacityKey = "bodyb_2", count = overlay(11) },
        { key = "bodyb_2", label = "Opacité",                type = "opacity" },
    } },
    { id = "brows", label = "Sourcils", icon = "brows", fields = {
        { key = "eyebrows_1", label = "Style de sourcils", type = "style", opacityKey = "eyebrows_2", count = overlay(2) },
        { key = "eyebrows_2", label = "Opacité",           type = "opacity" },
        { key = "eyebrows_3", label = "Couleur",           type = "palette", palette = "hair" },
    } },
    { id = "makeup", label = "Maquillage", icon = "makeup", fields = {
        { key = "makeup_1",   label = "Maquillage des yeux",   type = "style", opacityKey = "makeup_2", count = overlay(4) },
        { key = "makeup_2",   label = "Opacité",               type = "opacity" },
        { key = "blush_1",    label = "Fard à joues",          type = "style", opacityKey = "blush_2", count = overlay(5) },
        { key = "blush_2",    label = "Opacité",               type = "opacity" },
        { key = "blush_3",    label = "Couleur du fard",       type = "palette", palette = "makeup" },
        { key = "lipstick_1", label = "Rouge à lèvres",        type = "style", opacityKey = "lipstick_2", count = overlay(8) },
        { key = "lipstick_2", label = "Opacité",               type = "opacity" },
        { key = "lipstick_3", label = "Couleur du rouge",      type = "palette", palette = "makeup" },
    } },
    { id = "face", label = "Visage", icon = "face", fields = {
        { key = "blemishes_1",  label = "Imperfections",       type = "style", opacityKey = "blemishes_2",  count = overlay(0) },
        { key = "blemishes_2",  label = "Opacité",             type = "opacity" },
        { key = "age_1",        label = "Vieillissement",      type = "style", opacityKey = "age_2",        count = overlay(3) },
        { key = "age_2",        label = "Opacité",             type = "opacity" },
        { key = "complexion_1", label = "Teint",               type = "style", opacityKey = "complexion_2", count = overlay(6) },
        { key = "complexion_2", label = "Opacité",             type = "opacity" },
        { key = "sun_1",        label = "Dommages du soleil",  type = "style", opacityKey = "sun_2",        count = overlay(7) },
        { key = "sun_2",        label = "Opacité",             type = "opacity" },
        { key = "moles_1",      label = "Taches de rousseur",  type = "style", opacityKey = "moles_2",      count = overlay(9) },
        { key = "moles_2",      label = "Opacité",             type = "opacity" },
    } },
}

-- Clés autorisées (le menu ne peut rien modifier d'autre) et leurs bornes
local ALLOWED = {}
for _, c in ipairs(CATEGORIES) do
    for _, f in ipairs(c.fields) do ALLOWED[f.key] = f end
end

local function BuildPalette(getColor, count)
    local list = {}
    for i = 0, count - 1 do
        local r, g, b = getColor(i)
        list[#list + 1] = { r, g, b }
    end
    return list
end

-- Notif dNotif « Parislife RP » (logo + sous-titre « Coiffeur »)
local function Notify(msg)
    PRLF_Core.Notify(msg, "Coiffeur")
end
RegisterNetEvent('wBarber:Notify', Notify)

-- ---------------------------------------------------------------------
--  Dégradés : aperçu = décorations possédées (sans les anciens dégradés)
--  + le dégradé choisi
-- ---------------------------------------------------------------------
local function OwnedFade()
    for _, v in ipairs(decorations) do
        if HairFadeSet[v.nameHash] then return v.nameHash end
    end
    return nil
end

local function DrawDecorations(fadeHash)
    local ped = PlayerPedId()
    ClearPedDecorations(ped)
    for _, v in ipairs(decorations) do
        if not HairFadeSet[v.nameHash] then
            for _ = 1, (v.Count or 1) do SetPedDecoration(ped, v.collection, v.nameHash) end
        end
    end
    if fadeHash and HairFadeSet[fadeHash] then
        SetPedDecoration(ped, HairFadeSet[fadeHash], fadeHash)
    end
end

-- ---------------------------------------------------------------------
--  Ouverture / fermeture
-- ---------------------------------------------------------------------
local function BuildMenuData()
    local ped = PlayerPedId()
    local skin = original or {}
    local values, categories = {}, {}

    local fades = FadeList()
    local fadeOptions = { { label = "Aucun" } }
    for _, f in ipairs(fades) do
        local label = GetLabelText(f.name)
        if not label or label == "NULL" then label = f.name end
        fadeOptions[#fadeOptions + 1] = { label = label }
    end

    for _, c in ipairs(CATEGORIES) do
        local fields = {}
        for _, f in ipairs(c.fields) do
            local max
            if f.type == "style" then max = math.max(f.count(ped) or 1, 1)
            elseif f.type == "opacity" then max = 11
            elseif f.type == "fade" then max = #fadeOptions
            else max = (f.palette == "makeup") and GetNumMakeupColors() or GetNumHairColors() end
            f.max = max

            if f.type == "fade" then
                local owned, idx = OwnedFade(), 0
                for i, fd in ipairs(fades) do if fd.hash == owned then idx = i end end
                values[f.key] = idx
            else
                local v = math.floor(tonumber(skin[f.key]) or 0)
                values[f.key] = math.min(math.max(v, 0), max - 1)
            end
            fields[#fields + 1] = {
                key = f.key, label = f.label, type = f.type, palette = f.palette, max = max,
                opacityKey = f.opacityKey, options = (f.type == "fade") and fadeOptions or nil,
            }
        end
        categories[#categories + 1] = { id = c.id, label = c.label, icon = c.icon, fields = fields }
    end

    local palettes = {
        hair = BuildPalette(GetPedHairRgbColor, GetNumHairColors()),
        makeup = BuildPalette(GetPedMakeupRgbColor, GetNumMakeupColors()),
    }
    return categories, palettes, values
end

local function CloseBarber(keepLook)
    if not menuOpen then return end
    menuOpen = false
    SetNuiFocus(false, false)
    SendNUIMessage({ action = "barberClose" })

    if not keepLook then
        ESX.TriggerServerCallback('esx_skin:getPlayerSkin', function(skin)
            TriggerEvent('skinchanger:loadSkin', skin)
        end)
        DrawDecorations(OwnedFade())
    end

    RenderScriptCams(false, true, 500, true, true)
    if cam and DoesCamExist(cam) then DestroyCam(cam, false) end
    cam = nil
    FreezeEntityPosition(PlayerPedId(), false)
    TriggerServerEvent('wBarber:EndService')
end

local function OpenBarber()
    if menuOpen then return end
    menuOpen = true
    currentFade = nil

    local ped = PlayerPedId()
    FreezeEntityPosition(ped, true)
    TriggerEvent("skinchanger:getSkin", function(skin) original = skin end)

    -- tatouages / dégradés possédés (pour l'aperçu des dégradés)
    local p = promise.new()
    ESX.TriggerServerCallback('SmallTattoos:GetPlayerTattoos', function(list) p:resolve(list or {}) end)
    decorations = Citizen.Await(p) or {}

    local categories, palettes, values = BuildMenuData()

    local headCoords = GetPedBoneCoords(ped, 0x796e, 0.0, 0.0, 0.0)
    local camCoords = GetOffsetFromEntityInWorldCoords(ped, 0.35, Barber.CameraDistance or 0.45, 0.65)
    cam = CreateCam("DEFAULT_SCRIPTED_CAMERA", true)
    SetCamCoord(cam, camCoords.x, camCoords.y, camCoords.z)
    -- Le menu est à gauche : on vise à gauche de la tête pour que le visage
    -- apparaisse dans la moitié droite de l'écran.
    local target = vector3(headCoords.x, headCoords.y, headCoords.z)
    local dir = target - camCoords
    local right = vector3(dir.y, -dir.x, 0.0)
    if #right > 0.001 then
        target = target - (right / #right) * (#dir * (Barber.CameraShift or 0.42))
    end
    PointCamAtCoord(cam, target.x, target.y, target.z)
    SetCamActive(cam, true)
    RenderScriptCams(true, true, 500, true, true)

    SendNUIMessage({ action = "barberOpen", categories = categories, palettes = palettes, values = values, price = Barber.Price })
    SetNuiFocus(true, true)

    CreateThread(function()
        while menuOpen do
            DisableAllControlActions(0)
            Wait(0)
        end
    end)
end

-- Achat validé par le serveur : on sauvegarde et on garde la coupe
RegisterNetEvent('wBarber:Save')
AddEventHandler('wBarber:Save', function()
    TriggerEvent("skinchanger:getSkin", function(skin)
        TriggerServerEvent('esx_skin:save', skin)
    end)
    CloseBarber(true)
end)

RegisterNetEvent('wBarber:Failed', function()
    SendNUIMessage({ action = "barberUnlock" })
end)

-- ---------------------------------------------------------------------
--  Actions de l'interface
-- ---------------------------------------------------------------------
RegisterNUICallback("barber_change", function(data, cb)
    cb("ok")
    if not menuOpen or type(data) ~= "table" then return end
    local f = ALLOWED[data.key]
    if not f then return end
    local v = math.floor(tonumber(data.value) or 0)
    v = math.min(math.max(v, 0), (f.max or 1) - 1)

    if f.type == "fade" then
        local fd = FadeList()[v]
        currentFade = fd and fd.hash or false
        DrawDecorations(currentFade or nil)
        return
    end
    TriggerEvent("skinchanger:change", f.key, v)
end)

-- Réinitialiser : on revient à l'apparence d'avant l'ouverture
RegisterNUICallback("barber_reset", function(_, cb)
    cb("ok")
    if not menuOpen or not original then return end
    TriggerEvent('skinchanger:loadSkin', original)
    currentFade = nil
    DrawDecorations(OwnedFade())
    local _, _, values = BuildMenuData()
    SendNUIMessage({ action = "barberValues", values = values })
end)

RegisterNUICallback("barber_buy", function(_, cb)
    cb("ok")
    if not menuOpen then return end
    -- currentFade : nil = pas touché, false = « Aucun », sinon le hash choisi
    TriggerServerEvent('wBarber:Buy', currentFade)
end)

-- Rotation du personnage (cliquer-glisser sur l'écran)
RegisterNUICallback("barber_rotate", function(data, cb)
    cb("ok")
    if not menuOpen then return end
    local dx = math.max(-200, math.min(200, tonumber(data and data.dx) or 0))
    local ped = PlayerPedId()
    SetEntityHeading(ped, GetEntityHeading(ped) + dx * 0.5)
end)

RegisterNUICallback("barber_close", function(_, cb)
    cb("ok")
    CloseBarber(false)
end)

-- ---------------------------------------------------------------------
--  Mode métier : un coiffeur prend un client en charge
-- ---------------------------------------------------------------------
RegisterNetEvent('wBarber:ServiceOpen', function(employeeName)
    if menuOpen then return end
    Notify(("Tu es pris en charge par ~b~%s~s~."):format(employeeName or "un coiffeur"))
    OpenBarber()
end)

local function NearestPlayer(maxDist)
    local myPed = PlayerPedId()
    local myPos = GetEntityCoords(myPed)
    local best, bestDist = nil, maxDist
    for _, pl in ipairs(GetActivePlayers()) do
        if pl ~= PlayerId() then
            local d = #(GetEntityCoords(GetPlayerPed(pl)) - myPos)
            if d <= bestDist then best, bestDist = GetPlayerServerId(pl), d end
        end
    end
    return best
end

local function Interact()
    ESX.TriggerServerCallback('wBarber:State', function(state)
        state = state or { mode = "self" }
        if state.mode == "locked" then
            Notify("~r~" .. (state.message or Barber.JobMode.LockedMessage))
        elseif state.mode == "service" then
            local target = NearestPlayer(Barber.JobMode.ServiceDistance or 3.0)
            if not target then
                Notify("~r~Aucun client proche à coiffer.")
            else
                TriggerServerEvent('wBarber:StartService', target)
            end
        else
            OpenBarber()
        end
    end)
end

-- ---------------------------------------------------------------------
--  Bulle « E Coiffeur » au-dessus du point
-- ---------------------------------------------------------------------
local promptVisible = false

local function HidePrompt()
    if promptVisible then
        SendNUIMessage({ action = "hidePrompt", id = "barber" })
        promptVisible = false
    end
end

local function ShowPrompt(pos)
    HidePrompt()
    PRLF_Core.DrawPill(pos + vector3(0.0, 0.0, 1.15), 'E', 'Coiffeur')
end

CreateThread(function()
    while true do
        local interval = 500
        local playerPos = GetEntityCoords(PlayerPedId())
        local nearest, nearestDist = nil, 9999.0

        for _, zone in pairs(Barber.Pos) do
            local d = #(playerPos - zone)
            if d < nearestDist then nearest, nearestDist = zone, d end
        end

        if nearest and nearestDist <= (Barber.PromptDistance or 10.0) and not menuOpen then
            interval = 0
            DrawMarker(22, nearest, 0.0, 0.0, 0.0, 0, 0.0, 0.0, 0.45, 0.45, 0.45, 15, 36, 99, 180, false, true, 2, false, false, false, false)
            ShowPrompt(nearest)
            if nearestDist <= (Barber.OpenDistance or 1.2) and IsControlJustPressed(0, 51) then
                HidePrompt()
                Interact()
            end
        else
            HidePrompt()
        end

        Wait(interval)
    end
end)

AddEventHandler("onResourceStop", function(res)
    if res == GetCurrentResourceName() and menuOpen then
        CloseBarber(false)
    end
end)
