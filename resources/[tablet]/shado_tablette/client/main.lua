local isOpen = false
local props = {}
local currentAnim = nil
local animToken = 0

local ALLOWED = {
    list = true, get = true, create = true, save = true, signOfficer = true, finalize = true,
    delete = true, nearby = true, identity = true, requestSign = true, show = true, giveCopy = true,
    signSubmit = true, init = true,
    s_get = true, s_save = true, s_reset = true, s_members = true, s_grant = true, s_audit = true,
    n_list = true, n_read = true,
}

local function isAllowed(name)
    return type(name) == 'string' and (ALLOWED[name] == true or name:sub(1, 2) == 'j_' or name:sub(1, 5) == 'duty_' or name:sub(1, 2) == 't_')
end

local function serverCall(name, payload)
    local p = promise.new()
    ESX.TriggerServerCallback('shado_pv:' .. name, function(res) p:resolve(res) end, payload or {})
    return Citizen.Await(p)
end

local function notifyTablet(text, kind, title)
    TriggerEvent('shado_pv:notify', { cat = 'systeme', kind = kind or 'info', title = title or 'Tablette', text = text })
end

local function sharedConfig()
    local orgs = {}
    for key, org in pairs(Config.Orgs) do
        orgs[key] = {
            label = org.label,
            short = org.short,
            layout = org.layout or 'pn',
            place = org.place,
            unitCode = org.unitCode,
            unitShort = org.unitShort,
            header = org.header,
            unitIntro = org.unitIntro,
            unit = org.unit,
            residence = org.residence,
            stamp = org.stamp,
            opjLabel = org.opjLabel,
        }
    end
    return {
        orgs = orgs,
        types = Config.Types,
        templates = Config.Templates or {},
        cadres = Config.Cadres or {},
        snippets = Config.Snippets or {},
        copies = { enabled = Config.Copies.enabled, requireClosed = Config.Copies.requireClosed },
        maxContent = Config.MaxContentLength,
        defaultTheme = Config.DefaultTheme or 'light',
        natinf = Config.Natinf,
        legalArticles = Config.LegalArticles,
        command = Config.Command,
        tribunal = Config.Justice and Config.Justice.tribunal or nil,
    }
end

local function loadAsset(hasLoaded, request, asset)
    request(asset)
    local timeout = GetGameTimer() + 3000
    while not hasLoaded(asset) do
        if GetGameTimer() > timeout then return false end
        Wait(10)
    end
    return true
end

local function stopAnim()
    animToken = animToken + 1
    for _, obj in ipairs(props) do
        if DoesEntityExist(obj) then DeleteEntity(obj) end
    end
    props = {}
    if currentAnim then
        StopAnimTask(PlayerPedId(), currentAnim.dict, currentAnim.anim, 1.0)
        currentAnim = nil
    end
end

