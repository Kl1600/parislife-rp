---@diagnostic disable: param-type-mismatch
-- Menu du magasin de vêtements : interface NUI (design SeedClothes)
-- La logique reste celle d'esx_clothe : skinchanger + items ox_inventory + paiement banque.

local rClothesMenuStatus = false
local handsUp = false

-- La table rClothes est créée dans _init.lua et complétée par cl_camera.lua
-- (OpenCamera / CloseCamera) : on ne la recrée surtout pas ici.
rClothes = rClothes or {}
rClothes.Cart = rClothes.Cart or {}
rClothes.oldSkin = rClothes.oldSkin or {}
rClothes.Gender = rClothes.Gender or "m"

-- Catégories du magasin : nom affiché + composant / prop GTA
local Categories = {
    torso     = { label = "Hauts",      comp = 11 },
    tshirt    = { label = "Sous-hauts", comp = 8 },
    arms      = { label = "Bras",       comp = 3 },
    pants     = { label = "Bas",        comp = 4 },
    shoes     = { label = "Chaussures", comp = 6 },
    decals    = { label = "Calques",    comp = 10 },
    bags      = { label = "Sacs",       comp = 5 },
    chain     = { label = "Chaînes",    comp = 7 },
    bproof    = { label = "Gilet",      comp = 9 },
    helmet    = { label = "Chapeaux",   prop = 0 },
    glasses   = { label = "Lunettes",   prop = 1 },
    ears      = { label = "Oreilles",   prop = 2 },
    watches   = { label = "Montres",    prop = 6 },
    bracelets = { label = "Bracelets",  prop = 7 },
}

function IsPedPeds()
    local pPed = PlayerPedId()
    if IsPedModel(pPed, GetHashKey("mp_m_freemode_01")) then
        return "m"
    elseif IsPedModel(pPed, GetHashKey("mp_f_freemode_01")) then
        return "f"
    else
        return "ped"
    end
end

-- Recopie les vêtements réellement portés dans skinchanger (et renvoie le skin à jour)
local SYNC_COMPONENTS = {
    { 8, 'tshirt_1', 'tshirt_2' }, { 11, 'torso_1', 'torso_2' }, { 3, 'arms', 'arms_2' },
    { 4, 'pants_1', 'pants_2' }, { 6, 'shoes_1', 'shoes_2' }, { 1, 'mask_1', 'mask_2' },
    { 9, 'bproof_1', 'bproof_2' }, { 7, 'chain_1', 'chain_2' }, { 5, 'bags_1', 'bags_2' },
    { 10, 'decals_1', 'decals_2' },
}
local SYNC_PROPS = {
    { 0, 'helmet_1', 'helmet_2' }, { 1, 'glasses_1', 'glasses_2' }, { 2, 'ears_1', 'ears_2' },
    { 6, 'watches_1', 'watches_2' }, { 7, 'bracelets_1', 'bracelets_2' },
}

function SyncSkinchangerWithPed()
    local ped = PlayerPedId()
    local current = {}
    TriggerEvent('skinchanger:getSkin', function(skin)
        if type(skin) == 'table' then current = skin end
    end)
    for _, c in ipairs(SYNC_COMPONENTS) do
        current[c[2]] = GetPedDrawableVariation(ped, c[1])
        current[c[3]] = GetPedTextureVariation(ped, c[1])
    end
    for _, p in ipairs(SYNC_PROPS) do
        local texture = GetPedPropTextureIndex(ped, p[1])
        current[p[2]] = GetPedPropIndex(ped, p[1])
        current[p[3]] = texture >= 0 and texture or 0
    end
    TriggerEvent('skinchanger:loadSkin', current) -- skinchanger repart des vêtements portés
    return current
end

function cartToSkin()
    local change = {}
    for _, v in pairs(rClothes.Cart) do
        change[v.type.id] = v.texture
        change[v.type.id2] = v.texture2
    end

    TriggerEvent('skinchanger:loadSkin', rClothes.oldSkin)
    TriggerEvent('skinchanger:getSkin', function(skin)
        TriggerEvent('skinchanger:loadClothes', skin, change)
    end)
