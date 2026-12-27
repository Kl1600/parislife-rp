local _ENV = PRLF_Core.Env("ltd") -- environnement isolé du module (évite les conflits de variables)
if not PRLF_Core.IsEnabled("ltd") then return end

-- =====================================================================
--  Tablette LTD (F6) — même interface que la tablette mécano
--  Remplace le menu RageUI. Les actions sont les mêmes qu'avant.
-- =====================================================================
ESX = exports.es_extended:getSharedObject()

CreateThread(function()
    while ESX.GetPlayerData().job == nil do Wait(500) end
    ESX.PlayerData = ESX.GetPlayerData()
end)

RegisterNetEvent('esx:playerLoaded')
AddEventHandler('esx:playerLoaded', function(xPlayer)
    ESX.PlayerData = xPlayer
end)

local enService = false -- prise de service (obligatoire pour les actions)
LtdIsInService = function() return enService end

RegisterNetEvent('esx:setJob')
AddEventHandler('esx:setJob', function(job)
    ESX.PlayerData = ESX.PlayerData or {}
    ESX.PlayerData.job = job
    -- plus au LTD : fin de service et tablette fermée
    if enService and not Config.rLTD[job.name] then
        enService = false
        TriggerServerEvent('prlf_ltd:setService', false)
    end
    if LtdUI.isOpen and not Config.rLTD[job.name] then LtdUI.Close() end
end)

RegisterNetEvent('esx:setJob2')
AddEventHandler('esx:setJob2', function(job2)
    ESX.PlayerData = ESX.PlayerData or {}
    ESX.PlayerData.job2 = job2
end)

local BillingProps = nil

function requestmodel(model)
    RequestModel(model)
    while not HasModelLoaded(model) do
        Wait(1)
        RequestModel(model)
    end
end

function requestAnim(dict)
    RequestAnimDict(dict)
    while not HasAnimDictLoaded(dict) do
        Wait(20)
    end
end

local SUPPLIER = vector3(2747.967529, 3472.784180, 55.673401)

local function IsBoss()
    local _, job = LtdMyShop()
    return job and job.grade_name == 'boss'
end

-- ------------------------------------------------------------------ facturation
-- prix de revente d'un article : « Sell » dans la config, sinon prix fournisseur × Config.LtdMarge
function LtdSellPrice(v)
    if tonumber(v.Sell) then return math.floor(tonumber(v.Sell)) end
    return math.floor(v.Price * (tonumber(Config.LtdMarge) or 1.5) + 0.5)
end

-- cartes de facturation : un produit du stock = une carte (prix de revente), + montant libre
function LtdBillItems(id, wrap, targetText)
    wrap = wrap or function(t) return t end
    local list = {}
    for k, v in ipairs(Config.rLTD[id].StockItem) do
        local sell = LtdSellPrice(v)
        list[#list + 1] = wrap({
            id = 'bill_' .. k, label = LtdClean(v.Name), icon = 'box', price = sell,
            desc = targetText or "Facture le joueur le plus proche (3 m maximum). Il est marqué d'une flèche rouge.",
            rows = {
                { 'Prix de revente', LtdMoney(sell), 'mc-green' },
                { 'Prix fournisseur', LtdMoney(v.Price) },
                { 'Marge par article', LtdMoney(sell - v.Price), sell >= v.Price and 'mc-green' or 'mc-red' },
            },
            amount = true, amountLabel = 'Quantité', amountPh = 'Ex. : 1', amountMax = 100,
            button = 'Facturer',
        })
    end
    -- produits vendus sans passer par le fournisseur (menu, petits pétards…)
    for k, v in ipairs(Config.LtdExtraSell or {}) do
        list[#list + 1] = wrap({
            id = 'sell_' .. k, label = v.Name, icon = 'shop', price = v.Sell,
            desc = targetText or "Facture le joueur le plus proche (3 m maximum). Il est marqué d'une flèche rouge.",
            rows = { { 'Prix de revente', LtdMoney(v.Sell), 'mc-green' } },
            amount = true, amountLabel = 'Quantité', amountPh = 'Ex. : 1', amountMax = 100,
            button = 'Facturer',
        })
    end
    list[#list + 1] = wrap({
        id = 'bill', label = 'Montant libre', icon = 'bill',
        desc = (targetText or "Facture le joueur le plus proche (3 m maximum).") .. " Motif et montant au choix.",
        rows = { { 'Société', Config.rLTD[id].lang.title_f6 or id } },
        input = true, inputMin = 2, inputPh = 'Motif de la facture (ex. : courses)',
        amount = true, amountLabel = 'Montant (€)', amountPh = 'Ex. : 250', amountMax = 1000000,
        button = 'Envoyer la facture',
    })
    return list