local function startAnim(style)
    local A = Config.Animation
    if not A or not A.enabled then return end
    local anim = A[style] or A.write
    stopAnim()
    local token = animToken

    local ped = PlayerPedId()
    if IsPedInAnyVehicle(ped, false) or IsEntityDead(ped) then return end
    if not loadAsset(HasAnimDictLoaded, RequestAnimDict, anim.dict) then return end
    for _, p in ipairs(anim.props) do
        if not loadAsset(HasModelLoaded, RequestModel, GetHashKey(p.model)) then return end
    end
    if token ~= animToken or not isOpen then return end

    local coords = GetEntityCoords(ped)
    for _, p in ipairs(anim.props) do
        local model = GetHashKey(p.model)
        local obj = CreateObject(model, coords.x, coords.y, coords.z + 0.2, true, true, false)
        SetModelAsNoLongerNeeded(model)
        SetEntityCollision(obj, false, false)
        AttachEntityToEntity(obj, ped, GetPedBoneIndex(ped, p.bone),
            p.pos[1], p.pos[2], p.pos[3], p.rot[1], p.rot[2], p.rot[3], true, true, false, true, 1, true)
        props[#props + 1] = obj
    end
    currentAnim = anim

    while token == animToken and isOpen do
        ped = PlayerPedId()
        if not IsEntityPlayingAnim(ped, anim.dict, anim.anim, 3) then
            TaskPlayAnim(ped, anim.dict, anim.anim, 3.0, 3.0, -1, 49, 0, false, false, false)
        end
        Wait(500)
    end
end

local setOpen
local watching = false

local function watchDeath()
    if watching then return end
    watching = true
    CreateThread(function()
        while isOpen do
            if IsEntityDead(PlayerPedId()) then
                SendNUIMessage({ action = 'close' })
                setOpen(false)
                break
            end
            Wait(500)
        end
        watching = false
    end)
end

setOpen = function(state, style)
    isOpen = state
    SetNuiFocus(state, state)
    if state then
        watchDeath()
        CreateThread(function() startAnim(style) end)
    else
        stopAnim()
    end
end

local function showUI(data)
    data.config = sharedConfig()
    SendNUIMessage({ action = 'open', data = data })
    setOpen(true, data.mode == 'readonly' and 'read' or 'write')
end

local function openArchive(module)
    if isOpen then return end
    local res = serverCall('init')
    if not res or res.error then
        return notifyTablet(res and res.error or 'Accès refusé.', 'warn')
    end
    res.mode = 'archive'
    res.module = module
    showUI(res)
end

-- ParislifeRP : il faut avoir l'objet tablette sur soi (acheté au LTD) pour ouvrir la tablette.
-- Elle s'ouvre en utilisant l'objet dans l'inventaire ou avec les raccourcis 1 à 5.
local function hasTabletItem()
    local item = Config.Item
    if not item or item == '' then return true end
    if GetResourceState('ox_inventory') ~= 'started' then return true end
    local ok, count = pcall(function() return exports.ox_inventory:Search('count', item) end)
    if not ok then return true end -- en cas de souci avec l'inventaire, on ne bloque pas le service
    return (tonumber(count) or 0) > 0
end

local function needTablet()
    if hasTabletItem() then return false end
    notifyTablet(Config.ItemMissing or 'Il vous faut une tablette sur vous (en vente au LTD).', 'warn')
    return true
end

local function openMainTablet()
    CreateThread(function()
        if not isOpen and UrssafTryOpen() then return end
        if not isOpen and not SecoursTryOpen() then openArchive() end
    end)
end

-- ParislifeRP : plus de commande ni de touche, la tablette s'ouvre uniquement avec l'objet
-- (Config.AllowCommand = true pour remettre /tablette, /justice et /pointeuse)
if Config.AllowCommand then
    RegisterCommand(Config.Command, function()
        if needTablet() then return end
        openMainTablet()
    end, false)
end

-- utilisation de l'objet tablette (clic dans l'inventaire ou touches 1 à 5)
exports('useTablet', function()
    if isOpen then return end
    openMainTablet()
end)

if Config.AllowCommand and Config.Justice and Config.Justice.enabled and Config.Justice.command then
    RegisterCommand(Config.Justice.command, function()
        if needTablet() then return end
        CreateThread(function() openArchive('dossiers') end)
    end, false)
end

if Config.AllowCommand and Config.Duty and Config.Duty.enabled ~= false and Config.Duty.command then
    RegisterCommand(Config.Duty.command, function()
        if needTablet() then return end
        CreateThread(function() openArchive('pointeuse') end)
    end, false)
end

if Config.OpenKey then
    RegisterKeyMapping(Config.Command, 'Ouvrir la tablette', 'keyboard', Config.OpenKey)
end

exports('open', function(module)
    CreateThread(function() openArchive(module) end)
end)

exports('useCopy', function(_, slot)
    local meta = slot and slot.metadata or {}
    if meta.doc_id then
        CreateThread(function()
            local res = serverCall('readDoc', { docId = meta.doc_id })
            if not res or res.error then
                return notifyTablet(res and res.error or 'Document illisible.', 'warn')
            end
            showUI({ mode = 'readonly', copy = true, doc = res.doc })
        end)
        return
    end
    local copyId = meta.copy_id
    if not copyId then return notifyTablet('Document illisible.', 'warn') end
    CreateThread(function()
        local res = serverCall('readCopy', { copyId = copyId })
        if not res or res.error then
            return notifyTablet(res and res.error or 'Document illisible.', 'warn')
        end
        showUI({ mode = 'readonly', copy = true, pv = res.pv })
    end)
end)

RegisterNetEvent('shado_pv:view', function(data)
    if type(data) ~= 'table' or type(data.pv) ~= 'table' then return end
    showUI(data)
    if data.mode == 'sign' then
        notifyTablet('Un procès-verbal vous est présenté pour signature.', 'info', 'Signature')
    end
end)

RegisterNetEvent('shado_pv:refresh', function(data)
    SendNUIMessage({ action = 'refresh', data = data })
end)

RegisterNetEvent('shado_pv:jrefresh', function(data)
    if isOpen then SendNUIMessage({ action = 'jrefresh', data = data }) end
end)

