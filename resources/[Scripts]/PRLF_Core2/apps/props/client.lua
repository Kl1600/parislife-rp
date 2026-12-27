local _ENV = PRLF2_Env('props') -- PRLF_Core2 : environnement isolé (PRLF_Props)
-- Trash Props (client)
-- Fix principal: removeTarget déclaré AVANT usage (évite nil au clearAll)
-- Bonus: safe guards si ox_target pas démarré / entity invalide

local spawned = {}        -- [id] = entity
local spawnedOwner = {}   -- [id] = ownerServerId
local placing = false

ESX = exports["es_extended"]:getSharedObject()
local PlayerData = {}

-- =========================
-- Helpers / Forward declarations
-- =========================

local function hasRemoveJob()
    local job = PlayerData.job and PlayerData.job.name
    return job and Config.RemoveJobs and Config.RemoveJobs[job] == true
end

-- ✅ NOTIF COMME AVANT (feed GTA)
local function notify(msg)
    BeginTextCommandThefeedPost("STRING")
    AddTextComponentSubstringPlayerName(msg)
    EndTextCommandThefeedPostTicker(false, false)
end

local function ensureModel(model)
    local hash = joaat(model)
    if not IsModelInCdimage(hash) then return nil end
    RequestModel(hash)
    while not HasModelLoaded(hash) do Wait(0) end
    return hash
end

-- ✅ IMPORTANT: déclaré avant clearAll (sinon nil au démarrage)
local function removeTarget(entity)
    if not entity or not DoesEntityExist(entity) then return end
    if GetResourceState('ox_target') ~= 'started' then return end

    pcall(function()
        exports.ox_target:removeLocalEntity(entity)
    end)
end

-- le joueur a-t-il le droit de retirer ce prop ? (ox_target et menu contextuel)
function canRemove(id)
    if Config.PickupPolicy == 'anyone' then
        return true
    end
    if spawnedOwner[id] == GetPlayerServerId(PlayerId()) then
        return true
    end
    return hasRemoveJob()
end

local function addTarget(id, entity)
    if not entity or not DoesEntityExist(entity) then return end
    if GetResourceState('ox_target') ~= 'started' then return end

    exports.ox_target:addLocalEntity(entity, {
        {
            name = ('trashprops_remove_%s'):format(id),
            label = 'Retirer',
            icon = 'fa-solid fa-trash',
            distance = 2.0,

            -- ✅ cache l’option si pas autorisé
            canInteract = function() return canRemove(id) end,

            onSelect = function()
                TriggerServerEvent('trashprops:remove', id)
            end
        }
    })
end

local function spawnProp(entry)
    if not entry or not entry.id or not entry.model or not entry.coords then return end
    if spawned[entry.id] and DoesEntityExist(spawned[entry.id]) then return end

    local hash = ensureModel(entry.model)
    if not hash then return end

    local obj = CreateObject(hash, entry.coords.x, entry.coords.y, entry.coords.z, false, false, false)
    if not DoesEntityExist(obj) then
        SetModelAsNoLongerNeeded(hash)
        return
    end

    SetEntityHeading(obj, entry.heading or 0.0)

    -- ✅ Anti "je suis dedans": collision OFF puis ON + freeze
    SetEntityCollision(obj, false, false)
    FreezeEntityPosition(obj, true)
    SetEntityInvincible(obj, true)
    SetEntityAsMissionEntity(obj, true, true)

    CreateThread(function()
        Wait(0)
        if DoesEntityExist(obj) then
            SetEntityCollision(obj, true, true)
            FreezeEntityPosition(obj, true)
        end
    end)

    spawned[entry.id] = obj
    spawnedOwner[entry.id] = entry.owner

    addTarget(entry.id, obj)
    SetModelAsNoLongerNeeded(hash)
end

local function endPlacement(obj, hash)
    if obj and DoesEntityExist(obj) then DeleteEntity(obj) end
    placing = false
    if hash then SetModelAsNoLongerNeeded(hash) end
end

