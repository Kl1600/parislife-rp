local _ENV = PRLF_Core.Env("farm") -- environnement isolé du module (évite les conflits de variables)
if not PRLF_Core.IsEnabled("farm") then return end

-- =========================================================
-- mission.lua (MoneyBags) - OPTI + COMPLET
-- ✅ Un seul point actif (évite pairs() sur toute la table)
-- ✅ Wait adaptatif (loin=1000 / moyen=250 / proche=0)
-- ✅ Marker/Help seulement quand utile
-- ✅ Respawn propre + nettoyage
-- =========================================================

missionStarted = false

local activeCollectPoints = {}
local collectBlips = {}
local usedPoints = {}
local lastMissionAction = 0

-- ✅ Track d’un seul point actif
local activePointIndex = nil

local function GetActivePoint()
    if not activePointIndex then return nil, nil end
    return activeCollectPoints[activePointIndex], activePointIndex
end

function InitializeCollectSystem()
    PRLF_Core.Notify(Config.Notification.mission_started)
    ActivateRandomCollectPoint()

    Citizen.CreateThread(function()
        while Config.MoneyBags.enabled and missionStarted do
            local sleep = 1000
            local ped = PlayerPedId()
            local pCoords = GetEntityCoords(ped)

            local point, idx = GetActivePoint()
            if point and point.active and not point.collected then
                local dist = #(pCoords - point.coords)

                -- ✅ Adaptatif : on évite le Wait(0) quand on est loin
                if dist < 80.0 then
                    sleep = 250
                end

                if dist < 50.0 then
                    sleep = 0

                    DrawMarker(
                        Config.Marker.Type,
                        point.coords.x, point.coords.y, point.coords.z - 1.0,
                        0.0, 0.0, 0.0,
                        0.0, 0.0, 0.0,
                        Config.Marker.Scale, Config.Marker.Scale, Config.Marker.Scale,
                        255, 255, 0, 200,
                        false, true, 2, false, nil, nil, false
                    )

                    if dist < 3.0 then
                        ESX.ShowHelpNotification(Config.Notification.collect)

                        if IsControlJustPressed(0, Config.General.ActionKey) then
                            CollectMoneyBag(idx)
                        end
                    end
                end
            end

            Citizen.Wait(sleep)
        end
    end)
end

function ActivateRandomCollectPoint()
    local availablePoints = {}

    for i, point in ipairs(Config.MoneyBags.collectPoints) do
        if not usedPoints[i] then
            availablePoints[#availablePoints + 1] = { index = i, point = point }
        end
    end

    if #availablePoints == 0 then
        usedPoints = {}
        for i, point in ipairs(Config.MoneyBags.collectPoints) do
            availablePoints[#availablePoints + 1] = { index = i, point = point }
        end
    end

    local selected = availablePoints[math.random(1, #availablePoints)]
    if not selected then return end

    local pointIndex = selected.index
    local point = selected.point

    usedPoints[pointIndex] = true

    activeCollectPoints[pointIndex] = {
        coords = point.coords,
        active = true,
        collected = false
    }

    activePointIndex = pointIndex -- ✅ un seul point actif
    CreateCollectBlip(pointIndex, point)
    PRLF_Core.Notify(Config.Notification.new_point)
end

function ActivateCollectPoint(index)
    if index > #Config.MoneyBags.collectPoints then index = 1 end

    local point = Config.MoneyBags.collectPoints[index]
    if not point then return end

    activeCollectPoints[index] = {
        coords = point.coords,
        active = true,
        collected = false
    }

    activePointIndex = index -- ✅ un seul point actif
    CreateCollectBlip(index, point)

    if index ~= 1 then
        PRLF_Core.Notify(Config.Notification.new_point)
    end
end

function CreateCollectBlip(index, point)
    if collectBlips[index] then
        RemoveBlip(collectBlips[index])
        collectBlips[index] = nil
    end

    local blip = AddBlipForCoord(point.coords.x, point.coords.y, point.coords.z)
    SetBlipSprite(blip, point.blip.sprite)
    SetBlipColour(blip, point.blip.color)
    SetBlipScale(blip, point.blip.scale)
    SetBlipAsShortRange(blip, true)

    BeginTextCommandSetBlipName("STRING")
    AddTextComponentString(point.blip.name)
    EndTextCommandSetBlipName(blip)

    collectBlips[index] = blip
    SetNewWaypoint(point.coords.x, point.coords.y)
end

function CollectMoneyBag(index)
    local point = activeCollectPoints[index]
    if not point or point.collected then return end

    point.collected = true

    if collectBlips[index] then
        RemoveBlip(collectBlips[index])
        collectBlips[index] = nil
    end

    local ped = PlayerPedId()
    local animDict = "pickup_object"
    local animName = "pickup_low"

    RequestAnimDict(animDict)
    while not HasAnimDictLoaded(animDict) do
        Citizen.Wait(10)
    end

    TaskPlayAnim(ped, animDict, animName, 8.0, -8.0, 1500, 0, 0, false, false, false)
    Citizen.Wait(1500)

    -- ✅ Serveur: dans ton code serveur tu prends (pointIndex) uniquement
    -- Si tu veux garder moneyPerBag, laisse le 2e argument, sinon enlève-le.
    TriggerServerEvent('ryze_farm:collectMoneyBag', index)

    -- ✅ Désactive le point actif jusqu’au respawn
    activePointIndex = nil

    Citizen.SetTimeout(Config.MoneyBags.respawnTime, function()
        if missionStarted then
            ActivateRandomCollectPoint()
        end
    end)
end

function StartMission()
    local currentTime = GetGameTimer()

    if currentTime - lastMissionAction < Config.MoneyBags.missionCooldown then
        local remainingTime = math.ceil((Config.MoneyBags.missionCooldown - (currentTime - lastMissionAction)) / 1000)
        PRLF_Core.Notify(string.format(Config.Notification.cooldown, remainingTime, "démarrer"))
        return
    end

    if missionStarted then return end

    missionStarted = true
    lastMissionAction = currentTime
    InitializeCollectSystem()
end

function StopMission()
    local currentTime = GetGameTimer()

    if currentTime - lastMissionAction < Config.MoneyBags.missionCooldown then
        local remainingTime = math.ceil((Config.MoneyBags.missionCooldown - (currentTime - lastMissionAction)) / 1000)
        PRLF_Core.Notify(string.format(Config.Notification.cooldown, remainingTime, "arrêter"))
        return
    end

    missionStarted = false
    lastMissionAction = currentTime

    activeCollectPoints = {}
    usedPoints = {}
    activePointIndex = nil

    for _, blip in pairs(collectBlips) do
        if DoesBlipExist(blip) then
            RemoveBlip(blip)
        end
    end
    collectBlips = {}

    PRLF_Core.Notify(Config.Notification.mission_stopped)
end

-- ParislifeRP : arrêt forcé à la fin du service (sans délai)
function ForceStopMission()
    if not missionStarted then return end
    missionStarted = false
    lastMissionAction = GetGameTimer()
    activeCollectPoints = {}
    usedPoints = {}
    activePointIndex = nil
    for _, blip in pairs(collectBlips) do
        if DoesBlipExist(blip) then RemoveBlip(blip) end
    end
    collectBlips = {}
    PRLF_Core.Notify(Config.Notification.mission_stopped)
end
