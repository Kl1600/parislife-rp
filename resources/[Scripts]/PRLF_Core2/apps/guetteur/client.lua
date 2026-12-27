local _ENV = PRLF2_Env('guetteur') -- PRLF_Core2 : environnement isolé (Noxis_Guetteur)
local ESX = exports.es_extended:getSharedObject()

local ActiveLookouts = {}
local HiddenLookouts = {}
local SpawnedEntities = {}

local SpotterPedById = {}
local SpotterChairById = {}

local IsSeatedOnSpot = false
local IsInSpotterMode = false
local LastAlertTime = 0

local staffNoClip = false

RegisterNetEvent("territories:setStaffNoClip")
AddEventHandler("territories:setStaffNoClip", function(state)
    staffNoClip = state == true
end)

local function isStaffNoClip()
    return staffNoClip == true
end

function InitGuetteurs()
    for _, entity in pairs(SpawnedEntities) do
        if DoesEntityExist(entity) then DeleteEntity(entity) end
    end

    SpawnedEntities = {}
    SpotterPedById = {}
    SpotterChairById = {}
    SpotterDataById = {}

    Wait(500)
    print('^2[Guetteur] Chargement...^0')

    if Config.Guetteurs then
        for _, data in pairs(Config.Guetteurs) do
            SpawnGuetteurWithChair(data)
        end
    end

    TriggerServerEvent('gemini_guetteur:requestSync')
end

RegisterNetEvent('esx:playerLoaded')
AddEventHandler('esx:playerLoaded', function()
    InitGuetteurs()
end)

AddEventHandler('onResourceStop', function(resource)
    if resource == GetCurrentResourceName() then
        for _, entity in pairs(SpawnedEntities) do
            if DoesEntityExist(entity) then DeleteEntity(entity) end
        end
    end
end)

CreateThread(function()
    if ESX.IsPlayerLoaded() then
        InitGuetteurs()
    end
end)

RegisterCommand('guetteur', function()
    local playerPed = PlayerPedId()
    if not IsSeatedOnSpot then
        ESX.ShowNotification('~r~Vous devez être assis sur une chaise de guetteur !')
        return
    end

    IsInSpotterMode = not IsInSpotterMode

    if IsInSpotterMode then
        ESX.ShowNotification('~g~Mode Guetteur ACTIVÉ.\n~s~Appuyez sur ~y~[E]~s~ pour crier HARA !')
    else
        ESX.ShowNotification('~r~Mode Guetteur DÉSACTIVÉ.')
        local animDict = 'timetable@ron@ig_5_p3'
        RequestAnimDict(animDict)
        while not HasAnimDictLoaded(animDict) do Wait(10) end
        TaskPlayAnim(playerPed, animDict, 'ig_5_p3_base', 8.0, -8.0, -1, 1, 0, false, false, false)
    end
end)

CreateThread(function()
    while true do
        local wait = 1000

        if IsSeatedOnSpot and IsInSpotterMode then
            wait = 0

            ESX.ShowHelpNotification(
                'Appuyez sur ~INPUT_PICKUP~ pour crier ~r~HARA !~s~~n~Tapez /guetteur pour arrêter.'
            )

            if IsControlJustPressed(0, 38) then -- E
                local currentTime = GetGameTimer()
                local cooldown = (Config.AlertSettings and Config.AlertSettings.Cooldown) or 10000

                if currentTime - LastAlertTime > cooldown then
                    LastAlertTime = currentTime

                    TriggerServerEvent('InteractSound_SV:PlayWithinDistance', 50.0, 'hara', 1.0)
                    ESX.ShowNotification('~r~HARA ! HARA !~s~\n~o~ALERTE DONNÉE !')

                    local whistleDict = 'rcmnigel1c'
                    local whistleAnim = 'hailing_whistle_waive_a'
                    RequestAnimDict(whistleDict)
                    local timeout = 0
                    while not HasAnimDictLoaded(whistleDict) and timeout < 50 do
                        Wait(10)
                        timeout = timeout + 1
                    end
                    if HasAnimDictLoaded(whistleDict) then
                        TaskPlayAnim(PlayerPedId(), whistleDict, whistleAnim, 8.0, 2.0, 2000, 50, 0.0, false, false,
                            false)
                    end

                    TriggerServerEvent('gemini_guetteur:manualAlert')

                    SetTimeout(2000, function()
                        if IsSeatedOnSpot then
                            local sitDict = 'timetable@ron@ig_5_p3'
                            RequestAnimDict(sitDict)
                            if HasAnimDictLoaded(sitDict) then
                                TaskPlayAnim(PlayerPedId(), sitDict, 'ig_5_p3_base', 8.0, -8.0, -1, 1, 0, false, false,
                                    false)
                            end
                        end
                    end)
                else
                    ESX.ShowNotification('~r~Attendez un peu !')
                end
            end
        end

        if IsSeatedOnSpot and (IsEntityDead(PlayerPedId()) or IsPedRagdoll(PlayerPedId())) then
            StopSitting()
        end

        Wait(wait)
    end
end)

