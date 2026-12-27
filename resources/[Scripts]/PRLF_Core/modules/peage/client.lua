if not PRLF_Core.IsEnabled("peage") then return end

ESX = exports["es_extended"]:getSharedObject()

--------------------------------------------------------------------------------
--                PROMPT FLOTTANT (repris de PRLF_Loc)
--------------------------------------------------------------------------------

local promptVisible = false

local function HidePeagePrompt()
    if promptVisible then
        SendNUIMessage({ action = "hidePrompt", id = "peage" })
        promptVisible = false
    end
end

local function ShowPeagePrompt(coords, label)
    HidePeagePrompt()
    PRLF_Core.DrawPill(coords + vector3(0.0, 0.0, 1.15), 'E', label or 'Payer le péage')
end

AddEventHandler('onResourceStop', function(resourceName)
    if GetCurrentResourceName() == resourceName then
        HidePeagePrompt()
    end
end)

local barriers   = {}   -- [index] = entity
local barrierBusy = {}  -- [index] = true pendant l'animation (évite les conflits)
local barrierOpen = {}  -- [index] = true tant que la barrière est levée (bloque/débloque les véhicules)
local doorHashes = {}   -- [index] = hash utilisé pour ce point avec le système de portes du jeu
local PlayerData = {}

Citizen.CreateThread(function()
    while ESX.GetPlayerData().job == nil do Citizen.Wait(500) end
    PlayerData = ESX.GetPlayerData()
end)

RegisterNetEvent('esx:setJob')
AddEventHandler('esx:setJob', function(job)
    PlayerData.job = job
end)

--------------------------------------------------------------------------------
--                RÉCUPÉRATION DE LA BARRIÈRE MAPPÉE (déjà placée en jeu)
--------------------------------------------------------------------------------

-- ParislifeRP : on ne touche PLUS aux barrières du mapping.
-- Tourner / déplacer un objet fixe de la carte (ymap) chaque image faisait crasher certains
-- joueurs près du péage (RAGE error ERR_GEN_ENT_CONT_3). À la place :
--   1) la barrière du mapping est cachée à cet endroit (CreateModelHide),
--   2) on pose NOTRE barrière (objet de script, local) au même endroit, qu'on peut tourner sans risque.
-- La barrière est créée quand le joueur approche et supprimée quand il s'éloigne.
local BARRIER_SPAWN_DIST = 120.0
local hiddenAt = {}   -- [index] = vector3 où le modèle du mapping est caché
local barrierPos = {} -- [index] = vector3 position exacte de la barrière d'origine

local function CreateBarrier(index, point)
    local hash = GetHashKey(ConfigPeage.BarrierModel)
    local c = point.barrierCoords

    RequestModel(hash)
    local waited = 0
    while not HasModelLoaded(hash) and waited < 3000 do
        Citizen.Wait(50)
        waited = waited + 50
    end
    if not HasModelLoaded(hash) then return end

    -- position exacte de la barrière du mapping (si elle est chargée), sinon celle de la config
    local pos = barrierPos[index]
    if not pos then
        local mapObj = GetClosestObjectOfType(c.x, c.y, c.z, 5.0, hash, false, false, false)
        if mapObj ~= 0 and not NetworkGetEntityIsNetworked(mapObj) then
            pos = GetEntityCoords(mapObj)
        else
            pos = c
        end
        barrierPos[index] = pos
    end

    -- cache la barrière du mapping (une seule fois par point)
    if not hiddenAt[index] then
        CreateModelHide(pos.x, pos.y, pos.z, 1.5, hash, true)
        hiddenAt[index] = pos
    end

    local obj = CreateObjectNoOffset(hash, pos.x, pos.y, pos.z, false, false, false)
    SetModelAsNoLongerNeeded(hash)
    if obj == 0 then return end
    SetEntityRotation(obj, ConfigPeage.BarrierClosedAngle, 0.0, point.barrierHeading or 0.0, 2, true)
    FreezeEntityPosition(obj, true)
    SetEntityInvincible(obj, true)
    barriers[index] = obj
    barrierOpen[index] = false
end

local function DeleteBarrier(index)
    local obj = barriers[index]
    if obj and DoesEntityExist(obj) then DeleteEntity(obj) end
    barriers[index] = nil
end

Citizen.CreateThread(function()
    while true do
        local coords = GetEntityCoords(PlayerPedId())
        for index, point in ipairs(ConfigPeage.Points) do
            local near = #(coords - point.barrierCoords) <= BARRIER_SPAWN_DIST
            local exists = barriers[index] and DoesEntityExist(barriers[index])
            if near and not exists then
                CreateBarrier(index, point)
            elseif not near and exists and not barrierBusy[index] then
                DeleteBarrier(index)
            end
        end
        Citizen.Wait(1500)
    end
end)