RegisterNetEvent('shado_pv:notify', function(data)
    if type(data) == 'string' then data = { cat = 'systeme', kind = 'info', title = 'Justice', text = data } end
    if type(data) ~= 'table' then return end
    local cfg = Config.Notify or {}
    data.sound = cfg.sound ~= false
    data.volume = cfg.volume or 0.45
    data.duration = data.duration or cfg.duration or 9000
    data.command = Config.Command
    SendNUIMessage({ action = 'notify', data = data })
end)

RegisterNUICallback('request', function(data, cb)
    if type(data) ~= 'table' or not isAllowed(data.name) then
        return cb({ error = 'Action inconnue.' })
    end
    local res = serverCall(data.name, data.payload) or { error = 'Pas de réponse du serveur.' }
    if data.name == 't_sivSearch' and type(res) == 'table' and res.view and res.view.vehicle and res.view.vehicle.model then
        local model = tonumber(res.view.vehicle.model) or GetHashKey(tostring(res.view.vehicle.model))
        local spawn = GetDisplayNameFromVehicleModel(model)
        local label = spawn and spawn ~= 'CARNOTFOUND' and GetLabelText(spawn) or nil
        if label and label ~= 'NULL' then res.view.vehicle.modelName = label end
    end
    cb(res)
end)

local photoCam, photoFrozen, photoProp, photoPose = nil, nil, nil, nil
local photoBusy = false

local function overlay(state, extra)
    local d = extra or {}
    d.state = state
    SendNUIMessage({ action = 'camOverlay', data = d })
end

local function closePhotoCam()
    if photoCam then
        RenderScriptCams(false, true, 350, true, true)
        DestroyCam(photoCam, false)
        photoCam = nil
    end
    if photoFrozen then FreezeEntityPosition(photoFrozen, false) photoFrozen = nil end
    if photoPose then StopAnimTask(PlayerPedId(), photoPose[1], photoPose[2], 2.0) photoPose = nil end
    if photoProp then
        if DoesEntityExist(photoProp) then DeleteEntity(photoProp) end
        photoProp = nil
    end
    overlay('off')
end

AddEventHandler('onResourceStop', function(name)
    if name == GetCurrentResourceName() then closePhotoCam() end
end)

local function playPose(ped, dict, anim, flag)
    if IsPedInAnyVehicle(ped, false) or not loadAsset(HasAnimDictLoaded, RequestAnimDict, dict) then return end
    TaskPlayAnim(ped, dict, anim, 4.0, 4.0, -1, flag, 0, false, false, false)
    photoPose = { dict, anim }
end

local function photoSubject(near)
    local me = PlayerPedId()
    if not near then return me end
    local best, dist = me, 3.0
    local pos = GetEntityCoords(me)
    for _, id in ipairs(GetActivePlayers()) do
        local ped = GetPlayerPed(id)
        local d = #(GetEntityCoords(ped) - pos)
        if ped ~= me and d < dist and IsEntityVisible(ped) then best, dist = ped, d end
    end
    return best
end

local function raiseCamera(me)
    if IsPedInAnyVehicle(me, false) then return end
    local model = GetHashKey('prop_pap_camera_01')
    if loadAsset(HasModelLoaded, RequestModel, model) then
        local c = GetEntityCoords(me)
        photoProp = CreateObject(model, c.x, c.y, c.z, true, true, false)
        AttachEntityToEntity(photoProp, me, GetPedBoneIndex(me, 28422), 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, true, true, false, true, 1, true)
        SetModelAsNoLongerNeeded(model)
    end
    playPose(me, 'amb@world_human_paparazzi@male@base', 'base', 49)
    Wait(1500)
end