function StopSitting()
    IsSeatedOnSpot = false
    IsInSpotterMode = false
    ClearPedTasks(PlayerPedId())
    FreezeEntityPosition(PlayerPedId(), false)
end

SpotterDataById = SpotterDataById or {}

function IsGuetteurCop()
    local pd = ESX.GetPlayerData()
    local job = pd and pd.job and pd.job.name
    return job == 'police' or job == 'gn' or job == 'municipale'
end

-- s'asseoir sur la chaise du guetteur (ox_target ou menu contextuel)
function SitOnSpotterChair(data)
    local animDict, animName = 'timetable@ron@ig_5_p3', 'ig_5_p3_base'
    local pPed = PlayerPedId()
    SetEntityCoords(pPed, data.coords.x, data.coords.y, data.coords.z - 1.0)
    SetEntityHeading(pPed, data.coords.w)
    FreezeEntityPosition(pPed, true)

    RequestAnimDict(animDict)
    while not HasAnimDictLoaded(animDict) do Wait(10) end
    TaskPlayAnim(pPed, animDict, animName, 8.0, -8.0, -1, 1, 0, false, false, false)

    IsSeatedOnSpot = true
    ESX.ShowNotification('Tapez ~y~/guetteur~s~ pour commencer.')
    ESX.ShowHelpNotification('Appuyez sur ~INPUT_VEH_EXIT~ (F) ou X pour vous lever.')

    CreateThread(function()
        while IsSeatedOnSpot do
            Wait(1)
            if IsControlJustPressed(0, 73) or IsControlJustPressed(0, 23) then -- X ou F
                StopSitting()
                break
            end
        end
    end)
end