end

---------------------------------------------------------------------
-- Outils
---------------------------------------------------------------------

local function DrawableCount(cat, ped)
    if cat.prop then
        return GetNumberOfPedPropDrawableVariations(ped, cat.prop)
    end
    return GetNumberOfPedDrawableVariations(ped, cat.comp)
end

local function TextureCount(cat, ped, drawable)
    if cat.prop then
        return GetNumberOfPedPropTextureVariations(ped, cat.prop, drawable)
    end
    return GetNumberOfPedTextureVariations(ped, cat.comp, drawable)
end

local function IsBlacklisted(id, drawable)
    local blacklist = Clothes.Blacklist and Clothes.Blacklist[id]
    if not blacklist then return false end
    local gender = rClothes.Gender ~= "ped" and rClothes.Gender or "m"
    return blacklist[gender] ~= nil and blacklist[gender][drawable] == true
end

local function FindInCart(category)
    for k, v in ipairs(rClothes.Cart) do
        if v.type.type == category then
            return v, k
        end
    end
    return nil, nil
end

local function ApplySlot(t, drawable, texture)
    TriggerEvent("skinchanger:change", t.id, drawable)
    TriggerEvent("skinchanger:change", t.id2, texture)
end

local function RevertSlot(t)
    ApplySlot(t, rClothes.oldSkin[t.id] or 0, rClothes.oldSkin[t.id2] or 0)
end

-- Panier tel qu'envoyé à l'interface
local function CartForNui()
    local list = {}
    for _, v in ipairs(rClothes.Cart) do
        list[#list + 1] = {
            category = v.type.type,
            label = v.label,
            drawable = v.texture,
            texture = v.texture2,
        }
    end
    return list
end

-- Panier tel qu'envoyé au serveur (même format que l'ancien menu)
local function CartForServer()
    local list = {}
    for _, v in ipairs(rClothes.Cart) do
        list[#list + 1] = {
            type = { type = v.type.type, id = v.type.id, id2 = v.type.id2 },
            label = v.label,
            texture = v.texture,
            texture2 = v.texture2,
        }
    end
    return list
end

---------------------------------------------------------------------
-- Boutons d'aide en bas de l'écran
---------------------------------------------------------------------

local function SetupInstructionalButtons()
    local scaleform = RequestScaleformMovie("INSTRUCTIONAL_BUTTONS")
    local timeout = GetGameTimer() + 3000
    while not HasScaleformMovieLoaded(scaleform) and GetGameTimer() < timeout do
        Wait(0)
    end

    local buttons = {
        { GetControlInstructionalButton(0, 24, true), "Maintenir + déplacer pour tourner" },
        { GetControlInstructionalButton(0, 14, true), "Zoom avant/arrière" },
        { GetControlInstructionalButton(0, 175, true), "Couleur suivante" },
        { GetControlInstructionalButton(0, 174, true), "Couleur préc." },
    }

    BeginScaleformMovieMethod(scaleform, "CLEAR_ALL")
    EndScaleformMovieMethod()
    BeginScaleformMovieMethod(scaleform, "TOGGLE_MOUSE_BUTTONS")
    ScaleformMovieMethodAddParamBool(false)
    EndScaleformMovieMethod()

    for i, b in ipairs(buttons) do
        BeginScaleformMovieMethod(scaleform, "SET_DATA_SLOT")
        ScaleformMovieMethodAddParamInt(i - 1)
        ScaleformMovieMethodAddParamPlayerNameString(b[1])
        BeginTextCommandScaleformString("STRING")
        AddTextComponentSubstringPlayerName(b[2])
        EndTextCommandScaleformString()
        EndScaleformMovieMethod()
    end

    BeginScaleformMovieMethod(scaleform, "DRAW_INSTRUCTIONAL_BUTTONS")
    ScaleformMovieMethodAddParamInt(-1)
    EndScaleformMovieMethod()

    return scaleform