RegisterNUICallback('takePhoto', function(data, cb)
    if GetResourceState('screenshot-basic') ~= 'started' then return cb({ error = 'La ressource screenshot-basic n\'est pas démarrée sur le serveur.' }) end
    if photoBusy then return cb({ cancelled = true }) end
    photoBusy = true
    SendNUIMessage({ action = 'photoHide', data = { on = true } })
    SetNuiFocus(false, false)
    stopAnim()
    local other = TabletExternal
    if other then other.drop() end

    CreateThread(function()
        local me = PlayerPedId()
        local ped = photoSubject(type(data) == 'table' and data.target == 'near')
        local selfie = ped == me
        if not selfie then
            TaskTurnPedToFaceEntity(me, ped, 600)
            Wait(600)
            raiseCamera(me)
        end
        if not IsPedInAnyVehicle(me, false) then FreezeEntityPosition(me, true) photoFrozen = me end
        if selfie then playPose(me, 'mp_character_creation@customise@male_a', 'loop', 1) Wait(300) end

        photoCam = CreateCam('DEFAULT_SCRIPTED_CAMERA', true)
        SetCamNearClip(photoCam, 0.05)
        local angle, height, fov = 0.0, 0.0, 35.0
        local function frame(flash)
            local head = GetPedBoneCoords(ped, 31086, 0.0, 0.0, 0.0)
            local h = math.rad(GetEntityHeading(ped) + angle)
            local x, y = head.x - math.sin(h) * 0.9, head.y + math.cos(h) * 0.9
            SetCamCoord(photoCam, x, y, head.z + height)
            PointCamAtCoord(photoCam, head.x, head.y, head.z)
            SetCamFov(photoCam, fov)
            DisableAllControlActions(0)
            HideHudAndRadarThisFrame()
            if not selfie then SetEntityLocallyInvisible(me) end
            if flash then DrawLightWithRange(x, y, head.z + 0.2, 255, 250, 240, 2.5, 1.2) end
        end
        frame()
        RenderScriptCams(true, true, 500, true, true)

        local function alive() return (isOpen or TabletExternal ~= nil) and DoesEntityExist(ped) and not IsEntityDead(me) end

        local function capture()
            for i = 3, 1, -1 do
                overlay('count', { n = i })
                PlaySoundFrontend(-1, '3_2_1', 'HUD_MINI_GAME_SOUNDSET', true)
                local t = GetGameTimer() + 800
                while GetGameTimer() < t do
                    Wait(0)
                    frame()
                    if not alive() or IsDisabledControlJustPressed(0, 177) then return nil, 'cancel' end
                end
            end
            overlay('off')
            for _ = 1, 10 do Wait(0) frame() end
            PlaySoundFrontend(-1, 'Camera_Shoot', 'Phone_SoundSet_Franklin', true)
            local image, waiting = nil, true
            frame(true)
            exports['screenshot-basic']:requestScreenshot({ encoding = 'jpg', quality = 0.8 }, function(res)
                image, waiting = res, false
            end)
            local stop = GetGameTimer() + 15000
            while waiting and GetGameTimer() < stop do Wait(0) frame(true) end
            if type(image) ~= 'string' or image:sub(1, 11) ~= 'data:image/' then
                print('[shado_tablette] capture screenshot-basic vide ou trop longue')
                return nil, 'error'
            end
            return image
        end

        local result = { cancelled = true }
        local limit = GetGameTimer() + 90000
        overlay('aim')
        while alive() and GetGameTimer() < limit do
            Wait(0)
            if IsDisabledControlPressed(0, 34) then angle = math.max(angle - 1.0, -60.0) end
            if IsDisabledControlPressed(0, 35) then angle = math.min(angle + 1.0, 60.0) end
            if IsDisabledControlPressed(0, 32) then height = math.min(height + 0.005, 0.3) end
            if IsDisabledControlPressed(0, 33) then height = math.max(height - 0.005, -0.3) end
            if IsDisabledControlJustPressed(0, 241) then fov = math.max(fov - 3.0, 18.0) end
            if IsDisabledControlJustPressed(0, 242) then fov = math.min(fov + 3.0, 55.0) end
            frame()
            if IsDisabledControlJustPressed(0, 177) then break end
            if IsDisabledControlJustPressed(0, 38) then
                local image, why = capture()
                if why == 'cancel' then break end
                if why == 'error' then result = { error = 'La capture a échoué (voir la console F8).' } break end
                overlay('preview', { image = image })
                local keep = false
                while alive() and GetGameTimer() < limit do
                    Wait(0)
                    frame()
                    if IsDisabledControlJustPressed(0, 38) then keep = true break end
                    if IsDisabledControlJustPressed(0, 45) then break end
                    if IsDisabledControlJustPressed(0, 177) then limit = 0 break end
                end
                if keep then result = { image = image } break end
                overlay('aim')
            end
        end

        closePhotoCam()
        photoBusy = false
        SendNUIMessage({ action = 'photoHide', data = { on = false } })
        if isOpen then
            SetNuiFocus(true, true)
            CreateThread(function() startAnim() end)
        elseif other and TabletExternal then
            SetNuiFocus(true, true)
            other.hold()
        end
        cb(result)
    end)
end)