function SpawnGuetteurWithChair(data)
    local model = GetHashKey(data.model)
    local chairModel = GetHashKey('prop_chair_01a')

    RequestModel(model)
    while not HasModelLoaded(model) do Wait(10) end
    RequestModel(chairModel)
    while not HasModelLoaded(chairModel) do Wait(10) end

    local ped = CreatePed(4, model, data.coords.x, data.coords.y, data.coords.z - 1.0, data.coords.w, false, true)
    SetEntityInvincible(ped, true)
    FreezeEntityPosition(ped, true)
    SetBlockingOfNonTemporaryEvents(ped, true)
    SetPedCanBeTargetted(ped, false)
    SetEntityProofs(ped, true, true, true, true, true, true, true, true)
    table.insert(SpawnedEntities, ped)

    local offset = -0.5
    local headingRad = math.rad(data.coords.w)
    local chairX = data.coords.x - (math.sin(headingRad) * offset)
    local chairY = data.coords.y + (math.cos(headingRad) * offset)
    local chairZ = data.coords.z - 1.0

    local chair = CreateObject(chairModel, chairX, chairY, chairZ, false, false, true)
    SetEntityHeading(chair, data.coords.w + 180.0)
    FreezeEntityPosition(chair, true)
    table.insert(SpawnedEntities, chair)

    SpotterPedById[data.id] = ped
    SpotterChairById[data.id] = chair

    local animDict = 'timetable@ron@ig_5_p3'
    local animName = 'ig_5_p3_base'
    RequestAnimDict(animDict)
    while not HasAnimDictLoaded(animDict) do Wait(10) end
    TaskPlayAnim(ped, animDict, animName, 8.0, -8.0, -1, 1, 0, false, false, false)

    if HiddenLookouts[data.id] then
        SetEntityVisible(ped, false)
    end

    SpotterDataById[data.id] = data

    if GetResourceState('ox_target') ~= 'started' then return end

    exports.ox_target:addLocalEntity(chair, {
        {
            name = 'sit_spotter_' .. data.id,
            icon = 'fa-solid fa-chair',
            label = 'S\'asseoir (Guetteur)',
            distance = 1.5,
            canInteract = function()
                return HiddenLookouts[data.id] and not IsSeatedOnSpot
            end,
            onSelect = function() SitOnSpotterChair(data) end
        },
        {
            name = 'restore_spotter_' .. data.id,
            icon = 'fa-solid fa-user-plus',
            label = 'Remettre le PNJ',
            distance = 1.5,
            canInteract = function()
                return HiddenLookouts[data.id] and not IsSeatedOnSpot
            end,
            onSelect = function()
                TriggerServerEvent('gemini_guetteur:restoreNPC', data.id)
            end
        }
    })

    exports.ox_target:addLocalEntity(ped, {
        {
            name = 'hire_spotter_' .. data.id,
            icon = 'fa-solid fa-eye',
            label = ('Engager (%s€)'):format(data.price),
            distance = 2.0,
            canInteract = function()
                return not HiddenLookouts[data.id]
            end,
            onSelect = function()
                TriggerServerEvent('gemini_guetteur:pay', data.id)
            end
        },
        {
            name = 'dismiss_spotter_civ_' .. data.id,
            icon = 'fa-solid fa-user-xmark',
            label = 'Prendre sa place',
            distance = 2.0,
            canInteract = function()
                return not HiddenLookouts[data.id]
            end,
            onSelect = function()
                TriggerServerEvent('gemini_guetteur:dismissNPC', data.id, true)
            end
        },
        {
            name = 'dismiss_spotter_police_' .. data.id,
            icon = 'fa-solid fa-person-military-pointing',
            label = 'Dégage de là ! (Police)',
            distance = 2.0,
            canInteract = function()
                return not HiddenLookouts[data.id] and IsGuetteurCop()
            end,
            onSelect = function()
                TriggerServerEvent('gemini_guetteur:dismissNPC', data.id, false)
            end
        }
    })
end

RegisterNetEvent('gemini_guetteur:clientDismiss', function(spotterId, targetSrc, isForce)
    HiddenLookouts[spotterId] = true

    local ped = SpotterPedById[spotterId]
    if ped and DoesEntityExist(ped) then
        ClearPedTasks(ped)
        FreezeEntityPosition(ped, false)
        SetBlockingOfNonTemporaryEvents(ped, false)

        local targetPed = nil
        if targetSrc then
            local pIndex = GetPlayerFromServerId(targetSrc)
            if pIndex ~= -1 then
                targetPed = GetPlayerPed(pIndex)
            end
        end

        if targetPed and DoesEntityExist(targetPed) then
            if isForce == false then
                TaskSmartFleePed(ped, targetPed, 100.0, -1, true, true)
                SetPedKeepTask(ped, true)
            else
                TaskGoToEntity(ped, targetPed, -1, 2.0, 1.2, 1073741824, 0)
            end
        else
            TaskWanderStandard(ped, 10.0, 10)
        end

        SetTimeout(10000, function()
            if DoesEntityExist(ped) then
                SetEntityVisible(ped, false)
                ClearPedTasksImmediately(ped)
                FreezeEntityPosition(ped, true)
            end
        end)
    end
end)

RegisterNetEvent('gemini_guetteur:syncSpotters', function(serverActive)
    ActiveLookouts = serverActive or {}
end)