local function startPlacement(model)
    if placing then return end
    placing = true

    local hash = ensureModel(model)
    if not hash then
        notify("~r~Modèle invalide.")
        placing = false
        return
    end

    local ped = PlayerPedId()

    local distance = 3.0
    local offsetZ = 0.0
    local onGround = false

    -- Preview devant le joueur (stable)
    local pCoords = GetEntityCoords(ped)
    local headingPed = GetEntityHeading(ped)
    local rad = math.rad(headingPed)
    local fwd2d = vector3(-math.sin(rad), math.cos(rad), 0.0)
    local startCoords = pCoords + fwd2d * distance

    local obj = CreateObject(hash, startCoords.x, startCoords.y, startCoords.z, false, false, true)
    if not DoesEntityExist(obj) then
        endPlacement(nil, hash)
        return
    end

    SetEntityAlpha(obj, 170, false)
    SetEntityCollision(obj, false, false)
    SetEntityCompletelyDisableCollision(obj, true, true)
    FreezeEntityPosition(obj, true)
    SetEntityInvincible(obj, true)
    SetEntityDynamic(obj, false)
    SetEntityLodDist(obj, 1000)

    notify("~g~E~s~ poser | ~b~←/→~s~ tourner | ~b~↑/↓~s~ hauteur | ~b~ALT~s~ sol")

    while placing do
        Wait(0)

        -- joueur peut bouger, on bloque juste tirs/coups
        DisableControlAction(0, 24, true)  -- ATTACK
        DisableControlAction(0, 25, true)  -- AIM
        DisableControlAction(0, 37, true)  -- WEAPON WHEEL
        DisableControlAction(0, 140, true)
        DisableControlAction(0, 141, true)
        DisableControlAction(0, 142, true)
        DisablePlayerFiring(ped, true)

        -- coords stables : forward 2D basé sur heading + lissage
        pCoords = GetEntityCoords(ped)
        headingPed = GetEntityHeading(ped)
        rad = math.rad(headingPed)
        fwd2d = vector3(-math.sin(rad), math.cos(rad), 0.0)

        local targetCoords = vector3(
            pCoords.x + fwd2d.x * distance,
            pCoords.y + fwd2d.y * distance,
            pCoords.z + offsetZ
        )

        local cur = GetEntityCoords(obj)
        local smooth = 0.25
        local newPos = cur + (targetCoords - cur) * smooth
        SetEntityCoordsNoOffset(obj, newPos.x, newPos.y, newPos.z, false, false, false)

        -- Toggle sol (ALT)
        if IsControlJustPressed(0, 19) then
            onGround = not onGround
            if onGround then PlaceObjectOnGroundProperly(obj) end
        end

        if onGround then
            PlaceObjectOnGroundProperly(obj)
        end

        -- Rotation (← →)
        local h = GetEntityHeading(obj)
        if IsControlPressed(0, 175) then
            SetEntityHeading(obj, h + 1.0)
        elseif IsControlPressed(0, 174) then
            SetEntityHeading(obj, h - 1.0)
        end

        -- Distance (molette)
        if IsControlPressed(0, 14) and distance >= 0.5 then
            distance = distance - 0.05
        elseif IsControlPressed(0, 15) and distance <= 7.0 then
            distance = distance + 0.05
        end

        -- Hauteur (↑ ↓)
        if IsControlPressed(0, 172) then
            offsetZ = math.min(offsetZ + 0.05, 4.0)
        elseif IsControlPressed(0, 173) then
            offsetZ = offsetZ - 0.05
        end

        -- Poser (E)
        if IsControlJustPressed(0, 51) then
            local finalCoords = GetEntityCoords(obj)
            local finalHeading = GetEntityHeading(obj)

            -- anti trop proche
            local pedCoords = GetEntityCoords(ped)
            local distToPed = #(finalCoords - pedCoords)
            if distToPed < 1.2 then
                notify("~r~Trop proche, recule un peu.")
            else
                endPlacement(obj, hash)
                TriggerServerEvent('trashprops:add', model, { x = finalCoords.x, y = finalCoords.y, z = finalCoords.z }, finalHeading)
                notify("~g~Prop posé.")
                break
            end
        end

        -- Annuler (BACKSPACE)
        if IsControlJustPressed(0, 194) then
            endPlacement(obj, hash)
            notify("~y~Placement annulé.")
            break
        end
    end
end

local function DrawText3D(coords, text)
    local camCoords = GetGameplayCamCoord()
    local dist = #(coords - camCoords)

    -- 🎯 scale dynamique (plus gros + stable)
    local scale = 1.2
    if dist > 5.0 then
        scale = scale * (5.0 / dist)
    end

    SetTextScale(scale, scale)
    SetTextFont(4)
    SetTextProportional(1)
    SetTextColour(255, 255, 255, 255)
    SetTextDropshadow(0, 0, 0, 0, 255)
    SetTextEdge(2, 0, 0, 0, 200)
    SetTextOutline()
    SetTextCentre(true)

    SetDrawOrigin(coords.x, coords.y, coords.z, 0)
    BeginTextCommandDisplayText("STRING")
    AddTextComponentSubstringPlayerName(text)
    EndTextCommandDisplayText(0.0, 0.0)
    ClearDrawOrigin()
end

-- =========================
-- Player data init
-- =========================

CreateThread(function()
    while true do
        local data = ESX.GetPlayerData()
        if data and data.job then
            PlayerData = data
            break
        end
        Wait(200)
    end
end)