AddEventHandler('onResourceStop', function(resourceName)
    if GetCurrentResourceName() ~= resourceName then return end
    local hash = GetHashKey(ConfigPeage.BarrierModel)
    for index in pairs(barriers) do DeleteBarrier(index) end
    for _, pos in pairs(hiddenAt) do RemoveModelHide(pos.x, pos.y, pos.z, 1.5, hash, false) end
end)

--------------------------------------------------------------------------------
--                ANIMATION DE LA BARRIÈRE
--------------------------------------------------------------------------------

local function AnimateBarrier(index, targetAngle)
    local obj = barriers[index]
    if not obj or not DoesEntityExist(obj) then return end

    Citizen.CreateThread(function()
        local rot = GetEntityRotation(obj)
        local speed = ConfigPeage.BarrierRotationSpeed or 2.0
        while DoesEntityExist(obj) and math.abs(rot.x - targetAngle) > 0.5 do
            if rot.x < targetAngle then
                rot = vector3(math.min(rot.x + speed, targetAngle), rot.y, rot.z)
            else
                rot = vector3(math.max(rot.x - speed, targetAngle), rot.y, rot.z)
            end
            SetEntityRotation(obj, rot.x, rot.y, rot.z, 2, true)
            Citizen.Wait(0)
        end
    end)
end

local function OpenBarrier(index)
    if barrierBusy[index] then return end
    barrierBusy[index] = true
    barrierOpen[index] = true

    AnimateBarrier(index, ConfigPeage.BarrierOpenAngle)

    Citizen.SetTimeout(ConfigPeage.BarrierOpenDuration, function()
        AnimateBarrier(index, ConfigPeage.BarrierClosedAngle)
        barrierOpen[index] = false
        Citizen.SetTimeout(2000, function()
            barrierBusy[index] = false
        end)
    end)
end

--------------------------------------------------------------------------------
--                EXEMPTION DE JOB
--------------------------------------------------------------------------------

local function IsExempt()
    if not PlayerData.job then return false end
    for _, job in ipairs(ConfigPeage.ExemptJobs) do
        if PlayerData.job.name == job then
            return true
        end
    end
    return false
end

--------------------------------------------------------------------------------
--                THREAD PRINCIPAL : MARQUEURS + INTERACTION
--------------------------------------------------------------------------------

local paying = {}

--------------------------------------------------------------------------------
--                SON D'APPROCHE (interact-sound, 100m, cooldown 5 min)
--------------------------------------------------------------------------------

local lastSoundPlayed = 0

local function TryPlayApproachSound(coords)
    local now = GetGameTimer()
    if now - lastSoundPlayed < ConfigPeage.SoundCooldownMs then return end

    for _, point in ipairs(ConfigPeage.Points) do
        if #(coords - point.coords) <= ConfigPeage.SoundDistance then
            lastSoundPlayed = now
            if GetResourceState('interact-sound') == 'started' then
                TriggerEvent('InteractSound_CL:PlayOnOne', ConfigPeage.SoundName, ConfigPeage.SoundVolume)
            end
            break
        end
    end
end

--------------------------------------------------------------------------------
--                TOUCHE N : FORCER LA BARRIÈRE LA PLUS PROCHE (staff)
--------------------------------------------------------------------------------

RegisterCommand('peage_forcekey', function()
    local ped = PlayerPedId()
    local coords = GetEntityCoords(ped)
    local closestIndex, closestDist = nil, nil

    for index, point in ipairs(ConfigPeage.Points) do
        local d = #(coords - point.coords)
        if not closestDist or d < closestDist then
            closestDist = d
            closestIndex = index
        end
    end

    if closestIndex and closestDist <= ConfigPeage.MarkerDistance then
        local plate = nil
        if IsPedInAnyVehicle(ped, false) then
            plate = GetVehicleNumberPlateText(GetVehiclePedIsIn(ped, false))
        end
        TriggerServerEvent('peage:forceNearby', closestIndex, plate, coords)
    end
end, false)

RegisterKeyMapping('peage_forcekey', 'Péage : forcer la barrière la plus proche', 'keyboard', 'N')

RegisterNetEvent('peage:openBarrier')
AddEventHandler('peage:openBarrier', function(index)
    OpenBarrier(index)
end)

