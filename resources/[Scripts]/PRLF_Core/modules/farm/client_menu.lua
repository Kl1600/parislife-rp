local _ENV = PRLF_Core.Env("farm") -- environnement isolé du module (évite les conflits de variables)
if not PRLF_Core.IsEnabled("farm") then return end

-- =========================================================
-- Menu société des métiers de farm (F6)
-- ParislifeRP : interface NUI, même design que la banque
-- (remplace l'ancien menu RageUI)
-- =========================================================

local ESX = exports['es_extended']:getSharedObject()

local uiOpen = false
local uiJob = nil            -- métier pour lequel le menu est ouvert
local markedPlayer = nil     -- ID serveur du joueur repéré (facturation)
local BillingProps = nil
local billingBusy = false

local BILL_DISTANCE = 10.0       -- distance max pour facturer
local BILL_MAX_AMOUNT = 1000000  -- montant max d'une facture

-- ====== Utils ======
local function requestModel(model)
    local hash = type(model) == 'string' and joaat(model) or model
    if not IsModelInCdimage(hash) then return false end
    RequestModel(hash)
    local timeout = GetGameTimer() + 3000
    while not HasModelLoaded(hash) do
        Wait(25)
        if GetGameTimer() > timeout then return false end
    end
    return hash
end

local function requestAnim(dict)
    RequestAnimDict(dict)
    local timeout = GetGameTimer() + 3000
    while not HasAnimDictLoaded(dict) do
        Wait(25)
        if GetGameTimer() > timeout then return false end
    end
    return true
end

local function cleanupBillingProp()
    if BillingProps and DoesEntityExist(BillingProps) then
        DeleteEntity(BillingProps)
    end
    BillingProps = nil
    local ped = PlayerPedId()
    if ped and DoesEntityExist(ped) then
        ClearPedTasks(ped)
    end
end

-- Retire les codes couleur GTA (~b~, ~s~...) pour l'affichage NUI
local function clean(text)
    return (tostring(text or ''):gsub('~[%a_]+~', ''))
end

local function cbOk(cb, data) cb(data or { ok = true }) end

-- Grade « patron » (affichage seulement, le serveur revérifie tout)
local function isBossGrade(gradeName)
    local list = (Config.Society and Config.Society.BossGrades) or { 'boss' }
    for _, name in ipairs(list) do
        if gradeName == name then return true end
    end
    return false
end

-- ====== Cooldown annonces ======
local annonceCooldownMs = 50000 -- 50s
local nextAnnounceAt = 0

local function announceLeft()
    return math.max(0, nextAnnounceAt - GetGameTimer())
end

-- ====== Données envoyées à l'interface ======
local function currentJob()
    local pd = ESX.GetPlayerData()
    local job = pd and pd.job
    if not job or not job.name then return nil end
    return job, Config.Jobs[job.name], pd
end

local function buildPoints(jobConfig)
    local points = {}
    if not jobConfig.Position then return points end

    local pCoords = GetEntityCoords(PlayerPedId())
    for index, p in pairs(jobConfig.Position) do
        if p.coords and not p.dynamic then -- les points ajoutés avec /farmpoint ne sont pas listés
            local detail
            if p.type == 'sell' and p.price then
                local share = p.Share or Config.SellShare or { Employee = 50, Society = 50 }
                local count = tonumber(p.count) or 1
                local emp = math.floor(p.price * count * (tonumber(share.Employee) or 0) / 100 + 0.5)
                local soc = math.floor(p.price * count * (tonumber(share.Society) or 0) / 100 + 0.5)
                detail = ('%s € pour vous, %s € pour la société'):format(emp, soc)
            end
            points[#points + 1] = {
                index = index,
                label = clean(p.LabelBlips or ('Point ' .. tostring(index))),
                type = p.type,
                detail = detail,
                distance = math.floor(#(pCoords - p.coords)),
            }
        end
    end
    table.sort(points, function(a, b) return a.distance < b.distance end)
    return points
end

local function buildAnnounces(jobConfig)
    local list = {}
    for key, a in pairs(jobConfig.Announce or {}) do
        list[key] = { title = clean(a.Title), message = clean(a.Message) }
    end
    return list
end

local function playerName(pd)
    if pd and pd.firstName and pd.lastName then
        return ('%s %s'):format(pd.firstName, pd.lastName)
    end
    return GetPlayerName(PlayerId())
end

-- ====== Ouverture / fermeture ======
local function CloseJobsMenu()
    if not uiOpen then return end
    uiOpen = false
    uiJob = nil
    markedPlayer = nil
    SetNuiFocusKeepInput(false)
    SetNuiFocus(false, false)
    SendNUIMessage({ action = 'farmClose' })

    -- Échap ferme seulement le menu : on bloque la touche pause encore un court instant,
    -- sinon le jeu reçoit aussi l'appui (ou le relâchement) et ouvre la carte / menu pause
    CreateThread(function()
        local untilTime = GetGameTimer() + 800
        while GetGameTimer() < untilTime do
            DisableControlAction(0, 199, true) -- pause (P)
            DisableControlAction(0, 200, true) -- pause (Échap)
            DisableControlAction(0, 322, true) -- Échap
            Wait(0)
        end
    end)
end

local function OpenJobsMenu()
    if uiOpen then return CloseJobsMenu() end

    local job, jobConfig, pd = currentJob()
    if not job then return end
    if not jobConfig then
        PRLF_Core.Notify("Vous n'avez pas de métier de farm assigné ou la configuration est manquante.")
        return
    end

    uiOpen = true
    uiJob = job.name
    markedPlayer = nil

    SendNUIMessage({
        action = 'farmOpen',
        data = {
            label = clean(jobConfig.Label or job.label),
            grade = clean(job.grade_label or ''),
            name = playerName(pd),
            points = buildPoints(jobConfig),
            announces = buildAnnounces(jobConfig),
            cooldown = announceLeft(),
            cooldownTotal = annonceCooldownMs,
            billAmount = jobConfig.BillingAmount or 150,
            duty = LocalPlayer.state.prlfFarmDuty == job.name,
            logo = jobConfig.Logo, -- logo dNotif du métier (aperçu des annonces)
            boss = isBossGrade(job.grade_name),
            showBalance = isBossGrade(job.grade_name) or (Config.Society and Config.Society.ShowBalanceToAll) or false,
            showEmployees = isBossGrade(job.grade_name) or (Config.Society and Config.Society.ShowEmployeesToAll) or false,
            mission = jobConfig.MissionSystem and {
                started = missionStarted == true,
                cooldown = math.floor(((Config.MoneyBags and Config.MoneyBags.missionCooldown) or 30000) / 1000),
            } or nil,
        }
    })
    SetNuiFocus(true, true)
    SetNuiFocusKeepInput(true) -- ParislifeRP : le joueur peut se déplacer menu ouvert

    CreateThread(function()
        while uiOpen do
            -- Menu ouvert : on garde le déplacement, mais pas la caméra (souris),
            -- le tir, la roue d'armes ni le menu pause
            DisableControlAction(0, 1, true)    -- caméra gauche/droite
            DisableControlAction(0, 2, true)    -- caméra haut/bas
            DisableControlAction(0, 24, true)   -- attaquer
            DisableControlAction(0, 25, true)   -- viser
            DisableControlAction(0, 37, true)   -- roue d'armes
            DisableControlAction(0, 140, true)  -- coup de poing
            DisableControlAction(0, 141, true)
            DisableControlAction(0, 142, true)
            DisableControlAction(0, 257, true)  -- attaque 2
            DisableControlAction(0, 263, true)  -- mêlée
            DisableControlAction(0, 106, true)  -- souris en véhicule
            DisableControlAction(0, 199, true)  -- pause (P)
            DisableControlAction(0, 200, true)  -- pause (Échap) : Échap ferme le menu
            DisableControlAction(0, 322, true)  -- Échap
            DisablePlayerFiring(PlayerId(), true)
            Wait(0)
        end
    end)

    -- Flèche au-dessus du joueur repéré (onglet Facturation)
    CreateThread(function()
        while uiOpen do
            local sleep = 250
            if markedPlayer then
                local player = GetPlayerFromServerId(markedPlayer)
                local ped = player ~= -1 and GetPlayerPed(player) or 0
                if ped ~= 0 and DoesEntityExist(ped) then
                    sleep = 0
                    local c = GetEntityCoords(ped)
                    DrawMarker(21, c.x, c.y, c.z + 1.25, 0.0, 0.0, 0.0, 180.0, 0.0, 0.0,
                        0.3, 0.3, 0.3, 15, 36, 99, 220, true, true, 2, false, nil, nil, false)
                end
            end
            Wait(sleep)
        end
    end)
end

AddEventHandler('onResourceStop', function(res)
    if res ~= GetCurrentResourceName() then return end
    cleanupBillingProp()
    if uiOpen then
        SetNuiFocusKeepInput(false)
        SetNuiFocus(false, false)
    end
end)

-- Changement de métier pendant que le menu est ouvert : on ferme
RegisterNetEvent('esx:setJob', function(job)
    if uiOpen and (not job or job.name ~= uiJob) then CloseJobsMenu() end
end)

-- ====== Callbacks NUI ======
-- Pendant la saisie dans un champ du menu, le clavier va au menu (le perso ne bouge pas)
RegisterNUICallback('farm_typing', function(data, cb)
    if uiOpen then SetNuiFocusKeepInput(not (data and data.state)) end
    cbOk(cb)
end)

RegisterNUICallback('farm_close', function(_, cb)
    CloseJobsMenu()
    cbOk(cb)
end)

RegisterNUICallback('farm_gps', function(data, cb)
    local _, jobConfig = currentJob()
    local point = jobConfig and jobConfig.Position and jobConfig.Position[tonumber(data and data.index)]
    if point and point.coords then
        SetNewWaypoint(point.coords.x, point.coords.y)
        PRLF_Core.Notify("GPS défini vers : ~b~" .. clean(point.LabelBlips or "point de travail"))
    else
        PRLF_Core.Notify("Coordonnées GPS non disponibles pour ce point.")
    end
    cbOk(cb)
end)

RegisterNUICallback('farm_announce', function(data, cb)
    local _, jobConfig = currentJob()
    local kind = data and data.type
    if not jobConfig or not (jobConfig.Announce and jobConfig.Announce[kind]) then
        return cbOk(cb, { cooldown = announceLeft(), total = annonceCooldownMs })
    end

    if announceLeft() > 0 then
        PRLF_Core.Notify("Veuillez attendre avant de faire une nouvelle annonce.")
        return cbOk(cb, { cooldown = announceLeft(), total = annonceCooldownMs })
    end

    TriggerServerEvent('ryze_farm:sendAnnounce', kind)
    nextAnnounceAt = GetGameTimer() + annonceCooldownMs -- le délai est affiché dans le menu (pas de notif)

    cbOk(cb, { cooldown = annonceCooldownMs, total = annonceCooldownMs })
end)

RegisterNUICallback('farm_nearby', function(_, cb)
    local list = {}
    local myCoords = GetEntityCoords(PlayerPedId())
    local nearby = lib.getNearbyPlayers(myCoords, BILL_DISTANCE, false) or {}

    for i = 1, #nearby do
        local p = nearby[i]
        local serverId = GetPlayerServerId(p.id)
        list[#list + 1] = {
            id = serverId,
            name = GetPlayerName(p.id) or ('Joueur ' .. serverId),
            distance = math.floor(#(myCoords - p.coords) * 10 + 0.5) / 10,
        }
    end
    table.sort(list, function(a, b) return a.distance < b.distance end)

    -- ParislifeRP : nom prénom RP (ESX) au lieu du pseudo FiveM
    if #list > 0 then
        local ids = {}
        for i = 1, #list do ids[i] = list[i].id end
        local names = lib.callback.await('prlf_farm:getNames', false, ids) or {}
        for i = 1, #list do
            list[i].name = names[tostring(list[i].id)] or list[i].name
        end
    end
    cb(list)
end)

RegisterNUICallback('farm_hover', function(data, cb)
    markedPlayer = data and tonumber(data.id) or nil
    cbOk(cb)
end)

RegisterNUICallback('farm_bill', function(data, cb)
    cbOk(cb)
    if billingBusy then return end

    local job, jobConfig = currentJob()
    local target = data and tonumber(data.target)
    local amount = data and math.floor(tonumber(data.amount) or 0)
    local label = data and tostring(data.label or ''):sub(1, 40)

    if not LocalPlayer.state.prlfFarmDuty then
        PRLF_Core.Notify("Vous devez ~r~prendre votre service~s~ pour facturer.")
        return
    end

    if not jobConfig or not target or amount <= 0 or amount > BILL_MAX_AMOUNT or label == '' then
        PRLF_Core.Notify("~r~Facture invalide.")
        return
    end

    -- Le client doit toujours être à proximité
    local player = GetPlayerFromServerId(target)
    local targetPed = player ~= -1 and GetPlayerPed(player) or 0
    if targetPed == 0 or #(GetEntityCoords(PlayerPedId()) - GetEntityCoords(targetPed)) > BILL_DISTANCE then
        PRLF_Core.Notify("~r~Ce joueur n'est plus à proximité.")
        return
    end

    billingBusy = true
    CreateThread(function()
        local ped = PlayerPedId()
        local coords = GetEntityCoords(ped)

        local modelHash = requestModel('bzzz_prop_payment_terminal')
        local animOk = requestAnim('cellphone@')

        if modelHash and animOk then
            cleanupBillingProp()
            BillingProps = CreateObject(modelHash, coords.x, coords.y, coords.z, true, true, false)
            AttachEntityToEntity(BillingProps, ped, GetPedBoneIndex(ped, 57005),
                0.18, 0.01, 0.0, -54.0, 220.0, 43.0,
                false, false, false, false, 1, true
            )
            TaskPlayAnim(ped, 'cellphone@', 'cellphone_text_read_base', 8.0, 1.0, -1, 49, 0, false, false, false)
        end

        Wait(1200)

        -- ParislifeRP : la facture va sur le vrai compte de la société (ex. society_tabac),
        -- celui affiché dans l'onglet Société (avant : society_<Label> qui n'existait pas)
        local society = jobConfig.Society or ('society_' .. (jobConfig.BillingName or job.name))
        TriggerServerEvent("esx_billing:sendBill", target, society, label, amount)
        PRLF_Core.Notify(("Facture de ~b~%s €~s~ envoyée."):format(amount))

        cleanupBillingProp()
        billingBusy = false
    end)
end)

RegisterNUICallback('farm_society', function(_, cb)
    local data = lib.callback.await('prlf_farm:getSociety', false)
    cb(data or {})
end)

RegisterNUICallback('farm_employees', function(data, cb)
    local r = lib.callback.await('prlf_farm:getEmployees', false, data and data.period)
    cb(r or { list = {} })
end)

RegisterNUICallback('farm_duty', function(data, cb)
    local onDuty = lib.callback.await('prlf_farm:setDuty', false, data and data.state == true)
    if not onDuty and missionStarted and ForceStopMission then ForceStopMission() end
    cb({ duty = onDuty == true, mission = missionStarted == true })
end)

RegisterNUICallback('farm_mission', function(data, cb)
    local _, jobConfig = currentJob()
    if not (jobConfig and jobConfig.MissionSystem) then
        return cb({ started = false })
    end

    if data and data.start then
        if not LocalPlayer.state.prlfFarmDuty then
            PRLF_Core.Notify("Vous devez ~r~prendre votre service~s~ pour lancer une mission.")
            return cb({ started = missionStarted == true })
        end
        StartMission()
    else
        StopMission()
    end
    cb({ started = missionStarted == true })
end)

-- ====== Bind F6 ======
RegisterKeyMapping('open_jobs_menu', 'Ouvrir le menu des jobs de farm', 'keyboard', 'F6')

RegisterCommand("open_jobs_menu", function()
    local job, jobConfig = currentJob()
    if job and jobConfig then
        OpenJobsMenu()
    end
end, false)

-- ====== Annonces de société ======
-- Notif dNotif : titre = métier (avec emoji), sous-titre = nom prénom RP de l'auteur,
-- logo = image du métier (Logo dans config/farm.lua, fichier du dossier de dNotif)
RegisterNetEvent('prlf_farm:announce', function(title, author, message, logo)
    title = clean(title)
    author = clean(author)
    message = tostring(message or '')

    if GetResourceState('dNotif') == 'started' then
        exports['dNotif']:SendBrandNotif(message, 8000, author, title, logo or 'parislife.png')
    else
        PRLF_Core.Notify('~b~' .. title .. '~s~\n' .. message, author, 8000)
    end
end)

-- ====== Prise de service ======
-- Fin de service décidée par le serveur (changement de métier...) : on met le menu à jour
-- et on arrête une éventuelle mission en cours
AddStateBagChangeHandler('prlfFarmDuty', ('player:%s'):format(GetPlayerServerId(PlayerId())), function(_, _, value)
    if not value and missionStarted and ForceStopMission then ForceStopMission() end
    if uiOpen then
        SendNUIMessage({ action = 'farmDuty', duty = value ~= nil and value ~= false, mission = missionStarted == true })
    end
end)
