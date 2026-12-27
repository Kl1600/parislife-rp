-- =====================================================================
--  Tablette mécano (F6) — nouvelle interface (design location Parislife)
--  Remplace le menu RageUI. Les actions sont les mêmes qu'avant.
-- =====================================================================
local CurrentlyTowedVehicle = nil
local BillingProps = nil

function requestmodel(model)
    RequestModel(model)
    while not HasModelLoaded(model) do
        Citizen.Wait(1)
        RequestModel(model)
    end
end

function requestAnim(dict)
    RequestAnimDict(dict)
    while not HasAnimDictLoaded(dict) do
        Citizen.Wait(20)
    end
end

CreateThread(function()
    ESX = exports["es_extended"]:getSharedObject()
    while not ESX.IsPlayerLoaded() do Wait(10) end
    ESX.PlayerData = ESX.GetPlayerData()
end)

-- Société du joueur (job ou job2) parmi les mécanos
function GetMecanoSociety()
    local pd = ESX and ESX.PlayerData or {}
    for _, c in pairs(config.AllMecano) do
        if (pd.job and pd.job.name == c.society) or (pd.job2 and pd.job2.name == c.society) then
            return c
        end
    end
    return nil
end

-- ------------------------------------------------------------------ contenu
local function BuildItems()
    local on = config.service and true or false
    local function item(t)
        t.off = not on
        if not on then t.rows = { { 'Service', 'Hors service', 'mc-red' } } end
        return t
    end

    local factures = {}
    for i, v in ipairs(config.facture) do
        factures[#factures + 1] = item({
            id = 'bill_' .. i, label = v.label, icon = 'bill', pic = 'icons/facture.png', price = v.price,
            desc = "Envoie la facture au joueur le plus proche (3 m maximum). Il est marqué d'une flèche rouge.",
            rows = { { 'Montant', v.price .. ' €', 'mc-green' }, { 'Société', (GetMecanoSociety() or {}).label or '—' } },
            button = 'Envoyer la facture',
        })
    end

    return {
        annonce = {
            item({ id = 'ann_open', label = 'Annonce ouverture', icon = 'open', pic = 'icons/annonce.png', desc = "Prévient tout le serveur que le garage est ouvert.", button = "Publier l'annonce", rows = { { 'Délai entre deux annonces', math.floor(config.annonceCooldown / 60) .. ' min' } } }),
            item({ id = 'ann_close', label = 'Annonce fermeture', icon = 'closed', pic = 'icons/annonce.png', desc = "Prévient tout le serveur que le garage est fermé.", button = "Publier l'annonce", rows = { { 'Délai entre deux annonces', math.floor(config.annonceCooldown / 60) .. ' min' } } }),
            item({ id = 'ann_custom', label = 'Annonce personnalisée', icon = 'text', pic = 'icons/annonce.png', desc = "Écris ton propre message (ex. : le garage recrute !).", button = "Publier l'annonce", input = true }),
        },
        facture = factures,
        repa = {
            item({ id = 'rep_fix', label = 'Réparer le véhicule', icon = 'wrench', pic = 'icons/reparer.svg', desc = "Répare entièrement le véhicule devant toi. Il faut être près de ton garage.", button = 'Réparer' }),
            item({ id = 'rep_clean', label = 'Nettoyer le véhicule', icon = 'clean', desc = "Nettoie entièrement le véhicule devant toi.", button = 'Nettoyer' }),
            item({ id = 'rep_impound', label = 'Mettre en fourrière', icon = 'impound', desc = "Envoie le véhicule devant toi à la fourrière (15 secondes).", button = 'Mettre en fourrière' }),
        },
        remorq = {
            item({ id = 'ramp_deploy', label = 'Déployer la rampe', icon = 'ramp', desc = "Déploie la rampe de la dépanneuse.", button = 'Déployer' }),
            item({ id = 'ramp_remove', label = 'Retirer la rampe', icon = 'ramp', desc = "Range la rampe de la dépanneuse.", button = 'Retirer' }),
            item({ id = 'ramp_attach', label = 'Attacher sur le plateau', icon = 'attach', desc = "Attache le véhicule posé sur le plateau.", button = 'Attacher' }),
            item({ id = 'ramp_detach', label = 'Détacher du plateau', icon = 'attach', desc = "Détache le véhicule du plateau.", button = 'Détacher' }),
        },
        sansrampe = {
            item({ id = 'tow_toggle', label = 'Attacher / détacher', icon = 'tow', desc = "Pour la dépanneuse classique (flatbed) : sors du camion, place-toi près du véhicule à remorquer.", button = CurrentlyTowedVehicle and 'Détacher le véhicule' or 'Attacher le véhicule' }),
        },
    }
