-- variables gardées dans les conteneurs (pas de conflit avec le reste de PRLF_discordRPC)
PRLF_CONTAINER_ENV = PRLF_CONTAINER_ENV or setmetatable({}, { __index = _G })
local _ENV = PRLF_CONTAINER_ENV

local currentRec = GetCurrentResourceName()
local finishLoaded = false

AddEventHandler('onResourceStop', function(rsc)
    if rsc ~= currentRec then return end
    for k, v in pairs(config.pos) do
        if v.entity then
            DeleteEntity(v.entity)
        end
        if v.door1 then
            DeleteEntity(v.door1)
        end
        if v.door2 then
            DeleteEntity(v.door2)
        end
        if v.box then
            DeleteEntity(v.box)
        end
        if v.box2 then
            DeleteEntity(v.box2)
        end
    end
end)

function GetPositionBehind(coords, heading, distance)
    -- Convertir heading en radians
    local angle = math.rad(heading)

    -- Calcul du décalage derrière
    local offsetX = -math.sin(angle) * distance
    local offsetY =  math.cos(angle) * distance

    return vector3(coords.x + offsetX, coords.y + offsetY, coords.z)
end

local function loadModel(model)
    if type(model) == 'string' then model = GetHashKey(model) end
    if not HasModelLoaded(model) then
        RequestModel(model)
        while not HasModelLoaded(model) do Wait(0) end
    end
end

local function loadAnimDict(dict)
    if not HasAnimDictLoaded(dict) then
        RequestAnimDict(dict)
        while not HasAnimDictLoaded(dict) do Wait(0) end
    end
end

local function loadPtfxAsset(asset)
    if not HasNamedPtfxAssetLoaded(asset) then
        RequestNamedPtfxAsset(asset)
        while not HasNamedPtfxAssetLoaded(asset) do Wait(0) end
    end
    UseParticleFxAssetNextCall(asset)
end

local function loadAnimDict(dict)
    RequestAnimDict(dict)
    while not HasAnimDictLoaded(dict) do
        Wait(10)
    end
end

local function createAndAttachDrillProp(ped)
    local propNames = { `tr_prop_tr_grinder_01a`}
    local drill = nil

    for _, hash in ipairs(propNames) do
        if not HasModelLoaded(hash) then
            RequestModel(hash)
            local tries = 0
            while not HasModelLoaded(hash) and tries < 200 do
                Wait(10)
                tries = tries + 1
            end
        end
        if HasModelLoaded(hash) then
            drill = CreateObject(hash, 0.0, 0.0, 0.0, 0, 0, 0)
            break
        end
    end
    if not drill then return nil end

    local bone = GetPedBoneIndex(ped, 57005) 
    
    AttachEntityToEntity(
        drill, ped, bone,
        0.12, 0.02, -0.02, 
        60.0, 200.0, 175.0, 
        true, true, false, true, 1, true
    )
    return drill
end

local function deleteProp(entity)
    if entity and DoesEntityExist(entity) then
        DetachEntity(entity, true, true)
        SetEntityCollision(entity, false, false)
        DeleteEntity(entity)
    end
end