RegisterNetEvent('gemini_guetteur:clientRespawn', function(spotterId)
    if IsSeatedOnSpot then return end

    HiddenLookouts[spotterId] = nil

    local data = nil
    for _, v in pairs(Config.Guetteurs) do
        if v.id == spotterId then
            data = v
            break
        end
    end
    if not data then return end

    local ped = SpotterPedById[spotterId]
    if not ped or not DoesEntityExist(ped) then return end

    ClearPedTasksImmediately(ped)
    SetEntityCoords(ped, data.coords.x, data.coords.y, data.coords.z - 1.0, false, false, false, true)
    SetEntityHeading(ped, data.coords.w)

    SetEntityInvincible(ped, true)
    FreezeEntityPosition(ped, true)
    SetBlockingOfNonTemporaryEvents(ped, true)
    SetPedCanBeTargetted(ped, false)
    SetEntityProofs(ped, true, true, true, true, true, true, true, true)
    SetEntityVisible(ped, true)

    local animDict = 'timetable@ron@ig_5_p3'
    RequestAnimDict(animDict)
    while not HasAnimDictLoaded(animDict) do Wait(10) end
    TaskPlayAnim(ped, animDict, 'ig_5_p3_base', 8.0, -8.0, -1, 1, 0, false, false, false)
end)

RegisterNetEvent('gemini_guetteur:activateClient', function(id)
    ESX.ShowNotification('~g~Guetteur activé.~s~')
end)

RegisterNetEvent('gemini_guetteur:policeAlert', function(sourceType, spotterId)
    if spotterId and HiddenLookouts[spotterId] then
        return
    end

    if sourceType == 'pnj' then
        TriggerEvent('InteractSound_CL:PlayOnOne', 'hara', 1.0)
    end

    if sourceType ~= 'joueur' and spotterId then
        local ped = SpotterPedById[spotterId]
        if ped and DoesEntityExist(ped) then
            if not IsEntityVisible(ped) then return end

            local shoutDict = 'missfbi3_ig_0'
            local shoutAnim = 'shout_loop'
            RequestAnimDict(shoutDict)
            while not HasAnimDictLoaded(shoutDict) do Wait(10) end

            TaskPlayAnim(ped, shoutDict, shoutAnim, 8.0, -8.0, 3000, 0, 0, false, false, false)

            SetTimeout(3000, function()
                local sitDict = 'timetable@ron@ig_5_p3'
                RequestAnimDict(sitDict)
                while not HasAnimDictLoaded(sitDict) do Wait(10) end
                TaskPlayAnim(ped, sitDict, 'ig_5_p3_base', 8.0, -8.0, -1, 1, 0, false, false, false)
            end)
        end
    end
end)

-- =====================================================================
--  ParislifeRP : menu contextuel (Alt + clic droit) sur le guetteur et sa chaise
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
    local function add(label, icon, fn, right)
        local id = ECM:AddItem(0, label)
        ECM:LeftIcon(id, icon)
        if right then ECM:RightText(id, right) end
        ECM:CloseOnActivate(id, true)
        ECM:OnActivate(id, function() CreateThread(fn) end)
    end

    ECM:Register(function(_, _, _, hit)
        if not hit or hit == 0 or IsSeatedOnSpot then return end
        local me = PlayerPedId()
        if IsPedInAnyVehicle(me, false) then return end
        for id, data in pairs(SpotterDataById) do
            local ped, chair = SpotterPedById[id], SpotterChairById[id]
            local dist = #(GetEntityCoords(me) - GetEntityCoords(hit))
            if hit == ped and not HiddenLookouts[id] and dist <= 2.5 then
                add('Engager le guetteur', 'fa-solid fa-eye', function() TriggerServerEvent('gemini_guetteur:pay', id) end, ('%s €'):format(data.price))
                add('Prendre sa place', 'fa-solid fa-user-xmark', function() TriggerServerEvent('gemini_guetteur:dismissNPC', id, true) end)
                if IsGuetteurCop() then
                    add('Dégage de là ! (Police)', 'fa-solid fa-person-military-pointing', function() TriggerServerEvent('gemini_guetteur:dismissNPC', id, false) end)
                end
                return
            end
            if (hit == chair or hit == ped) and HiddenLookouts[id] and dist <= 2.0 then
                add("S'asseoir (Guetteur)", 'fa-solid fa-chair', function() SitOnSpotterChair(data) end)
                add('Remettre le PNJ', 'fa-solid fa-user-plus', function() TriggerServerEvent('gemini_guetteur:restoreNPC', id) end)
                return
            end
        end
    end)
end)

PRLF2_Done('guetteur') -- PRLF_Core2 : fichier chargé jusqu'au bout