RegisterNUICallback('scanPlate', function(_, cb)
    local ped = PlayerPedId()
    local coords = GetEntityCoords(ped)
    local reach = (Config.Tablette and Config.Tablette.siv and Config.Tablette.siv.scanDistance) or 15.0
    local veh = GetVehiclePedIsIn(ped, false)
    if veh == 0 then
        local ahead = GetOffsetFromEntityInWorldCoords(ped, 0.0, reach * 0.6, 0.0)
        local ray = StartShapeTestCapsule(coords.x, coords.y, coords.z, ahead.x, ahead.y, ahead.z, 2.0, 10, ped, 7)
        local _, hit, _, _, ent = GetShapeTestResult(ray)
        if hit == 1 and ent ~= 0 and IsEntityAVehicle(ent) then veh = ent end
    end
    if veh == 0 then veh = GetClosestVehicle(coords.x, coords.y, coords.z, reach, 0, 71) end
    if veh == 0 or not DoesEntityExist(veh) then return cb({ error = 'Aucun véhicule à portée.' }) end
    local plate = (GetVehicleNumberPlateText(veh) or ''):gsub('^%s+', ''):gsub('%s+$', '')
    if plate == '' then return cb({ error = 'Plaque illisible.' }) end
    cb({ plate = plate })
end)

RegisterNUICallback('exit', function(_, cb)
    setOpen(false)
    TriggerServerEvent('shado_pv:logout')
    cb({})
end)

RegisterNetEvent('shado_pv:forceLogout', function(message)
    if isOpen then setOpen(false) end
    if message then
        notifyTablet(message, 'warn')
    end
end)

AddEventHandler('onResourceStop', function(resource)
    if resource ~= GetCurrentResourceName() or not isOpen then return end
    SetNuiFocus(false, false)
    stopAnim()
end)

local panicBlips = {}

RegisterNetEvent('shado_pv:cicPanic', function(a)
    if type(a) ~= 'table' then return end
    if a.notify == false then
        notifyTablet(('%s (%s) demande de l\'aide !'):format(tostring(a.callsign or '?'), tostring(a.name or '')), 'danger', ('NOUVEAU PANIC %s'):format(tostring(a.org or '')))
    end
    if a.sound ~= false then
        CreateThread(function()
            local name = a.soundName or 'Beep_Red'
            local set = a.soundSet or 'DLC_HEIST_HACKING_SNAKE_SOUNDS'
            local untilT = GetGameTimer() + math.min(tonumber(a.soundSeconds) or 5, 60) * 1000
            local gap = math.max(tonumber(a.soundInterval) or 700, 200)
            while GetGameTimer() < untilT do
                PlaySoundFrontend(-1, name, set, true)
                Wait(gap)
            end
        end)
    end
    if a.blip ~= false and tonumber(a.x) and tonumber(a.y) then
        if panicBlips[a.id] then RemoveBlip(panicBlips[a.id]) end
        local b = AddBlipForCoord(a.x + 0.0, a.y + 0.0, 0.0)
        SetBlipSprite(b, tonumber(a.blipSprite) or 161)
        SetBlipColour(b, tonumber(a.blipColor) or 1)
        SetBlipScale(b, 1.2)
        SetBlipFlashes(b, true)
        SetBlipAsShortRange(b, false)
        BeginTextCommandSetBlipName('STRING')
        AddTextComponentSubstringPlayerName(('URGENCE %s %s'):format(tostring(a.org or ''), tostring(a.callsign or '')))
        EndTextCommandSetBlipName(b)
        if not a.self then SetNewWaypoint(a.x + 0.0, a.y + 0.0) end
        panicBlips[a.id] = b
        local seconds = tonumber(a.blipSeconds) or 180
        SetTimeout(seconds * 1000, function()
            if panicBlips[a.id] == b then RemoveBlip(b) panicBlips[a.id] = nil end
        end)
    end
    if isOpen then SendNUIMessage({ action = 'panic', data = a }) end
end)

RegisterNetEvent('shado_pv:cicPanicEnd', function(a)
    if type(a) ~= 'table' or not panicBlips[a.id] then return end
    RemoveBlip(panicBlips[a.id])
    panicBlips[a.id] = nil
    notifyTablet('Alerte urgence levée.', 'ok', 'URGENCE')
end)

CreateThread(function()
    local P = (Config.Tablette and Config.Tablette.cic and Config.Tablette.cic.panic) or {}
    if P.enabled == false or not P.command or P.command == '' then return end
    local fn = function() TriggerServerEvent('shado_pv:cicPanicKey') end
    RegisterCommand(P.command, fn, false)
    for _, alias in ipairs(P.commandAlias or {}) do RegisterCommand(alias, fn, false) end
    if P.key and P.key ~= '' then
        RegisterKeyMapping(P.command, 'Alerte urgence (tablette)', 'keyboard', P.key)
    end
end)