end

local function IsBoss()
    local pd, soc = ESX.PlayerData or {}, GetMecanoSociety()
    if not soc then return false end
    local job = (pd.job and pd.job.name == soc.society) and pd.job or pd.job2
    return job and job.grade_name == 'boss'
end

local function Money(n)
    local s = tostring(math.floor(tonumber(n) or 0)):reverse():gsub('(%d%d%d)', '%1 '):reverse():gsub('^ ', '')
    return s .. ' €'
end

local staffItems = nil  -- liste chargée quand le patron ouvre l'onglet
local staffIds = {}     -- id de la carte -> identifier de l'employé (licenciement)

-- ---------------------------------------------------------------- photos du visage RP
-- Le jeu ne peut photographier que les personnages chargés autour de toi :
-- ta photo, et celle des employés connectés assez proches. Les autres gardent l'icône.
local headshots = {}
local function Headshot(ped)
    if not ped or ped == 0 or not DoesEntityExist(ped) then return nil end
    local h = RegisterPedheadshotTransparent(ped)
    local t = GetGameTimer() + 2000
    while not IsPedheadshotReady(h) or not IsPedheadshotValid(h) do
        if GetGameTimer() > t then UnregisterPedheadshot(h) return nil end
        Wait(0)
    end
    headshots[#headshots + 1] = h
    local txd = GetPedheadshotTxdString(h)
    return ('https://nui-img/%s/%s'):format(txd, txd)
end

-- Photo enregistrée sur le serveur : prise une fois par semaine (à la prise de service ou à
-- l'ouverture de la tablette), pour que le patron la voie même hors ligne ou de loin.
local faceChecked = false
local function SaveMyFace()
    if faceChecked or not GetMecanoSociety() then return end
    faceChecked = true -- une seule vérification par connexion
    local need = nil
    ESX.TriggerServerCallback('vMecano:needFace', function(r) need = r and true or false end)
    local t0 = GetGameTimer() + 3000
    while need == nil and GetGameTimer() < t0 do Wait(50) end
    if not need then return end
    local h = RegisterPedheadshotTransparent(PlayerPedId())
    local t = GetGameTimer() + 3000
    while not IsPedheadshotReady(h) or not IsPedheadshotValid(h) do
        if GetGameTimer() > t then UnregisterPedheadshot(h) return end
        Wait(0)
    end
    local txd = GetPedheadshotTxdString(h)
    SendNUIMessage({ action = 'capture', url = ('https://nui-img/%s/%s'):format(txd, txd) })
    SetTimeout(5000, function() UnregisterPedheadshot(h) end)
end

RegisterNUICallback('faceCaptured', function(data, cb)
    cb('ok')
    local img = data and data.data
    if type(img) == 'string' and img:sub(1, 15) == 'data:image/jpeg' and #img < 60000 then
        TriggerLatentServerEvent('vMecano:saveFace', 20000, img)
    end
end)

RegisterNetEvent('ryze:service')
AddEventHandler('ryze:service', function(on)
    if on then CreateThread(function() Wait(1500) SaveMyFace() end) end
end)

local function FreeHeadshots()
    for _, h in ipairs(headshots) do UnregisterPedheadshot(h) end
    headshots = {}
end

local function LoadStaff()
    ESX.TriggerServerCallback('vMecano:getEmployees', function(list)
        if not list or list.error then
            staffItems = {}
            MecaNotify('~r~' .. ((list and list.error) or 'Liste des employés indisponible.'))
            if MecaUI.isOpen then
                local all = BuildItems(); all.staff = {}
                MecaUI.Update({ items = all })
            end
            return
        end
        staffIds = {}
        local items, tCustoms, tProfit, tBills, tBillsN, online = {}, 0, 0, 0, 0, 0
        local tRep, tClean, tImp = 0, 0, 0
        for i, e in ipairs(list) do
            tCustoms = tCustoms + e.customsTotal; tProfit = tProfit + e.profit
            tBills = tBills + e.billsTotal; tBillsN = tBillsN + e.bills
            tRep, tClean, tImp = tRep + e.repairs, tClean + e.cleans, tImp + e.impounds
            if e.status == 'En service' then online = online + 1 end
            local img = nil
            if e.src then -- connecté et proche : photo en direct
                local pl = GetPlayerFromServerId(e.src)
                if pl ~= -1 then img = Headshot(GetPlayerPed(pl)) end
            end
            img = img or e.face -- sinon : dernière photo enregistrée
            local cardId = 'emp_' .. (e.identifier or tostring(i)) -- id stable : la fiche reste la bonne après mise à jour
            if e.canFire and e.identifier then staffIds[cardId] = { identifier = e.identifier, name = e.name } end
            items[#items + 1] = {
                id = cardId, label = e.name, icon = 'user', tag = e.grade, img = img, online = e.status ~= 'Hors ligne',
                button = e.canFire and 'Licencier' or nil,
                confirm = e.canFire and ('Confirmer : licencier ' .. e.name) or nil,
                danger = e.canFire or nil,
                rows = {
                    { 'Grade', e.grade },
                    { 'Statut', e.status, e.status == 'En service' and 'mc-green' or (e.status == 'Hors ligne' and 'mc-red' or '') },
                    { 'Customs réalisées', tostring(e.customs) .. ' (' .. Money(e.customsTotal) .. ')' },
                    { "Bénéfice pour l'entreprise", Money(e.profit), 'mc-green' },
                    { 'Factures envoyées', tostring(e.bills) .. ' (' .. Money(e.billsTotal) .. ')' },
                    { 'Réparations', tostring(e.repairs) },
                    { 'Nettoyages', tostring(e.cleans) },
                    { 'Fourrières', tostring(e.impounds) },
                },
            }
        end
        table.insert(items, 1, {
            id = 'emp_total', label = "Total de l'entreprise", icon = 'box', tag = #list .. ' employés',
            rows = {
                { 'Employés', tostring(#list) },
                { 'En service', tostring(online), 'mc-green' },
                { 'Chiffre des customs', Money(tCustoms) },
                { 'Bénéfice des customs', Money(tProfit), 'mc-green' },
                { 'Factures envoyées', tBillsN .. ' (' .. Money(tBills) .. ')' },
                { 'Réparations / nettoyages', tRep .. ' / ' .. tClean },
                { 'Fourrières', tostring(tImp) },
            },
        })
        staffItems = items
        if MecaUI.isOpen then
            local all = BuildItems(); all.staff = staffItems
            MecaUI.Update({ items = all })
        end
    end)
end

local CATS = {
    { id = 'annonce',   label = 'Annonces',     icon = 'megaphone' },
    { id = 'facture',   label = 'Facturation',  icon = 'bill' },
    { id = 'repa',      label = 'Réparations',  icon = 'wrench' },
    { id = 'remorq',    label = 'Remorquage',   icon = 'tow' },
    { id = 'sansrampe', label = 'Sans rampe',   icon = 'attach' },
}
local STAFF_CAT = { id = 'staff', label = 'Employés', icon = 'user' }

-- ------------------------------------------------------------------ actions
local function DoBill(index, target)
    local v = config.facture[index]
    if not v then return end
    local player, distance = ESX.Game.GetClosestPlayer()
    if target then -- joueur cliqué (menu contextuel)
        player = target
        distance = #(GetEntityCoords(PlayerPedId()) - GetEntityCoords(GetPlayerPed(target)))
    end
    if player == -1 or distance > 3.0 then
        return MecaNotify("~r~Aucun joueur autour")
    end
    if BillingProps == nil then
        local ped = PlayerPedId()
        local coords = GetEntityCoords(ped)
        requestmodel('bzzz_prop_payment_terminal')
        requestAnim('cellphone@')
        BillingProps = CreateObject(`bzzz_prop_payment_terminal`, coords.x, coords.y, coords.z, true, true, false)
        AttachEntityToEntity(BillingProps, ped, GetPedBoneIndex(ped, 57005), 0.18, 0.01, 0.0, -54.0, 220.0, 43.0, false, false, false, false, 1, true)
        TaskPlayAnim(ped, 'cellphone@', 'cellphone_text_read_base', 8.0, 1.0, -1, 49, 0, false, false, false)
    end
    Wait(2000)
    local soc = GetMecanoSociety()
    local jobName = soc and soc.society or ESX.GetPlayerData().job.name
    TriggerServerEvent('esx_billing:sendBill', GetPlayerServerId(player), 'society_' .. jobName, soc and soc.label or ESX.GetPlayerData().job.label, v.price)
    TriggerServerEvent('vMecano:billSent', index)
    MecaNotify("Vous avez envoyé une facture de ~g~" .. v.price .. "~s~€", 'Facture')
    DeleteEntity(BillingProps)
    ClearPedTasks(PlayerPedId())
    BillingProps = nil
end

local function DoImpound(target)
    local ped = PlayerPedId()
    local vehicle = target or ESX.Game.GetVehicleInDirection()
    if not DoesEntityExist(vehicle) then return MecaNotify("Aucun véhicule à proximité") end
    TaskStartScenarioInPlace(ped, 'WORLD_HUMAN_CLIPBOARD', 0, true)
    Wait(15000)
    SetVehicleTyreBurst(vehicle, 0, true, 1000.0)
    SetVehicleTyreBurst(vehicle, 1, true, 1000.0)
    DeleteEntity(vehicle)
    TriggerServerEvent('vMecano:actionDone', 'impound')
    MecaNotify("~g~Le véhicule a été mis en fourrière.")
    ClearPedTasks(ped)
end

local function DoClean(target)
    local ped = PlayerPedId()
    local vehicle = target or ESX.Game.GetVehicleInDirection()
    if not DoesEntityExist(vehicle) then return MecaNotify("Aucun véhicule à proximité") end
    TaskStartScenarioInPlace(ped, "WORLD_HUMAN_MAID_CLEAN", 0, true)
    Wait(7000)
    SetVehicleDirtLevel(vehicle, 0.0)
    ClearPedTasks(ped)
    TriggerServerEvent('vMecano:actionDone', 'clean')
    MecaNotify("Le véhicule a été nettoyé !")
end

local function DoRepair(target)
    local ped = PlayerPedId()
    local vehicle = target or ESX.Game.GetVehicleInDirection()
    local zonePos = config.actionZone[ESX.GetPlayerData().job.name]
    if not zonePos or #(GetEntityCoords(ped) - zonePos) > 150.0 then
        return MecaNotify("~r~Vous êtes trop loin de votre centre de travail pour faire cette action !")
    end
    if not DoesEntityExist(vehicle) then return MecaNotify("~r~Vous n'avez pas de véhicule à réparer !") end
    -- ParislifeRP : le module « accidents » de PRLF_Core ne retient plus le véhicule au sol pendant la réparation
    local accidents = GetResourceState('PRLF_Core') == 'started'
    if accidents then pcall(function() exports['PRLF_Core']:PauseHold(vehicle, 15000) end) end
    TaskStartScenarioInPlace(ped, 'PROP_HUMAN_BUM_BIN', 0, true)
    Wait(7000)
    -- ParislifeRP : on prend le contrôle réseau du véhicule, sinon la réparation peut ne pas s'appliquer
    if not NetworkHasControlOfEntity(vehicle) then
        NetworkRequestControlOfEntity(vehicle)
        local t = GetGameTimer()
        while not NetworkHasControlOfEntity(vehicle) and GetGameTimer() - t < 2000 do Wait(50) end
    end
    SetVehicleFixed(vehicle)
    SetVehicleDeformationFixed(vehicle)
    SetVehicleUndriveable(vehicle, false)
    SetVehicleEngineOn(vehicle, true, true)
    -- ParislifeRP : véhicule libéré (s'il n'avait plus de roues) et remis sur ses roues
    FreezeEntityPosition(vehicle, false)
    SetVehicleOnGroundProperly(vehicle)
    -- ParislifeRP : compteur d'accidents remis à zéro, fumée coupée
    if accidents then pcall(function() exports['PRLF_Core']:NotifyRepaired(vehicle) end) end
    ClearPedTasksImmediately(ped)
    TriggerServerEvent('vMecano:actionDone', 'repair')
    MecaNotify("~g~Le véhicule a été réparé.")
end

local function DoTowToggle()
    local playerPed = PlayerPedId()
    local playerCoords = GetEntityCoords(playerPed)
    local target = GetClosestVehicle(playerCoords, 5.0, 0, 70)
    local towTruck = GetVehiclePedIsIn(playerPed, true)
    if not IsVehicleModel(towTruck, GetHashKey('flatbed')) then
        return MecaNotify("~r~Vous devez être dans une dépanneuse (flatbed).")
    end
    if CurrentlyTowedVehicle == nil then
        if not DoesEntityExist(target) then return MecaNotify("~r~Aucun véhicule à proximité") end
        if IsPedInAnyVehicle(playerPed, true) then return MecaNotify("~r~Vous devez être à pied pour attacher un véhicule.") end
        if towTruck == target then return MecaNotify("~r~Vous ne pouvez pas remorquer votre propre véhicule.") end
        ClearPedTasks(playerPed)
        AttachEntityToEntity(target, towTruck, 20, -0.5, -5.0, 1.0, 0.0, 0.0, 0.0, false, false, false, false, 20, true)
        CurrentlyTowedVehicle = target
        MecaNotify("~g~Véhicule attaché")
    else
        AttachEntityToEntity(CurrentlyTowedVehicle, towTruck, 20, -0.5, -12.0, 1.0, 0.0, 0.0, 0.0, false, false, false, false, 20, true)
        DetachEntity(CurrentlyTowedVehicle, true, true)
        SetVehicleOnGroundProperly(CurrentlyTowedVehicle)
        CurrentlyTowedVehicle = nil
        MecaNotify("~g~Véhicule détaché")
    end
end

-- actions partagées avec le menu contextuel (Alt + clic)
MecaActions = { Bill = DoBill, Repair = DoRepair, Clean = DoClean, Impound = DoImpound, TowToggle = DoTowToggle }

local ACTIONS = {
    rep_fix = DoRepair, rep_clean = DoClean, rep_impound = DoImpound, tow_toggle = DoTowToggle,
    ramp_deploy = function() ExecuteCommand("deployramp") end,
    ramp_remove = function() ExecuteCommand("ramprm") end,
    ramp_attach = function() ExecuteCommand("attach") end,
    ramp_detach = function() ExecuteCommand("detach") end,
}

local function FireEmployee(id)
    local emp = staffIds[id]
    if not emp or not IsBoss() then return end
    ESX.TriggerServerCallback('vMecano:fireEmployee', function(r)
        r = r or {}
        MecaNotify(r.ok and r.msg or ('~r~' .. (r.msg or 'Licenciement impossible.')), 'Entreprise')
        if r.ok then LoadStaff() end -- liste mise à jour
    end, emp.identifier)
end

local function OnSelect(id, _, text)
    -- employés : pas besoin d'être en service, la tablette reste ouverte
    if id:match('^emp_') then return FireEmployee(id) end
    if not config.service then return MecaNotify("~r~Vous devez prendre votre service") end
    -- annonces : la fenêtre reste ouverte
    if id == 'ann_open' then return TriggerServerEvent("ryze:annonce", "open") end
    if id == 'ann_close' then return TriggerServerEvent("ryze:annonce", "closed") end
    if id == 'ann_custom' then
        if text and #text >= 4 and #text <= 160 then TriggerServerEvent("ryze:personnaliseAnnonce", text) end
        return
    end
    -- les autres actions se font dans le monde : on ferme la tablette d'abord
    MecaUI.Close()
    local bill = id:match('^bill_(%d+)$')
    CreateThread(function()
        if bill then DoBill(tonumber(bill))
        elseif ACTIONS[id] then ACTIONS[id]() end
    end)
end

function F6Menu()
    if MecaUI.isOpen then return MecaUI.Close() end
    local soc = GetMecanoSociety()
    if not soc then return end
    local me = nil
    ESX.TriggerServerCallback('vMecano:getMe', function(r) me = r or {} end, soc.society)
    local t = GetGameTimer() + 1500
    while not me and GetGameTimer() < t do Wait(0) end
    me = me or {}
    CreateThread(function() SaveMyFace() end)
    local boss = IsBoss()
    local cats = {}
    for _, c in ipairs(CATS) do cats[#cats + 1] = c end
    if boss then cats[#cats + 1] = STAFF_CAT end
    local items = BuildItems()
    if boss then items.staff = staffItems or {} end
    MecaUI.Open({
        title = 'Tablette', brand = soc.label, society = soc.society,
        name = me.name, grade = me.grade, face = Headshot(PlayerPedId()),
        hint = config.service and 'En service' or 'Hors service — prends ton service',
        hintClass = config.service and 'mc-green' or 'mc-red',
        cats = cats, items = items, icon = 'wrench',
        foot = soc.label,
        empty = 'Aucune action disponible.',
        emptyBy = { staff = 'Chargement de la liste des employés…' },
    }, {
        select = OnSelect,
        close = FreeHeadshots,
        category = function(cat)
            if cat == 'staff' and boss then LoadStaff() end -- (affiche « Chargement… » le temps de la requête) -- toujours à jour quand on ouvre l'onglet
        end,
    })

    -- repères visuels pendant que la tablette est ouverte (comme avant)
    CreateThread(function()
        while MecaUI.isOpen do
            Wait(0)
            if MecaUI.cat == 'facture' then
                local player, distance = ESX.Game.GetClosestPlayer()
                if player ~= -1 and distance <= 3.0 then
                    local c = GetEntityCoords(GetPlayerPed(player))
                    DrawMarker(22, c.x, c.y, c.z + 1.3, 0.0, 0.0, 0.0, 0.0, 180.0, 0.0, 0.3, 0.3, 0.3, 227, 38, 46, 200, false, true, 2, false, nil, nil, false)
                end
            elseif MecaUI.cat == 'repa' then
                local vehicle = ESX.Game.GetVehicleInDirection()
                if DoesEntityExist(vehicle) then
                    local c = GetEntityCoords(vehicle)
                    DrawMarker(2, c.x, c.y, c.z + 1.5, 0, 0, 0, 0, 180.0, 0.0, 0.5, 0.5, 0.5, 15, 36, 99, 200, false, true, 2, false, nil, nil, false)
                end
            end
        end
    end)
end

-- met la tablette à jour si on prend / quitte son service pendant qu'elle est ouverte
RegisterNetEvent("ryze:service")
AddEventHandler("ryze:service", function()
    Wait(0)
    if MecaUI.isOpen and GetMecanoSociety() then
        local all = BuildItems()
        if IsBoss() then all.staff = staffItems or {} end
        MecaUI.Update({ items = all, hint = config.service and 'En service' or 'Hors service — prends ton service' })
    end
end)

RegisterCommand('tablettemecano', function() F6Menu() end, false)
RegisterKeyMapping('tablettemecano', 'Mécano : ouvrir la tablette', 'keyboard', 'F6')