end

---------------------------------------------------------------------
-- Ouverture / fermeture
---------------------------------------------------------------------

local function CloseMenu()
    if not rClothesMenuStatus then return end
    rClothesMenuStatus = false
    rClothes.InShop = false
    handsUp = false

    SetNuiFocus(false, false)
    SendNUIMessage({ action = "close" })

    TriggerEvent('skinchanger:loadSkin', rClothes.oldSkin)
    rClothes:CloseCamera()
    FreezeEntityPosition(PlayerPedId(), false)
    rClothes.oldSkin = {}
end

function rClothes:OpenMenu()
    if rClothesMenuStatus then
        CloseMenu()
        return
    end

    rClothes.Gender = IsPedPeds()

    TriggerEvent('skinchanger:getData', function(_, maxVals)
        rClothes.MaxVals = maxVals
    end)

    -- ParislifeRP : les tenues sont posées / retirées par l'inventaire directement sur le perso,
    -- sans mettre à jour skinchanger. Sans cette synchronisation, skinchanger gardait l'ANCIENNE
    -- tenue en mémoire et la remettait dès qu'on essayait un vêtement dans le magasin.
    rClothes.oldSkin = SyncSkinchangerWithPed()

    -- Panier d'une visite précédente : on le remet directement sur le perso
    -- (le joueur peut le vider depuis la carte « Mon panier »)
    if #rClothes.Cart >= 1 then
        cartToSkin()
    end

    rClothesMenuStatus = true

    rClothes.InShop = true
    FreezeEntityPosition(PlayerPedId(), true)
    rClothes:OpenCamera()

    SetNuiFocus(true, true)
    SendNUIMessage({
        action = "open",
        gender = rClothes.Gender,
        cart = CartForNui(),
        currency = Clothes.Currency or "€",
        prices = {
            item = Clothes.Prices and Clothes.Prices.item or 50,
            outfit = Clothes.Prices and Clothes.Prices.outfit or 100,
            duplicate = Clothes.Prices and Clothes.Prices.duplicate or 100,
        },
    })

    CreateThread(function()
        local scaleform = SetupInstructionalButtons()
        while rClothesMenuStatus do
            DrawScaleformMovieFullscreen(scaleform, 255, 255, 255, 255, 0)
            DisableControlAction(0, 1, true)
            DisableControlAction(0, 2, true)
            DisableControlAction(0, 200, true)
            Wait(0)
        end
        SetScaleformMovieAsNoLongerNeeded(scaleform)
    end)
end

AddEventHandler('onResourceStop', function(resource)
    if resource == GetCurrentResourceName() and rClothesMenuStatus then
        CloseMenu()
    end
end)

---------------------------------------------------------------------
-- Callbacks de l'interface
---------------------------------------------------------------------

RegisterNUICallback('close', function(_, cb)
    CloseMenu()
    cb({})
end)