Citizen.CreateThread(function()
    while true do
        local wait = 800
        local ped = PlayerPedId()
        local coords = GetEntityCoords(ped)
        local inVeh = IsPedInAnyVehicle(ped, false)
        local veh = inVeh and GetVehiclePedIsIn(ped, false) or nil

        TryPlayApproachSound(coords)

        -- On ne traite qu'UN SEUL point actif à la fois pour le blocage du
        -- véhicule et le prompt (le plus proche/pertinent) — plusieurs péages
        -- proches les uns des autres ne doivent pas s'écraser mutuellement
        -- dans la même frame.
        local brakeIndex, brakeDist = nil, nil
        local interactIndex, interactPoint, interactDist = nil, nil, nil

        for index, point in ipairs(ConfigPeage.Points) do
            local dist = #(coords - point.coords)
            local barrierDist = #(coords - point.barrierCoords)

            if dist <= ConfigPeage.MarkerDistance or barrierDist <= ConfigPeage.MarkerDistance then
                wait = 0

                -- Réaffirme l'état "fermé" en continu, tant que personne n'a
                -- payé — certains props de type barrière ont une animation
                -- native déclenchée par la proximité d'un véhicule, qu'un
                -- simple réglage au chargement ne suffit pas à bloquer.
                if not barrierOpen[index] and not barrierBusy[index] then
                    local obj = barriers[index]
                    if obj and DoesEntityExist(obj) then
                        SetEntityRotation(obj, ConfigPeage.BarrierClosedAngle, 0.0, point.barrierHeading or 0.0, 2, true)
                    end
                end

                if inVeh and not barrierOpen[index] and dist <= ConfigPeage.BrakeDistance then
                    if not brakeDist or dist < brakeDist then
                        brakeDist = dist
                        brakeIndex = index
                    end
                end

                if dist <= ConfigPeage.InteractDistance and inVeh then
                    if not interactDist or dist < interactDist then
                        interactDist = dist
                        interactIndex = index
                        interactPoint = point
                    end
                end
            end
        end

        -- Freinage / blocage : uniquement pour le point le plus proche.
        if inVeh and brakeIndex then
            if brakeDist <= ConfigPeage.BlockDistance then
                SetVehicleForwardSpeed(veh, 0.0)
                SetEntityVelocity(veh, 0.0, 0.0, 0.0)
                SetVehicleHandbrake(veh, true)
                SetVehicleBrakeLights(veh, true)
                FreezeEntityPosition(veh, true)
            else
                FreezeEntityPosition(veh, false)
                SetVehicleHandbrake(veh, false)
                SetVehicleBrakeLights(veh, true)
                local ratio = (brakeDist - ConfigPeage.BlockDistance) / (ConfigPeage.BrakeDistance - ConfigPeage.BlockDistance)
                ratio = math.max(0.0, math.min(1.0, ratio))
                local maxSpeed = ConfigPeage.BrakeMinSpeed + (ConfigPeage.BrakeTopSpeed - ConfigPeage.BrakeMinSpeed) * ratio
                SetVehicleMaxSpeed(veh, maxSpeed)
            end
        elseif inVeh then
            FreezeEntityPosition(veh, false)
            SetVehicleHandbrake(veh, false)
            SetVehicleBrakeLights(veh, false)
            SetVehicleMaxSpeed(veh, 0.0) -- 0 = remet la vitesse max par défaut du véhicule
        end

        -- Prompt de paiement : uniquement pour le point le plus proche.
        if interactIndex then
            local index = interactIndex
            local point = interactPoint

            if IsExempt() then
                if not paying[index] then
                    ShowPeagePrompt(point.ticketCoords or point.coords, "Vous êtes exempté de péage — Appuyez sur E pour passer")

                    if IsControlJustReleased(0, 38) then
                        paying[index] = true
                        TriggerServerEvent('peage:pay', index, GetVehicleNumberPlateText(veh))
                        Citizen.SetTimeout(2000, function() paying[index] = false end)
                    end
                end
            elseif not paying[index] then
                ShowPeagePrompt(point.ticketCoords or point.coords, ("Payer le péage (%d€) — (N pour forcer)"):format(ConfigPeage.Price))

                if IsControlJustReleased(0, 38) then
                    paying[index] = true
                    TriggerServerEvent('peage:pay', index, GetVehicleNumberPlateText(veh))
                    Citizen.SetTimeout(2000, function() paying[index] = false end)
                end
            end
        else
            HidePeagePrompt()
        end

        Citizen.Wait(wait)
    end
end)

--------------------------------------------------------------------------------
--                NOTIFICATIONS SERVEUR → CLIENT
--------------------------------------------------------------------------------

RegisterNetEvent('peage:notify')
AddEventHandler('peage:notify', function(message, color)
    PRLF_Core.Notify(message)
end)