function StartContainerDrill(durationMs, ped)
    durationMs = durationMs or 5000
    ped = ped or PlayerPedId()

    -- Candidats d'anims connues pour le perçage
    local candidates = {
        { dict = "anim@scripted@player@mission@tunf_train_ig1_container_p1@male@", clip = "action" },
        -- { dict = "anim@heists@fleeca_bank@drilling", clip = "drill_open_idle" },   -- autre variante possible
    }

    local chosen = nil
    local clip = nil

    for _, c in ipairs(candidates) do
        loadAnimDict(c.dict)
        TaskPlayAnim(ped, c.dict, c.clip, 4.0, -4.0, -1, 49, 0.0, false, false, false)
        Wait(80)
        if IsEntityPlayingAnim(ped, c.dict, c.clip, 3) then
            chosen = c.dict
            clip = c.clip
            break
        else
            StopAnimTask(ped, c.dict, c.clip, 1.0)
            RemoveAnimDict(c.dict)
        end
    end

    if chosen then
        Wait(1500)
        local drillProp = createAndAttachDrillProp(ped)
        local canceled = false
        CreateThread(function()
            Wait(1500)
            loadPtfxAsset('scr_tn_tr')
            UseParticleFxAssetNextCall('scr_tn_tr')
            sparks = StartParticleFxLoopedOnEntity("scr_tn_tr_angle_grinder_sparks", drillProp, 0.0, 0.25, 0.0, 0.0, 0.0, 0.0, 1.0, false, false, false, 1065353216, 1065353216, 1065353216, 1)
            Wait(2500)
            StopParticleFxLooped(sparks, 1)
        end)

        CreateThread(function()
            local t = GetGameTimer()
            while GetGameTimer() - t < durationMs do
                if not IsEntityPlayingAnim(ped, chosen, clip, 3) then
                    TaskPlayAnim(ped, chosen, clip, 4.0, -4.0, -1, 49, 0.0, false, false, false)
                end
                Wait(200)
            end
            canceled = true
            StopAnimTask(ped, chosen, clip, 1.0)
            RemoveAnimDict(chosen)
            deleteProp(drillProp)
        end)

        return
    end

    TaskStartScenarioInPlace(ped, "WORLD_HUMAN_CONST_DRILL", 0, true)
    Wait(durationMs)
    ClearPedTasks(ped)
end

function GetWorldFromLocalOffset(base, baseHeading, offset)
    local ang = math.rad(baseHeading)
    local x = base.x + offset.x * math.cos(ang) - offset.y * math.sin(ang)
    local y = base.y + offset.x * math.sin(ang) + offset.y * math.cos(ang)
    local z = base.z + offset.z
    return vec3(x, y, z)
end

CreateThread(function()
    Wait(100)
    for k, v in pairs(config.pos) do
        RequestModel(v.props[1])
        while not HasModelLoaded(v.props[1]) do
            Wait(1)
        end
        RequestModel(v.props[2])
        while not HasModelLoaded(v.props[2]) do
            Wait(1)
        end
        RequestModel(v.props[3])
        while not HasModelLoaded(v.props[3]) do
            Wait(1)
        end
        local object = CreateObject(v.props[1], v.pos[1].x, v.pos[1].y, v.pos[1].z-0.98, false, false, false)
        FreezeEntityPosition(object, true)
        SetEntityRotation(object, 0, 0, v.pos[2])
        
        local DOOR_RIGHT_OFFSET = vec3( 1.299927, -3.399414, -0.9 )
        local DOOR_LEFT_OFFSET  = vec3(-1.299804, -3.405518, -0.9 )

        local DOOR_RIGHT_ROT_OFFSET = 0.0
        local DOOR_LEFT_ROT_OFFSET  = 0.0

        local doorRightPos = GetWorldFromLocalOffset(v.pos[1], v.pos[2], DOOR_RIGHT_OFFSET)
        local doorLeftPos  = GetWorldFromLocalOffset(v.pos[1], v.pos[2], DOOR_LEFT_OFFSET)

        local doorRight = CreateObject(v.props[2], doorRightPos, false, false, false)
        SetEntityRotation(doorRight, 0.0, 0.0, v.pos[2] + DOOR_RIGHT_ROT_OFFSET, 2, true)

        local doorLeft = CreateObject(v.props[3], doorLeftPos, false, false, false)
        SetEntityRotation(doorLeft, 0.0, 0.0, v.pos[2] + DOOR_LEFT_ROT_OFFSET, 2, true)

        local object2 = CreateObject('prop_boxpile_02c', v.pos[1].x, v.pos[1].y, v.pos[1].z-0.76, false, false, false)
        FreezeEntityPosition(object2, true)
        SetEntityRotation(object2, 0, 0, v.pos[2])
        
        local object3 = CreateObject('prop_boxpile_06b', GetPositionBehind(vec3(v.pos[1].x, v.pos[1].y, v.pos[1].z-0.76), v.pos[2], 1.9) , false, false, false)
        FreezeEntityPosition(object3, true)
        SetEntityRotation(object3, 0, 0, v.pos[2])
        
        config.pos[k].door1Closed = GetEntityRotation(doorRight, 2).z
        config.pos[k].door2Closed = GetEntityRotation(doorLeft, 2).z
        config.pos[k].isAnimating = false
        config.pos[k].forward = GetPositionBehind(v.pos[1], v.pos[2], -4.2)
        config.pos[k].inside = GetPositionBehind(v.pos[1], v.pos[2], -1.3)
        config.pos[k].entity = object
        config.pos[k].door1 = doorRight
        config.pos[k].door2 = doorLeft
        config.pos[k].box = object2
        config.pos[k].box2 = object3
    end
    finishLoaded = true
end)