end

-- transforme le bouton cliqué en (motif, montant) ; nil si invalide
function LtdBillFromSelect(id, sel, text, amount)
    amount = math.floor(tonumber(amount) or 0)
    if sel == 'bill' then
        text = tostring(text or ''):gsub('[\r\n]+', ' ')
        if amount < 1 or amount > 1000000 or #text < 2 then return nil end
        return text, amount
    end
    if amount < 1 or amount > 100 then return nil end
    local k = tonumber(sel:match('^bill_(%d+)$'))
    local v = k and Config.rLTD[id].StockItem[k]
    if v then return ('%dx %s'):format(amount, LtdClean(v.Name)), LtdSellPrice(v) * amount end
    k = tonumber(sel:match('^sell_(%d+)$'))
    v = k and (Config.LtdExtraSell or {})[k]
    if v then return ('%dx %s'):format(amount, v.Name), math.floor(v.Sell) * amount end
    return nil
end

-- ------------------------------------------------------------------ contenu
local function BuildItems(id)
    local on = enService
    local rlang = Config.rLTD[id].lang
    local function item(t)
        t.off = not on
        if not on then t.rows = { { 'Service', 'Hors service', 'mc-red' } } end
        return t
    end

    return {
        service = {
            {
                id = 'svc_toggle', icon = 'power',
                label = on and 'Terminer son service' or 'Prendre son service',
                desc = on and "Tu es en service. Termine-le quand tu quittes le magasin."
                    or "Obligatoire pour utiliser les actions du LTD (annonces, factures, fournisseur).",
                rows = { { 'Statut', on and 'En service' or 'Hors service', on and 'mc-green' or 'mc-red' } },
                button = on and 'Terminer mon service' or 'Prendre mon service',
                danger = on or nil,
            },
        },
        annonce = {
            item({ id = 'ann_open', label = "Annonce d'ouverture", icon = 'open', desc = "Prévient tout le serveur que le magasin est ouvert.", button = "Publier l'annonce", rows = { { 'Délai entre deux annonces', '5 min' } } }),
            item({ id = 'ann_close', label = 'Annonce de fermeture', icon = 'closed', desc = "Prévient tout le serveur que le magasin est fermé.", button = "Publier l'annonce", rows = { { 'Délai entre deux annonces', '5 min' } } }),
            item({ id = 'ann_recruit', label = 'Annonce de recrutement', icon = 'recruit', desc = "Prévient tout le serveur que le magasin recrute.", button = "Publier l'annonce", rows = { { 'Délai entre deux annonces', '5 min' } } }),
            item({ id = 'ann_custom', label = 'Annonce personnalisée', icon = 'text', desc = "Écris ton propre message, envoyé à tout le serveur.", button = "Publier l'annonce", input = true, clear = true }),
            item({ id = 'ann_staff', label = 'Message aux employés', icon = 'mail', desc = "Message envoyé uniquement aux employés du LTD.", button = 'Envoyer le message', input = true, clear = true, inputPh = 'Ton message aux employés (4 à 160 caractères)' }),
        },
        facture = LtdBillItems(id, item),
        fournisseur = {
            item({ id = 'gps_supplier', label = 'Fournisseur', icon = 'gps', desc = "Place le GPS sur le fournisseur, où le patron achète le stock du magasin.", button = 'Placer le GPS' }),
        },
    }
end