RegisterNetEvent('esx:playerLoaded', function(xPlayer)
    PlayerData = xPlayer
end)

RegisterNetEvent('esx:setJob', function(job)
    PlayerData.job = job
end)

-- =========================
-- Events props sync
-- =========================

RegisterNetEvent("trashprops:clearAll", function()
    for id, ent in pairs(spawned) do
        if ent and DoesEntityExist(ent) then
            removeTarget(ent)
            DeleteEntity(ent)
        end
        spawned[id] = nil
        spawnedOwner[id] = nil
    end
end)

RegisterNetEvent("trashprops:spawnAll", function(list)
    for _, entry in ipairs(list or {}) do
        spawnProp(entry)
    end
end)

RegisterNetEvent("trashprops:spawnOne", function(entry)
    spawnProp(entry)
end)

RegisterNetEvent("trashprops:removeOne", function(id)
    local ent = spawned[id]
    if ent and DoesEntityExist(ent) then
        removeTarget(ent)
        DeleteEntity(ent)
    end
    spawned[id] = nil
    spawnedOwner[id] = nil
end)

RegisterNetEvent('trashprops:limitReached', function(max)
    notify(("~r~Limite atteinte.~s~ Tu peux poser максимум ~b~%d~s~ poubelles."):format(max))
end)

CreateThread(function()
    Wait(2000)
    TriggerServerEvent("trashprops:requestAll")
end)

-- =========================
-- Points + TextUI + Markers
-- =========================

local inZone = false
local currentPoint = nil

CreateThread(function()
    while true do
        Wait(300)

        local ped = PlayerPedId()
        local pCoords = GetEntityCoords(ped)

        inZone = false
        currentPoint = nil

        for _, point in ipairs(Config.PlacePoints or {}) do
            local dist = #(pCoords - point.coords)
            if dist <= point.radius then
                inZone = true
                currentPoint = point
                break
            end
        end

        if inZone and currentPoint then
            lib.showTextUI('[E] Poser une poubelle', { position = 'right-center' })
        else
            lib.hideTextUI()
        end
    end
end)

CreateThread(function()
    while true do
        Wait(0)
        if inZone and currentPoint and not placing then
            if IsControlJustPressed(0, 51) then -- E
                startPlacement(currentPoint.model)
            end
        end
    end
end)

CreateThread(function()
    while true do
        local sleep = 1000
        local ped = PlayerPedId()
        local coords = GetEntityCoords(ped)

        for _, p in ipairs(Config.PlacePoints or {}) do
            local dist = #(coords - p.coords)

            if dist < 15.0 then
                sleep = 0
                DrawMarker(
                    1,
                    p.coords.x, p.coords.y, p.coords.z - 1.0,
                    0.0, 0.0, 0.0,
                    0.0, 0.0, 0.0,
                    1.5, 1.5, 0.6,
                    255, 255, 255, 120,
                    false, true, 2, false, nil, nil, false
                )
            end
        end

        Wait(sleep)
    end
end)

CreateThread(function()
    while true do
        local sleep = 1000
        local ped = PlayerPedId()
        local coords = GetEntityCoords(ped)

        for _, p in ipairs(Config.PlacePoints or {}) do
            local dist = #(coords - p.coords)

            if dist < 20.0 then
                sleep = 0
                DrawText3D(
                    vector3(p.coords.x, p.coords.y, p.coords.z + 1.8),
                    "~g~[E] ~s~Prendre une Poubelle"
                )
            end
        end

        Wait(sleep)
    end
end)


-- =====================================================================
--  ParislifeRP : menu contextuel (Alt + clic droit) : « Retirer » sur un prop posé
-- =====================================================================
local function FindCtx()
    if GetResourceState('PRLF_Core2') == 'started' then return 'PRLF_Core2' end
    if GetResourceState('ContextMenuV6') == 'started' then return 'ContextMenuV6' end
end

CreateThread(function()
    local res = FindCtx()
    while not res do Wait(1000) res = FindCtx() end
    Wait(1500)
    local ECM = exports[res]
    ECM:Register(function(_, _, _, hit)
        if not hit or hit == 0 or not DoesEntityExist(hit) then return end
        for id, ent in pairs(spawned) do
            if ent == hit then
                if not canRemove(id) then return end
                if #(GetEntityCoords(PlayerPedId()) - GetEntityCoords(hit)) > 2.5 then return end
                local item = ECM:AddItem(0, 'Retirer')
                ECM:LeftIcon(item, 'fa-solid fa-trash')
                ECM:CloseOnActivate(item, true)
                ECM:OnActivate(item, function() TriggerServerEvent('trashprops:remove', id) end)
                return
            end
        end
    end)
end)

PRLF2_Done('props') -- PRLF_Core2 : fichier chargé jusqu'au bout