CreateThread(function()
    while true do
        local ped = PlayerPedId()
        local wait = 2500 
        local coords = GetEntityCoords(ped)
        for k, v in pairs(config.pos) do
            if v.forward then
                local distance = #(coords - v.forward)
                if distance < 20.0 then
                    wait = 1
                    if not v.isOpen then
                        DrawMarker(25, vec3(v.forward.x, v.forward.y, v.forward.z - 0.97) ,0, 0, 0, 0, 0, 0, 0.7, 0.7, 0.7, 150, 150, 150, 150, 0, 0, 0, 0)
                        if distance < 0.8 then
                            PRLF_DrawPill(vec3(v.forward.x, v.forward.y, v.forward.z + 0.2), 'E', 'Braquer le conteneur')
                            if IsDisabledControlJustPressed(0, 38) then
                                TriggerServerEvent('Yvelt:container:openContainer', k)
                            end
                        end
                    end
                    local distance2 = #(coords - v.inside)
                    if v.inside then
                        DrawMarker(25, vec3(v.inside.x, v.inside.y, v.inside.z - 0.73) ,0, 0, 0, 0, 0, 0, 0.7, 0.7, 0.7, 150, 150, 150, 150, 0, 0, 0, 0)
                        if distance2 < 0.8 then
                            local txt = 'Fouiller les cartons'
                            if not v.isOpen then
                                txt = 'Sortir du conteneur'
                            end
                            PRLF_DrawPill(vec3(v.inside.x, v.inside.y, v.inside.z + 0.2), 'E', txt)
                            if IsDisabledControlJustPressed(0, 38) then
                                if not v.isOpen then
                                    SetEntityCoords(ped, vec3(v.forward.x, v.forward.y, v.forward.z - 0.95))
                                    functions[config.framework].client.displayNotification('~g~Vous êtes sorti du conteneur')
                                else
                                    SetEntityHeading(ped, GetEntityHeading(v.entity))
                                    FreezeEntityPosition(ped, true)
                                    loadAnimDict('mini@repair')
                                    TaskPlayAnim(ped, 'mini@repair', 'fixing_a_ped', 8.0, 8.0, -1, 1, 0, false, false, false)
                                    Wait(5000)
                                    FreezeEntityPosition(ped, false)
                                    ClearPedTasks(ped)
                                    TriggerServerEvent('Yvelt:container:pickupReward', k)
                                end
                            end
                        end
                    end
                end
            end
        end
        Wait(wait)
    end
end)

RegisterNetEvent('Yvelt:container:displayNotification', function(text)
    if GetInvokingResource() then return end

    functions[config.framework].client.displayNotification(text)
end)

AnimationListtt = {
    ['objects'] = {
        'tr_prop_tr_grinder_01a'
    },
    ['animations'] = {
        {'action', 'action_container', 'action_lock', 'action_angle_grinder', 'action_bag'}
    },
    ['sceneObjects'] = {}
}

RegisterNetEvent('Yvelt:container:openContainer', function(index)
    if GetInvokingResource() then return end

    openContainer(index)
end)