RegisterNUICallback('getItems', function(data, cb)
    local cat = Categories[data.category]
    local t = TypeToId(data.category)
    if not cat or not t then return cb({}) end

    local ped = PlayerPedId()
    local items = {}
    -- ParislifeRP : pour les bas, le caleçon (= sans pantalon) est proposé en premier
    local naked = nil
    if data.category == 'pants' then
        naked = IsPedModel(ped, GetHashKey("mp_f_freemode_01")) and 15 or 61
        if naked < DrawableCount(cat, ped) then
            items[1] = { drawable = naked, maxTextures = TextureCount(cat, ped, naked) }
        else
            naked = nil
        end
    end
    for i = 0, DrawableCount(cat, ped) - 1 do
        if i ~= naked and not IsBlacklisted(t.id, i) then
            items[#items + 1] = { drawable = i, maxTextures = TextureCount(cat, ped, i) }
        end
    end
    cb(items)
end)

RegisterNUICallback('selectItem', function(data, cb)
    local category, drawable = data.category, tonumber(data.drawable)
    local cat, t = Categories[category], TypeToId(category)
    if not cat or not t or not drawable then return cb({ cart = CartForNui() }) end

    local entry, index = FindInCart(category)
    if entry and entry.texture == drawable then
        -- Deuxième clic sur le même article : on le retire du panier
        table.remove(rClothes.Cart, index)
        RevertSlot(t)
    else
        if index then table.remove(rClothes.Cart, index) end
        table.insert(rClothes.Cart, {
            type = t,
            label = string.format("%s #%d", cat.label, drawable),
            texture = drawable,
            texture2 = 0,
        })
        ApplySlot(t, drawable, 0)
    end

    cb({ cart = CartForNui() })
end)

RegisterNUICallback('changeTexture', function(data, cb)
    local category = data.category
    local cat = Categories[category]
    local entry = FindInCart(category)
    if not cat or not entry then return cb({ cart = CartForNui() }) end

    local max = TextureCount(cat, PlayerPedId(), entry.texture)
    if max > 1 then
        local dir = tonumber(data.dir) or 1
        entry.texture2 = (entry.texture2 + dir) % max
        ApplySlot(entry.type, entry.texture, entry.texture2)
    end

    cb({ cart = CartForNui() })
end)

RegisterNUICallback('clearCart', function(_, cb)
    for _, v in ipairs(rClothes.Cart) do
        RevertSlot(v.type)
    end
    rClothes.Cart = {}
    cb({ cart = {} })
end)

-- Bouton « Valider » : achète chaque article séparément
RegisterNUICallback('buyItems', function(_, cb)
    cb({})
    if #rClothes.Cart == 0 then return end
    TriggerServerEvent("ryze:buyClothesCart", CartForServer())
    rClothes.Cart = {}
    CloseMenu()
end)

-- Bouton « Créer » : achète le panier comme une tenue
RegisterNUICallback('buyOutfit', function(data, cb)
    cb({})
    local name = tostring(data.name or "")
    if #rClothes.Cart == 0 or #name < 4 or #name > 16 then return end
    TriggerServerEvent("ryze:buyNewTenu", name, CartForServer())
    rClothes.Cart = {}
    CloseMenu()
end)

RegisterNUICallback('duplicate', function(_, cb)
    TriggerServerEvent("ryze:duplicateTenue", "f")
    cb({})
end)

RegisterNUICallback('notify', function(data, cb)
    if data.msg then Clothes.Notify(data.msg) end
    cb({})
end)

RegisterNUICallback('handsUp', function(_, cb)
    local ped = PlayerPedId()
    handsUp = not handsUp
    if handsUp then
        RequestAnimDict("missminuteman_1ig_2")
        local timeout = GetGameTimer() + 2000
        while not HasAnimDictLoaded("missminuteman_1ig_2") and GetGameTimer() < timeout do
            Wait(10)
        end
        TaskPlayAnim(ped, "missminuteman_1ig_2", "handsup_enter", 8.0, -8.0, -1, 50, 0, false, false, false)
    else
        ClearPedTasks(ped)
    end
    cb({})
end)

RegisterNUICallback('rotate', function(data, cb)
    local ped = PlayerPedId()
    local delta = tonumber(data.delta) or 0
    SetEntityHeading(ped, GetEntityHeading(ped) + delta * 0.5)
    cb({})
end)

RegisterNUICallback('zoom', function(data, cb)
    local cam = rClothes.Cam
    if cam and DoesCamExist(cam) then
        local pedCoords = GetEntityCoords(PlayerPedId())
        local camCoords = GetCamCoord(cam)
        local offset = camCoords - pedCoords
        local distance = #offset
        if distance > 0.01 then
            local step = 0.08
            local newDistance = (tonumber(data.delta) or 0) > 0
                and math.min(distance + step, 2.5)
                or math.max(distance - step, 0.7)
            local newPos = pedCoords + offset / distance * newDistance
            SetCamCoord(cam, newPos.x, newPos.y, newPos.z)
        end
    end
    cb({})
end)