local CATS = {
    { id = 'service',     label = 'Service',     icon = 'power' },
    { id = 'annonce',     label = 'Annonces',    icon = 'megaphone' },
    { id = 'facture',     label = 'Facturation', icon = 'bill' },
    { id = 'fournisseur', label = 'Fournisseur', icon = 'truck' },
}
local STAFF_CAT = { id = 'staff', label = 'Employés', icon = 'users' }
local HIST_CAT = { id = 'hist', label = 'Historique', icon = 'clock' }

-- ---------------------------------------------------------------- employés (patron)
local staffItems = nil
local staffIds = {}
local currentShop = nil

local function AllItems()
    local all = BuildItems(currentShop)
    if IsBoss() then
        all.staff = staffItems or {}
        all.hist = LtdHistory.Items()
    end
    return all
end

local function Duration(min)
    min = math.floor(tonumber(min) or 0)
    if min < 60 then return min .. ' min' end
    return ('%d h %02d'):format(min // 60, min % 60)
end

local function LoadStaff()
    local list = lib.callback.await('prlf_ltd:getEmployees', false)
    if not list or list.error then
        staffItems = {}
        PRLF_Core.Notify('~r~' .. ((list and list.error) or 'Liste des employés indisponible.'), 'Entreprise')
        if LtdUI.isOpen then LtdUI.Update({ items = { staff = {} } }) end
        return
    end
    staffIds = {}
    local T = { online = 0, svc = 0, buys = 0, buysT = 0, buysW = 0, bills = 0, billsT = 0, billsW = 0, paidT = 0, unpaidN = 0, unpaidT = 0, svcT = 0, svcW = 0 }
    local best, bestT = nil, 0
    local items = {}
    for i, e in ipairs(list) do
        if e.status ~= 'Hors ligne' then T.online = T.online + 1 end
        if e.status == 'En service' then T.svc = T.svc + 1 end
        T.buys, T.buysT, T.buysW = T.buys + e.buys, T.buysT + e.buysTotal, T.buysW + e.buysWeek
        T.bills, T.billsT, T.billsW = T.bills + e.bills, T.billsT + e.billsTotal, T.billsW + e.billsWeek
        T.paidT, T.unpaidN, T.unpaidT = T.paidT + e.paidTotal, T.unpaidN + e.unpaid, T.unpaidT + e.unpaidTotal
        T.svcT, T.svcW = T.svcT + e.svcTotal, T.svcW + e.svcWeek
        if e.billsWeek > bestT then best, bestT = e.name, e.billsWeek end

        local img = nil
        if e.src then
            local pl = GetPlayerFromServerId(e.src)
            if pl ~= -1 then img = LtdHeadshot(GetPlayerPed(pl)) end
        end
        local cardId = 'emp_' .. (e.identifier or tostring(i))
        if e.canFire and e.identifier then staffIds[cardId] = { identifier = e.identifier, name = e.name } end

        local net = e.paidTotal - e.buysTotal
        local rows = {
            { 'Grade', e.grade },
            { 'Statut', e.status .. (e.svcNow and (' (' .. Duration(e.svcNow) .. ')') or ''), e.status == 'En service' and 'mc-green' or (e.status == 'Hors ligne' and 'mc-red' or '') },
            { 'Temps de service (7 j / total)', Duration(e.svcWeek) .. ' / ' .. Duration(e.svcTotal) },
            { 'Bilan' },
            { 'Bénéfice net pour l’entreprise', LtdMoney(net), net >= 0 and 'mc-green' or 'mc-red' },
            { 'Ventes (factures)' },
            { 'Factures envoyées', e.bills .. ' (' .. LtdMoney(e.billsTotal) .. ')' },
            { 'Ces 7 derniers jours', e.billsWeekN .. ' (' .. LtdMoney(e.billsWeek) .. ')' },
            { 'Payées', e.paid .. ' (' .. LtdMoney(e.paidTotal) .. ')', 'mc-green' },
            { 'En attente de paiement', e.unpaid .. ' (' .. LtdMoney(e.unpaidTotal) .. ')', e.unpaid > 0 and 'mc-red' or '' },
            { 'Dernière facture', e.billsLast or '—' },
            { 'Achats au fournisseur' },
            { 'Achats', e.buys .. ' (' .. e.buysQty .. ' articles)' },
            { 'Coût pour l’entreprise', LtdMoney(e.buysTotal), e.buysTotal > 0 and 'mc-red' or '' },
            { 'Ces 7 derniers jours', LtdMoney(e.buysWeek) },
            { 'Dernier achat', e.buysLast or '—' },
        }
        if #e.top > 0 then
            rows[#rows + 1] = { 'Articles les plus achetés' }
            for _, t in ipairs(e.top) do
                rows[#rows + 1] = { LtdClean(t.label), 'x' .. t.qty .. ' · ' .. LtdMoney(t.total) }
            end
        end

        items[#items + 1] = {
            id = cardId, label = e.name, icon = 'user', tag = e.grade, img = img, online = e.status ~= 'Hors ligne',
            desc = 'Bénéfice net = factures payées − achats au fournisseur.',
            button = e.canFire and 'Licencier' or nil,
            confirm = e.canFire and ('Confirmer : licencier ' .. e.name) or nil,
            danger = e.canFire or nil,
            rows = rows,
        }
    end
    local net = T.paidT - T.buysT
    table.insert(items, 1, {
        id = 'emp_total', label = "Total de l'entreprise", icon = 'shop', tag = #list .. ' employés',
        desc = 'Bénéfice net = factures payées − achats au fournisseur.',
        rows = {
            { 'Bilan' },
            { 'Bénéfice net', LtdMoney(net), net >= 0 and 'mc-green' or 'mc-red' },
            { 'Équipe' },
            { 'Employés', tostring(#list) },
            { 'Connectés / en service', T.online .. ' / ' .. T.svc, T.svc > 0 and 'mc-green' or '' },
            { 'Temps de service (7 j / total)', Duration(T.svcW) .. ' / ' .. Duration(T.svcT) },
            { 'Meilleur vendeur (7 j)', best and (best .. ' (' .. LtdMoney(bestT) .. ')') or '—' },
            { 'Ventes (factures)' },
            { 'Factures envoyées', T.bills .. ' (' .. LtdMoney(T.billsT) .. ')' },
            { 'Ces 7 derniers jours', LtdMoney(T.billsW) },
            { 'Payées', LtdMoney(T.paidT), 'mc-green' },
            { 'En attente de paiement', T.unpaidN .. ' (' .. LtdMoney(T.unpaidT) .. ')', T.unpaidN > 0 and 'mc-red' or '' },
            { 'Achats au fournisseur' },
            { 'Achats', tostring(T.buys) },
            { 'Coût pour l’entreprise', LtdMoney(T.buysT), T.buysT > 0 and 'mc-red' or '' },
            { 'Ces 7 derniers jours', LtdMoney(T.buysW) },
        },
    })
    staffItems = items
    if LtdUI.isOpen then LtdUI.Update({ items = { staff = staffItems } }) end
end

local function FireEmployee(cardId)
    local emp = staffIds[cardId]
    if not emp or not IsBoss() then return end
    local r = lib.callback.await('prlf_ltd:fireEmployee', false, emp.identifier) or {}
    PRLF_Core.Notify(r.ok and r.msg or ('~r~' .. (r.msg or 'Licenciement impossible.')), 'Entreprise')
    if r.ok then LoadStaff() end
end

-- ------------------------------------------------------------------ actions
local function DoBill(id, reason, amount, target)
    local rlang = Config.rLTD[id].lang
    local player, distance = ESX.Game.GetClosestPlayer()
    if target then -- joueur cliqué (menu contextuel)
        player = target
        local ped = GetPlayerPed(target)
        distance = (ped ~= 0 and DoesEntityExist(ped)) and #(GetEntityCoords(PlayerPedId()) - GetEntityCoords(ped)) or 999.0
    end
    if player == -1 or distance > 3.0 then
        return PRLF_Core.Notify("~r~Aucun joueur à proximité !")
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
    TriggerServerEvent('esx_billing:sendBill', GetPlayerServerId(player), 'society_' .. id, 'LTD', amount)
    TriggerServerEvent('prlf_ltd:billSent', amount, reason)
    PRLF_Core.Notify('Vous avez envoyé une facture de ~g~' .. amount .. ' €~s~\nRaison : ~b~' .. reason, rlang.title_sendBilling)
    DeleteEntity(BillingProps)
    ClearPedTasks(PlayerPedId())
    BillingProps = nil
end

local function SetService(on)
    enService = on and true or false
    TriggerServerEvent('prlf_ltd:setService', enService)
    PRLF_Core.Notify(enService and "~g~Vous avez pris votre service." or "~r~Vous avez terminé votre service.")
    if LtdUI.isOpen then
        LtdUI.Update({
            items = AllItems(),
            hint = enService and 'En service' or 'Hors service — prends ton service',
            hintClass = enService and 'mc-green' or 'mc-red',
            select = { cat = 'service', id = 'svc_toggle' },
        })
    end
end

local function OnSelect(sel, _, text, amount)
    local id = currentShop
    if not id or not Config.rLTD[id] then return end
    if sel:match('^emp_') then return CreateThread(function() FireEmployee(sel) end) end
    -- historique (patron) : pas besoin d'être en service
    if sel:match('^[he]_') and IsBoss() and LtdHistory.Select(sel, text) then return end
    if sel == 'svc_toggle' then return SetService(not enService) end
    if not enService then return PRLF_Core.Notify("~r~Vous devez prendre votre service.") end

    -- annonces : la tablette reste ouverte
    if sel == 'ann_open' then return TriggerServerEvent('dpr_ltdJob:AnnonceOuverture') end
    if sel == 'ann_close' then return TriggerServerEvent('dpr_ltdJob:AnnonceFermeture') end
    if sel == 'ann_recruit' then return TriggerServerEvent('dpr_ltdJob:AnnonceRecrutement') end
    if sel == 'ann_custom' or sel == 'ann_staff' then
        text = tostring(text or ''):gsub('[\r\n]+', ' ')
        if #text < 4 or #text > 160 then return end
        return ExecuteCommand((sel == 'ann_custom' and 'LTD ' or 'eLTD ') .. text)
    end
    if sel == 'gps_supplier' then
        SetNewWaypoint(SUPPLIER.x, SUPPLIER.y)
        return PRLF_Core.Notify("~g~GPS défini sur le fournisseur.")
    end
    if sel == 'bill' or sel:match('^bill_%d+$') or sel:match('^sell_%d+$') then
        local reason, total = LtdBillFromSelect(id, sel, text, amount)
        if not reason then return end
        LtdUI.Close() -- l'action se fait dans le monde
        return CreateThread(function() DoBill(id, reason, total) end)
    end
end

-- facture depuis le menu contextuel (Alt + clic sur un joueur) : produits du stock au prix de revente
function LtdOpenBill(target)
    local id = LtdMyShop()
    if not id then return end
    if not enService then return PRLF_Core.Notify("~r~Vous devez prendre votre service.") end
    if LtdUI.isOpen then LtdUI.Close() end
    local rlang = Config.rLTD[id].lang
    local ped = GetPlayerPed(target)
    local list = LtdBillItems(id, nil, "Facture le joueur que tu as visé (3 m maximum).")
    LtdUI.Open({
        title = 'Facture', brand = rlang.title_f6 or 'LTD',
        hint = 'Joueur visé : ID ' .. GetPlayerServerId(target), hintClass = 'mc-green',
        cats = { { id = 'facture', label = 'Produits', icon = 'bill' } },
        items = { facture = list }, icon = 'bill', pick = 'Choisis un produit',
    }, {
        select = function(sel, _, text, amount)
            local reason, total = LtdBillFromSelect(id, sel, text, amount)
            if not reason then return end
            LtdUI.Close()
            CreateThread(function() DoBill(id, reason, total, target) end)
        end,
    })
    -- flèche rouge sur le joueur visé
    CreateThread(function()
        while LtdUI.isOpen do
            Wait(0)
            if DoesEntityExist(ped) then
                local c = GetEntityCoords(ped)
                DrawMarker(22, c.x, c.y, c.z + 1.3, 0.0, 0.0, 0.0, 0.0, 180.0, 0.0, 0.3, 0.3, 0.3, 227, 38, 46, 200, false, true, 2, false, nil, nil, false)
            end
        end
    end)
end

function OpenMenuF6ltd(id)
    if LtdUI.isOpen then return LtdUI.Close() end
    currentShop = id
    local rlang = Config.rLTD[id].lang
    local me = lib.callback.await('prlf_ltd:getMe', false) or {}
    local boss = IsBoss()
    local cats = {}
    for _, c in ipairs(CATS) do cats[#cats + 1] = c end
    if boss then
        cats[#cats + 1] = STAFF_CAT
        cats[#cats + 1] = HIST_CAT
        LtdHistory.Reset()
    end
    LtdUI.Open({
        title = 'Tablette', brand = rlang.title_f6 or 'LTD',
        name = me.name, grade = me.grade, face = LtdHeadshot(PlayerPedId()),
        hint = enService and 'En service' or 'Hors service — prends ton service',
        hintClass = enService and 'mc-green' or 'mc-red',
        cats = cats, items = AllItems(), icon = 'shop',
        cat = enService and 'annonce' or 'service',
        empty = 'Aucune action disponible.',
        emptyBy = { staff = 'Chargement de la liste des employés…', hist = 'Chargement de l’historique…' },
    }, {
        select = OnSelect,
        close = LtdFreeHeadshots,
        category = function(cat)
            if cat == 'staff' and IsBoss() then CreateThread(LoadStaff) end
            if cat == 'hist' and IsBoss() then CreateThread(function() LtdHistory.Load(1) end) end
        end,
    })

    -- flèche rouge sur le joueur qui recevra la facture
    CreateThread(function()
        while LtdUI.isOpen do
            Wait(0)
            if LtdUI.cat == 'facture' then
                local player, distance = ESX.Game.GetClosestPlayer()
                if player ~= -1 and distance <= 3.0 then
                    local c = GetEntityCoords(GetPlayerPed(player))
                    DrawMarker(22, c.x, c.y, c.z + 1.3, 0.0, 0.0, 0.0, 0.0, 180.0, 0.0, 0.3, 0.3, 0.3, 227, 38, 46, 200, false, true, 2, false, nil, nil, false)
                end
            else
                Wait(200)
            end
        end
    end)
end

Keys.Register('F6', 'ltdFDP', 'Ouvrir le menu F6 ltd', function()
    local id = LtdMyShop()
    if id then OpenMenuF6ltd(id) end
end)

-- reconnexion : le serveur ne garde pas le service, on repart hors service
AddEventHandler('onClientResourceStart', function(res)
    if res == GetCurrentResourceName() then enService = false end
end)

RegisterNetEvent('dpr_LTDJob:MessageEmployer')
AddEventHandler('dpr_LTDJob:MessageEmployer', function(service, nom, message)
    if service == 'employer' then
        PlaySoundFrontend(-1, "Start_Squelch", "CB_RADIO_SFX", 1)
        PRLF_Core.Notify('Employé : ~y~' .. nom .. '~s~\n' .. message, 'Message LTD', 10000)
        Wait(14000)
        PlaySoundFrontend(-1, "End_Squelch", "CB_RADIO_SFX", 1)
    end
end)

-- Blips --
local BLIPS = {
    { vector3(26.96812, -1353.35, 29.33924), 'LTD Sud 24/7' },
    { vector3(-711.0842, -909.7864, 19.21559), 'LTD Centre 24/7' },
    { vector3(112.727791, 6632.483398, 31.997187), 'LTD Nord 24/7' },
}
CreateThread(function()
    for _, b in ipairs(BLIPS) do
        local blip = AddBlipForCoord(b[1].x, b[1].y, b[1].z)
        SetBlipSprite(blip, 52)
        SetBlipDisplay(blip, 4)
        SetBlipScale(blip, 0.7)
        SetBlipColour(blip, 2)
        SetBlipAsShortRange(blip, true)
        BeginTextCommandSetBlipName('STRING')
        AddTextComponentSubstringPlayerName(b[2])
        EndTextCommandSetBlipName(blip)
    end
end)