function openContainer(k)
    local ped = PlayerPedId()
    local v = config.pos[k]
    if v then
        local coords = GetEntityCoords(ped) 
        local distance = #(coords - v.forward)
        if distance > 1.5 then
            functions[config.framework].client.displayNotification('~r~Vous êtes trop loin...')
        end

        TaskGoStraightToCoord(ped, v.forward.x, v.forward.y, v.forward.z, 1.0, -1, GetEntityHeading(v.entity), 0.5)

        local startTime = GetGameTimer()
        while true do
            Wait(10)
            local playerCoords = GetEntityCoords(ped)
            local distance = #(playerCoords - v.forward)
            
            if distance < 0.3 then
                break
            end
            
            if GetGameTimer() - startTime > 4000 then 
                ClearPedTasks(ped)
                functions[config.framework].client.displayNotification('~r~Trop loin...')
                break
            end
        end

        -- Wait(1500)

        SetEntityCoords(ped, vec3(v.forward.x, v.forward.y, v.forward.z - 0.99))
        SetEntityHeading(ped, GetEntityHeading(v.entity))
        FreezeEntityPosition(ped, true)
        PRLF_ShowBanner(L('ltd.flee_warning'), 30000) -- bandeau Parislife (fuir après 5 min)
        StartContainerDrill(8000)
        
        Wait(7000)
        SetPlayerControl(PlayerId(), true)
        FreezeEntityPosition(ped, false)
        TriggerServerEvent('Yvelt:container:taskOpenContainer', k)
    end
end

local function ClearAttachedProps(ped)
    if not ped then ped = PlayerPedId() end

    local handle, object = FindFirstObject()
    local success
    repeat
        if DoesEntityExist(object) and IsEntityAttachedToEntity(object, ped) then
            DetachEntity(object, true, true)
            DeleteEntity(object)
            print("[DEBUG] Prop attaché supprimé:", object)
        end
        success, object = FindNextObject(handle)
    until not success
    EndFindObject(handle)
end

local function lerp(a, b, t) return a + (b - a) * t end

local DoorAnim = {} 

local function AnimateRotationZ(entity, fromHeading, toHeading, durationMs)
    if not entity or not DoesEntityExist(entity) then return end
    local start = GetGameTimer()
    local elapsed = 0
    while elapsed < durationMs do
        elapsed = GetGameTimer() - start
        local t = math.min(1.0, elapsed / durationMs)
        local h = lerp(fromHeading, toHeading, t)
        SetEntityRotation(entity, 0.0, 0.0, h, 2, true)
        Wait(0)
    end
    -- Clamp à la valeur finale
    SetEntityRotation(entity, 0.0, 0.0, toHeading, 2, true)
end

local function SetContainerDoorsState(index, open)
    local v = config.pos[index]
    if not v or not v.door1 or not v.door2 then return end
    if v.isAnimating then return end
    v.isAnimating = true

    local duration = 2000 -- ms
    local d1_from = GetEntityRotation(v.door1, 2).z
    local d2_from = GetEntityRotation(v.door2, 2).z

    local d1_to, d2_to
    if open then
        d1_to = (v.door1Closed or d1_from) + 120.0
        d2_to = (v.door2Closed or d2_from) - 120.0
    else
        d1_to = (v.door1Closed or d1_from)
        d2_to = (v.door2Closed or d2_from)
    end

    CreateThread(function()
        AnimateRotationZ(v.door1, d1_from, d1_to, duration)
    end)
    CreateThread(function()
        AnimateRotationZ(v.door2, d2_from, d2_to, duration)
        -- Fin d'anim globale (quand la 2 termine)
        v.isAnimating = false
    end)
end

RegisterNetEvent('Yvelt:container:taskChangeContainerState', function(index, isOpen)
    if GetInvokingResource() then return end
    if config.pos[index] then
        config.pos[index].isOpen = isOpen
    end
    SetContainerDoorsState(index, isOpen == true)
end)

local function waitContainerReady(index, timeoutMs)
    timeoutMs = timeoutMs or 8000
    local t0 = GetGameTimer()
    while (not config.pos[index]
        or not config.pos[index].door1
        or not config.pos[index].door2
        or not DoesEntityExist(config.pos[index].door1)
        or not DoesEntityExist(config.pos[index].door2))
    do
        if GetGameTimer() - t0 > timeoutMs then
            return false
        end
        Wait(50)
    end
    return true
end

local function expectedHeadingForDoor(v, isOpen, isRightDoor)
    local closed = isRightDoor and (v.door1Closed or GetEntityRotation(v.door1, 2).z)
                           or (v.door2Closed or GetEntityRotation(v.door2, 2).z)
    if isOpen then
        return closed + (isRightDoor and 120.0 or -120.0)
    else
        return closed
    end
end

local function headingClose(a, b, tol)
    tol = tol or 2.0
    return math.abs((a - b + 540.0) % 360.0 - 180.0) <= tol
end

local function applyContainerState(index, isOpen, force)
    local v = config.pos[index]
    if not v or not v.door1 or not v.door2 then return end

    local d1_target = expectedHeadingForDoor(v, isOpen, true)
    local d2_target = expectedHeadingForDoor(v, isOpen, false)

    local d1_now = GetEntityRotation(v.door1, 2).z
    local d2_now = GetEntityRotation(v.door2, 2).z

    local needAnim = force
        or not headingClose(d1_now, d1_target, 1.5)
        or not headingClose(d2_now, d2_target, 1.5)
        or v.isOpen ~= isOpen

    if needAnim then
        v.isOpen = isOpen == true
        SetContainerDoorsState(index, v.isOpen)
    end
end

RegisterNetEvent('Yvelt:container:syncContainers', function(serverContainers)
    if GetInvokingResource() then return end
    if type(serverContainers) ~= "table" then return end

    for index, data in pairs(serverContainers) do
        local desired = data and data.isOpen == true

        if not waitContainerReady(index, 8000) then
            CreateThread(function()
                if waitContainerReady(index, 15000) then
                    applyContainerState(index, desired, true)
                end
            end)
        else
            applyContainerState(index, desired, false)
        end
    end
end)

local function normDeg(a)
    a = a % 360.0
    if a < 0 then a = a + 360.0 end
    return a
end
function setupContainer(index, isOpen)
    local v = config.pos[index]
    if not v or not v.door1 or not v.door2 then return end

    if not v.door1Closed then v.door1Closed = GetEntityRotation(v.door1, 2).z end
    if not v.door2Closed then v.door2Closed = GetEntityRotation(v.door2, 2).z end

    local d1_target = isOpen and (v.door1Closed + 120.0) or v.door1Closed
    local d2_target = isOpen and (v.door2Closed - 120.0) or v.door2Closed

    SetEntityRotation(v.door1, 0.0, 0.0, normDeg(d1_target), 2, true)
    SetEntityRotation(v.door2, 0.0, 0.0, normDeg(d2_target), 2, true)

    v.isOpen = isOpen == true
    v.isAnimating = false
end

function initialiseConteners(data)
    for k, v in pairs(data) do
        -- if v.isOpen and not config.pos[k].isOpen then
        setupContainer(k, v.isOpen)
    end
end

AddEventHandler('Yvelt:container:taskChangeContainerState', function(index, isOpen)
    -- On corrige en cas d’écart résiduel
    CreateThread(function()
        if waitContainerReady(index, 5000) then
            applyContainerState(index, isOpen == true, false)
        end
    end)
end)

RegisterNetEvent('Yvelt:container:setupContainers', function(data)
    if GetInvokingResource() then return end

    initialiseConteners(data)
end)

CreateThread(function()
    while true do
        Wait(1000)
		if NetworkIsPlayerActive(PlayerId()) then
            TriggerServerEvent('Yvelt:container:callbackConteners')
            break
        end
    end
end)

-- ParislifeRP : l'ancien appel police (E pour accepter, ryze_ltd:getCall) est remplacé par
-- le système d'appels de PRLF_discordRPC (notif dNotif Police / Gendarmerie, [E], point GPS)
