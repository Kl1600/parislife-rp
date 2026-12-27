local _ENV = PRLF_Core.Env("ltd") -- environnement isolé du module (évite les conflits de variables)
if not PRLF_Core.IsEnabled("ltd") then return end

ESX = exports.es_extended:getSharedObject()

Config = Config or {}
Config.WebhookURL =
"https://discord.com/api/webhooks/1318387268024668263/YM-B_VrhaTz-xAgnty7zzIDx7R0wCdEllAXcYEya5ym3d-adecNc567eIZD9MIuHS6qj" -- Ici Anzor met le webhook c tout

-- Fonction d'envoi au webhook
local function SendWebhookMessage(title, description, color)
    if not Config.WebhookURL or Config.WebhookURL == "" then return end

    local embed = {
        {
            ["title"] = title,
            ["description"] = description,
            ["color"] = color or 16777215,
            ["footer"] = {
                ["text"] = os.date("%d/%m/%Y %X")
            }
        }
    }

    PerformHttpRequest(Config.WebhookURL, function(err, text, headers) end, 'POST', json.encode({ embeds = embed }),
        { ['Content-Type'] = 'application/json' })
end

local function LogStockPurchase(shopId, playerName, playerIdentifier, itemName, itemLabel, price, quantity)
    exports.oxmysql:execute(
        'INSERT INTO ltd_stock_history (shop_id, player_name, player_identifier, item_name, item_label, price, quantity) VALUES (?, ?, ?, ?, ?, ?, ?)',
        { shopId, playerName, playerIdentifier, itemName, itemLabel, price, quantity }
    )
end

TriggerEvent('esx_phone:registerNumber', 'ltd', 'LTD Centre', true, true)
TriggerEvent('esx_society:registerSociety', 'ltd', 'LTD Centre', 'society_ltd', 'society_ltd', 'society_ltd',
    { type = 'private' })

TriggerEvent('esx_phone:registerNumber', 'ltdsud', 'LTD Sud', true, true)
TriggerEvent('esx_society:registerSociety', 'ltdsud', 'LTD Sud', 'society_ltdsud', 'society_ltdsud', 'society_ltdsud',
    { type = 'private' })

TriggerEvent('esx_phone:registerNumber', 'ltdnord', 'LTD Nord', true, true)
TriggerEvent('esx_society:registerSociety', 'ltdnord', 'LTD Nord', 'society_ltdnord', 'society_ltdnord',
    'society_ltdnord', { type = 'private' })

RegisterNetEvent('esx:playerLoaded')
AddEventHandler('esx:playerLoaded', function(xPlayer)
    PlayerData = xPlayer
end)

local function notifyAdvanced(src, title, subtitle, message, char, iconType)
    local xPlayer = ESX.GetPlayerFromId(src)
    if xPlayer then
        PRLF_Core.NotifyPlayer(src, "~y~" .. xPlayer.getName() .. "~s~\n" .. tostring(message), title, 8000)
    end
end

function isPlayerLTD(xPlayer)
    for k, jobName in pairs(Config.rLTD) do
        if xPlayer then
            if xPlayer.job then
                if xPlayer.job.name == k then
                    return true
                end
            end
        end
    end

    return false
end

-- achat au fournisseur (sécurisé : magasin = métier du joueur, quantité entière > 0, prix total vérifié)
local lastTake = {}
RegisterServerEvent('dpr_LTDshop:TakeItem')
AddEventHandler('dpr_LTDshop:TakeItem', function(Name, Item, id, quantity)
    local _src = source
    local xPlayer = ESX.GetPlayerFromId(_src)
    if not xPlayer then
        return
    end
    if not isPlayerLTD(xPlayer) then return end
    local job = xPlayer.getJob()
    if id ~= job.name or not Config.rLTD[id] then return end -- uniquement le stock de son propre magasin
    quantity = math.floor(tonumber(quantity) or 0)
    if quantity < 1 or quantity > 1000 then return end
    local now = GetGameTimer()
    if lastTake[_src] and now - lastTake[_src] < 800 then return end -- anti-spam
    lastTake[_src] = now

    local rLang = Config.rLTD[id].lang

    for k, v in pairs(Config.rLTD[id].StockItem) do
        if v.Name == Name and v.Item == Item then
            if v.Taked >= v.Limit then
                notifyAdvanced(_src, rLang.notif_title, '~o~2~r~4~g~7', "Vous avez atteint la limite journalière !")
                return
            end
            if quantity > v.Limit - v.Taked then
                notifyAdvanced(_src, rLang.notif_title, '~o~2~r~4~g~7',
                    "Votre quantité est trop grande et dépasse la limite journalière !")
                return
            end
            local total = v.Price * quantity
            TriggerEvent('esx_addonaccount:getSharedAccount', 'society_' .. id, function(account)
                if not account or account.money < total then
                    notifyAdvanced(_src, rLang.notif_title, '~o~2~r~4~g~7', "L'entreprise n'a pas assez d'argent !")
                    return
                end
                if v.Item ~= "puff" and not xPlayer.canCarryItem(v.Item, quantity) then
                    notifyAdvanced(_src, rLang.notif_title, '~o~2~r~4~g~7',
                        "~r~Vous ne pouvez pas en porter plus sur vous.")
                    return
                end
                account.removeMoney(total)
                Config.rLTD[id].StockItem[k].Taked = v.Taked + quantity
                TriggerClientEvent("dpr:addItem", -1, k, Config.rLTD[id].StockItem[k].Taked, id)
                if v.Item ~= "puff" then
                    xPlayer.addInventoryItem(v.Item, quantity)
                else
                    TriggerEvent("daipuff", _src, 0)
                end

                LogStockPurchase(id, xPlayer.getName(), xPlayer.getIdentifier(), v.Item, v.Name, v.Price, quantity)

                Citizen.Wait(500)
                notifyAdvanced(_src, rLang.notif_title, '~o~2~r~4~g~7',
                    "Vous venez de prendre ~b~" .. quantity .. "x " .. v.Name .. " ~s~!")

                SendWebhookMessage("LTD Action - Prise d'Item",
                    "Le joueur **" .. xPlayer.getName() .. "** (ID: " .. _src .. ") a pris " .. quantity .. "x " .. v.Name,
                    3066993)
            end)
            return
        end
    end
end)

-- Annonces publiques
local cooldowns = {}

local function isOnCooldown(playerId)
    local currentTime = os.time()
    if cooldowns[playerId] and cooldowns[playerId] > currentTime then
        local remaining = cooldowns[playerId] - currentTime
        return true, remaining
    else
        return false, 0
    end
end

local function setCooldown(playerId)
    local currentTime = os.time()
    cooldowns[playerId] = currentTime + 300
end

local function announceToAll(source, sender, title, subtitle, message)
    local xPlayer = ESX.GetPlayerFromId(source)
    if not isPlayerLTD(xPlayer) then return end

    local CHAR = Config.rLTD[xPlayer.getJob().name].CharNotif
    PRLF_Core.NotifyPlayer(-1, "~y~" .. tostring(sender) .. "~s~\n" .. tostring(message), title, 8000)
end

-- Annonce d'ouverture
RegisterServerEvent('dpr_ltdJob:AnnonceOuverture')
AddEventHandler('dpr_ltdJob:AnnonceOuverture', function()
    local _src = source
    local xPlayer = ESX.GetPlayerFromId(_src)
    if not isPlayerLTD(xPlayer) then return end

    local onCd, remaining = isOnCooldown(_src)
    if onCd then
        notifyAdvanced(_src, 'LTD Centre 🏪', '~r~Erreur',
            'Veuillez patienter encore ' .. remaining .. ' secondes avant de pouvoir faire une nouvelle annonce.')
        return
    end

    local rLang = Config.rLTD[xPlayer.getJob().name].lang
    local msg = rLang.notif_open

    if #msg > 200 then
        notifyAdvanced(_src, 'LTD Centre 🏪', '~r~Erreur', 'Le message dépasse la limite de 200 caractères.')
        return
    end

    setCooldown(_src)

    announceToAll(_src, xPlayer.getName(), rLang.notif_title, '~y~Annonce', msg)
    SendWebhookMessage("LTD Annonce",
        "Le joueur **" .. xPlayer.getName() .. "** (ID:" .. _src .. ") a annoncé l'ouverture du LTD.", 3066993)
end)

-- Annonce de fermeture
RegisterServerEvent('dpr_ltdJob:AnnonceFermeture')
AddEventHandler('dpr_ltdJob:AnnonceFermeture', function()
    local _src = source
    local xPlayer = ESX.GetPlayerFromId(_src)
    if not isPlayerLTD(xPlayer) then return end

    local onCd, remaining = isOnCooldown(_src)
    if onCd then
        notifyAdvanced(_src, 'LTD Centre 🏪', '~r~Erreur',
            'Veuillez patienter encore ' .. remaining .. ' secondes avant de pouvoir faire une nouvelle annonce.')
        return
    end

    local rLang = Config.rLTD[xPlayer.getJob().name].lang
    local msg = rLang.notif_close

    if #msg > 200 then
        notifyAdvanced(_src, 'LTD Centre 🏪', '~r~Erreur', 'Le message dépasse la limite de 200 caractères.')
        return
    end

    setCooldown(_src)

    announceToAll(_src, xPlayer.getName(), rLang.notif_title, '~y~Annonce', msg)
    SendWebhookMessage("LTD Annonce",
        "Le joueur **" .. xPlayer.getName() .. "** (ID:" .. _src .. ") a annoncé la fermeture du LTD.", 15105570)
end)

-- Annonce de recrutement
RegisterServerEvent('dpr_ltdJob:AnnonceRecrutement')
AddEventHandler('dpr_ltdJob:AnnonceRecrutement', function()
    local _src = source
    local xPlayer = ESX.GetPlayerFromId(_src)
    if not isPlayerLTD(xPlayer) then return end

    local onCd, remaining = isOnCooldown(_src)
    if onCd then
        notifyAdvanced(_src, 'LTD Centre 🏪', '~r~Erreur',
            'Veuillez patienter encore ' .. remaining .. ' secondes avant de pouvoir faire une nouvelle annonce.')
        return
    end

    local rLang = Config.rLTD[xPlayer.getJob().name].lang
    local msg = rLang.notif_recruit

    if #msg > 200 then
        notifyAdvanced(_src, 'LTD Centre 🏪', '~r~Erreur', 'Le message dépasse la limite de 200 caractères.')
        return
    end

    setCooldown(_src)

    announceToAll(_src, xPlayer.getName(), rLang.notif_title, '~y~Annonce', msg)
    SendWebhookMessage("LTD Annonce",
        "Le joueur **" .. xPlayer.getName() .. "** (ID:" .. _src .. ") a annoncé un recrutement du LTD.", 3447003)
end)

-- Commande /LTD pour annoncer à tous
RegisterCommand('LTD', function(source, args, rawCommand)
    local xPlayer = ESX.GetPlayerFromId(source)
    if not xPlayer then return end

    if not isPlayerLTD(xPlayer) then
        notifyAdvanced(source, 'LTD Centre 🏪', '~r~Erreur',
            'Tu n\'es pas membre de cette entreprise pour faire cette commande')
        return
    end

    local onCd, remaining = isOnCooldown(source)
    if onCd then
        notifyAdvanced(source, 'LTD Centre 🏪', '~r~Erreur',
            'Veuillez patienter encore ' .. remaining .. ' secondes avant de faire une nouvelle annonce.')
        return
    end

    local rLang = Config.rLTD[xPlayer.getJob().name].lang
    local msg = rawCommand:sub(4)

    if #msg > 200 then
        notifyAdvanced(source, 'LTD Centre 🏪', '~r~Erreur', 'Le message dépasse la limite de 200 caractères.')
        return
    end

    if msg and msg ~= "" then
        -- On applique le cooldown
        setCooldown(source)

        announceToAll(source, xPlayer.getName(), rLang.notif_title, '~y~Annonce', msg)
        SendWebhookMessage("LTD Centre Annonce",
            "Le joueur **" .. xPlayer.getName() .. "** (ID:" .. source .. ") a fait une annonce publique : " .. msg,
            15844367)
    else
        notifyAdvanced(source, 'LTD Centre 🏪', '~r~Erreur', 'Message vide.')
    end
end)

RegisterCommand('eLTD', function(source, args, rawCommand)
    local xPlayer = ESX.GetPlayerFromId(source)
    if not xPlayer then return end

    if not isPlayerLTD(xPlayer) then
        notifyAdvanced(source, 'LTD Centre 🏪', '~r~Erreur',
            'Tu n\'es pas membre de cette entreprise pour faire cette commande')
        return
    end

    local onCd, remaining = isOnCooldown(source)
    if onCd then
        notifyAdvanced(source, 'LTD Centre 🏪', '~r~Erreur',
            'Veuillez patienter encore ' .. remaining .. ' secondes avant de faire une nouvelle annonce.')
        return
    end

    local rLang = Config.rLTD[xPlayer.getJob().name].lang
    local msg = rawCommand:sub(5)

    if #msg > 200 then
        notifyAdvanced(source, 'LTD Centre 🏪', '~r~Erreur', 'Le message dépasse la limite de 200 caractères.')
        return
    end

    if msg and msg ~= "" then
        setCooldown(source)

        local xPlayers = ESX.GetPlayers()
        for _, playerId in ipairs(xPlayers) do
            local targetXPlayer = ESX.GetPlayerFromId(playerId)
            if isPlayerLTD(targetXPlayer) then
                notifyAdvanced(playerId, rLang.notif_title, '~y~Annonce', msg)
            end
        end

        SendWebhookMessage("LTD Annonce Interne",
            "Le joueur **" .. xPlayer.getName() .. "** (ID:" .. source .. ") a envoyé une annonce interne : " .. msg,
            3447003)
    else
        notifyAdvanced(source, rLang.notif_title, '~r~Erreur', 'Message vide.')
    end
end)

RegisterNetEvent('dpr_LTD:GiveItem')
AddEventHandler('dpr_LTD:GiveItem', function(Nom, Item)
    local _src = source
    local xPlayer = ESX.GetPlayerFromId(_src)
    if not xPlayer then return end
    if not isPlayerLTD(xPlayer) then
        notifyAdvanced(_src, 'LTD Centre 🏪', '~r~Erreur', 'Vous n\'avez pas le métier requis pour recevoir cet item.')
        return
    end

    xPlayer.addInventoryItem(Item, 1)

    SendWebhookMessage("LTD Distribution d'Item",
        "Le joueur **" .. xPlayer.getName() .. "** (ID:" .. _src .. ") a reçu un(e) " .. Nom .. ".", 15105570)
end)

ESX.RegisterUsableItem('kit_meca', function(source)
    local employees = exports['vMecanoBuilder']:GetEmployeesInService()
    if not employees then return end

    local parismeca   = employees['parismeca'] or employees['parismeca '] or {}
    local pariscustom = employees['pariscustom'] or {}

    local jobService  = 0

    for _, v in pairs(parismeca) do
        if v then jobService = jobService + 1 end
    end

    for _, v in pairs(pariscustom) do
        if v then jobService = jobService + 1 end
    end

    if jobService > 0 then
        notifyAdvanced(
            source,
            'Parislife RP',
            '~r~Erreur',
            "🔧 Des mécaniciens sont actuellement ~g~en service~s~.\n\nMerci de faire appel à eux, l'utilisation du kit de réparation est indisponible.",
            'CHAR_PARISLIFE'
        )
    else
        TriggerClientEvent('dpr:StartRepair', source)
    end
end)

RegisterNetEvent("dpr:removeItem")
AddEventHandler("dpr:removeItem", function()
    local _src = source
    local xPlayer = ESX.GetPlayerFromId(_src)
    if not xPlayer then return end

    xPlayer.removeInventoryItem("kit_meca", 1)

    SendWebhookMessage("LTD Action", "Le joueur **" .. xPlayer.getName() .. "** (ID:" .. _src ..
        ") a utilisé un kit_meca.", 16580608)
end)

RegisterNetEvent("dpr:removeItemNET")
AddEventHandler("dpr:removeItemNET", function()
    local _src = source
    local xPlayer = ESX.GetPlayerFromId(_src)
    if not xPlayer then return end

    xPlayer.removeInventoryItem("kit_meca", 1)

    SendWebhookMessage("LTD Action", "Le joueur **" .. xPlayer.getName() .. "** (ID:" .. _src ..
        ") a utilisé un kit_meca.", 16580608)
end)

ESX.RegisterUsableItem('kit_nettoyage', function(source)
    TriggerClientEvent('dpr:StartCleaning', source)
end)


ESX.RegisterServerCallback('ltd:getHistory', function(source, cb, shopId, page)
    local _src = source
    local xPlayer = ESX.GetPlayerFromId(_src)
    if not xPlayer or not isPlayerLTD(xPlayer) then
        cb({})
        return
    end
    if xPlayer.getJob().grade_name ~= 'boss' then return cb({}) end
    shopId = xPlayer.getJob().name
    page = math.max(1, math.floor(tonumber(page) or 1))

    local limit = 50
    local offset = ((page or 1) - 1) * limit

    exports.oxmysql:execute(
        'SELECT id, shop_id, player_name, player_identifier, item_name, item_label, price, quantity, DATE_FORMAT(date, \'%d/%m/%Y à %H:%i\') as date FROM ltd_stock_history WHERE shop_id = ? ORDER BY date DESC LIMIT ? OFFSET ?',
        { shopId, limit, offset },
        function(results)
            cb(results or {})
        end
    )
end)

ESX.RegisterServerCallback('ltd:searchHistory', function(source, cb, shopId, searchQuery)
    local _src = source
    local xPlayer = ESX.GetPlayerFromId(_src)
    if not xPlayer or not isPlayerLTD(xPlayer) then
        cb({})
        return
    end
    if xPlayer.getJob().grade_name ~= 'boss' then return cb({}) end
    shopId = xPlayer.getJob().name

    if not searchQuery or searchQuery == "" then
        cb({})
        return
    end

    local searchPattern = '%' .. searchQuery .. '%'

    exports.oxmysql:execute(
        'SELECT id, shop_id, player_name, player_identifier, item_name, item_label, price, quantity, DATE_FORMAT(date, \'%d/%m/%Y à %H:%i\') as date FROM ltd_stock_history WHERE shop_id = ? AND (player_name LIKE ? OR item_label LIKE ? OR item_name LIKE ?) ORDER BY date DESC LIMIT 100',
        { shopId, searchPattern, searchPattern, searchPattern },
        function(results)
            cb(results or {})
        end
    )
end)

ESX.RegisterServerCallback('ltd:getHistoryCount', function(source, cb, shopId)
    local _src = source
    local xPlayer = ESX.GetPlayerFromId(_src)
    if not xPlayer or not isPlayerLTD(xPlayer) then
        cb(0)
        return
    end
    if xPlayer.getJob().grade_name ~= 'boss' then return cb(0) end
    shopId = xPlayer.getJob().name

    exports.oxmysql:execute(
        'SELECT COUNT(*) as total FROM ltd_stock_history WHERE shop_id = ?',
        { shopId },
        function(results)
            if results and results[1] then
                cb(results[1].total)
            else
                cb(0)
            end
        end
    )
end)


-- =====================================================================
--  Tablette LTD (nouvelle interface) : identité, service, stock du jour,
--  historique, liste des employés et licenciement (patron)
-- =====================================================================
local inService = {} -- [source] = os.time() de la prise de service (tablette F6)

MySQL.ready(function()
    -- factures envoyées (une ligne par facture : permet les stats par période)
    MySQL.query([[
        CREATE TABLE IF NOT EXISTS `ltd_bills_log` (
            `id`         INT          NOT NULL AUTO_INCREMENT,
            `identifier` VARCHAR(80)  NOT NULL,
            `society`    VARCHAR(50)  NOT NULL,
            `amount`     INT          NOT NULL DEFAULT 0,
            `reason`     VARCHAR(60)  NOT NULL DEFAULT '',
            `date`       DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP,
            PRIMARY KEY (`id`),
            KEY `soc_id` (`society`, `identifier`)
        ) DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci
    ]])
    -- temps de service (une ligne par service terminé)
    MySQL.query([[
        CREATE TABLE IF NOT EXISTS `ltd_service_log` (
            `id`         INT          NOT NULL AUTO_INCREMENT,
            `identifier` VARCHAR(80)  NOT NULL,
            `society`    VARCHAR(50)  NOT NULL,
            `minutes`    INT          NOT NULL DEFAULT 0,
            `ended_at`   DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP,
            PRIMARY KEY (`id`),
            KEY `soc_id` (`society`, `identifier`)
        ) DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci
    ]])
end)

local function ltdJob(src)
    local xPlayer = ESX.GetPlayerFromId(src)
    if not xPlayer then return nil end
    local job = xPlayer.getJob()
    if job and Config.rLTD[job.name] then return xPlayer, job end
    return nil
end

-- fin de service : on enregistre la durée
local function endService(src)
    local sv = inService[src]
    if not sv then return end
    inService[src] = nil
    local minutes = math.floor((os.time() - sv.start) / 60)
    if minutes >= 1 then
        MySQL.insert('INSERT INTO ltd_service_log (identifier, society, minutes) VALUES (?, ?, ?)',
            { sv.identifier, sv.society, math.min(minutes, 24 * 60) })
    end
end

RegisterNetEvent('prlf_ltd:setService', function(state)
    local src = source
    local xPlayer, job = ltdJob(src)
    if state and xPlayer then
        if not inService[src] then
            inService[src] = { start = os.time(), identifier = xPlayer.identifier, society = job.name }
        end
    else
        endService(src)
    end
end)

AddEventHandler('esx:setJob', function(src, job)
    local sv = inService[src]
    if sv and not (job and job.name == sv.society) then endService(src) end
end)

AddEventHandler('playerDropped', function()
    endService(source)
    lastTake[source] = nil
end)

AddEventHandler('onResourceStop', function(res)
    if res ~= GetCurrentResourceName() then return end
    for src in pairs(inService) do endService(src) end
end)

-- factures envoyées (statistiques pour le patron)
local lastBill = {}
RegisterNetEvent('prlf_ltd:billSent', function(amount, reason)
    local src = source
    local xPlayer, job = ltdJob(src)
    if not xPlayer then return end
    amount = math.floor(tonumber(amount) or 0)
    if amount < 1 or amount > 1000000 then return end
    local now = os.time()
    if lastBill[src] and now - lastBill[src] < 2 then return end
    lastBill[src] = now
    reason = tostring(reason or ''):sub(1, 60)
    MySQL.insert('INSERT INTO ltd_bills_log (identifier, society, amount, reason) VALUES (?, ?, ?, ?)',
        { xPlayer.identifier, job.name, amount, reason })
end)

lib.callback.register('prlf_ltd:getMe', function(src)
    local xPlayer, job = ltdJob(src)
    if not xPlayer then return {} end
    return { name = xPlayer.getName(), grade = job.grade_label }
end)

-- quantités déjà prises aujourd'hui (stock du fournisseur)
lib.callback.register('prlf_ltd:getStock', function(src)
    local xPlayer, job = ltdJob(src)
    if not xPlayer then return {} end
    local t = {}
    for k, v in ipairs(Config.rLTD[job.name].StockItem) do t[k] = v.Taked end
    return t
end)

local HIST_SELECT = "SELECT id, player_name, item_name, item_label, price, quantity, DATE_FORMAT(date, '%d/%m/%Y à %H:%i') AS date FROM ltd_stock_history"

-- historique : réservé au patron (onglet de la tablette F6)
local function ltdBoss(src)
    local xPlayer, job = ltdJob(src)
    if xPlayer and job.grade_name == 'boss' then return xPlayer, job end
    return nil
end

lib.callback.register('prlf_ltd:getHistoryCount', function(src)
    local xPlayer, job = ltdBoss(src)
    if not xPlayer then return 0 end
    return MySQL.scalar.await('SELECT COUNT(*) FROM ltd_stock_history WHERE shop_id = ?', { job.name }) or 0
end)

lib.callback.register('prlf_ltd:getHistory', function(src, page)
    local xPlayer, job = ltdBoss(src)
    if not xPlayer then return {} end
    page = math.max(1, math.floor(tonumber(page) or 1))
    return MySQL.query.await(HIST_SELECT .. ' WHERE shop_id = ? ORDER BY date DESC LIMIT 50 OFFSET ?',
        { job.name, (page - 1) * 50 }) or {}
end)

lib.callback.register('prlf_ltd:searchHistory', function(src, q)
    local xPlayer, job = ltdBoss(src)
    if not xPlayer or type(q) ~= 'string' or #q < 1 or #q > 50 then return {} end
    local p = '%' .. q:gsub('[%%_\\]', '\\%0') .. '%'
    return MySQL.query.await(HIST_SELECT ..
        ' WHERE shop_id = ? AND (player_name LIKE ? OR item_label LIKE ? OR item_name LIKE ?) ORDER BY date DESC LIMIT 100',
        { job.name, p, p, p }) or {}
end)

-- liste des employés (patron uniquement) — petites requêtes séparées, sans JOIN
local function q(sql, params)
    local ok, r = pcall(MySQL.query.await, sql, params or {})
    return ok and r or {}
end

lib.callback.register('prlf_ltd:getEmployees', function(src)
    local xPlayer, job = ltdJob(src)
    if not xPlayer then return { error = 'Réservé aux employés du LTD.' } end
    if job.grade_name ~= 'boss' then return { error = 'Réservé au patron.' } end
    local society = job.name

    local gradeLabel = {}
    for _, g in ipairs(q('SELECT grade, label FROM job_grades WHERE job_name = ?', { society })) do
        gradeLabel[tonumber(g.grade)] = g.label
    end

    local rows, seen = {}, {}
    -- joueurs connectés d'abord (ESX n'enregistre le métier en base qu'à la sauvegarde)
    for _, xTarget in pairs(ESX.GetExtendedPlayers()) do
        seen[xTarget.identifier] = true
        local j = xTarget.getJob()
        if j and j.name == society then
            rows[#rows + 1] = {
                identifier = xTarget.identifier, name = xTarget.getName(),
                job_grade = tonumber(j.grade) or 0, gradeLabel = j.grade_label, src = xTarget.source,
            }
        end
    end
    for _, r in ipairs(q('SELECT identifier, firstname, lastname, job_grade FROM users WHERE job = ?', { society })) do
        if not seen[r.identifier] then
            rows[#rows + 1] = {
                identifier = r.identifier,
                name = ((r.firstname or '') .. ' ' .. (r.lastname or '')):gsub('^%s+', ''):gsub('%s+$', ''),
                job_grade = tonumber(r.job_grade) or 0,
            }
        end
    end
    table.sort(rows, function(a, b)
        if a.job_grade ~= b.job_grade then return a.job_grade > b.job_grade end
        return tostring(a.name) < tostring(b.name)
    end)

    -- achats au fournisseur (argent de l'entreprise)
    local buys = {}
    for _, r in ipairs(q([[SELECT player_identifier AS id, COUNT(*) AS n, COALESCE(SUM(quantity), 0) AS qty,
            COALESCE(SUM(price * quantity), 0) AS total,
            COALESCE(SUM(CASE WHEN `date` >= NOW() - INTERVAL 7 DAY THEN price * quantity ELSE 0 END), 0) AS week,
            DATE_FORMAT(MAX(`date`), '%d/%m/%Y à %H:%i') AS last
        FROM ltd_stock_history WHERE shop_id = ? GROUP BY player_identifier]], { society })) do
        buys[r.id] = r
    end
    local tops = {}
    for _, r in ipairs(q([[SELECT player_identifier AS id, item_label AS label, SUM(quantity) AS qty, SUM(price * quantity) AS total
        FROM ltd_stock_history WHERE shop_id = ? GROUP BY player_identifier, item_label ORDER BY total DESC]], { society })) do
        tops[r.id] = tops[r.id] or {}
        if #tops[r.id] < 5 then
            tops[r.id][#tops[r.id] + 1] = { label = r.label, qty = tonumber(r.qty) or 0, total = tonumber(r.total) or 0 }
        end
    end

    -- ventes (factures envoyées depuis la tablette)
    local bills = {}
    for _, r in ipairs(q([[SELECT identifier AS id, COUNT(*) AS n, COALESCE(SUM(amount), 0) AS total,
            COALESCE(SUM(CASE WHEN `date` >= NOW() - INTERVAL 7 DAY THEN amount ELSE 0 END), 0) AS week,
            COALESCE(SUM(CASE WHEN `date` >= NOW() - INTERVAL 7 DAY THEN 1 ELSE 0 END), 0) AS weekN,
            DATE_FORMAT(MAX(`date`), '%d/%m/%Y à %H:%i') AS last
        FROM ltd_bills_log WHERE society = ? GROUP BY identifier]], { society })) do
        bills[r.id] = r
    end
    -- factures pas encore payées (table de esx_billing)
    local unpaid = {}
    for _, r in ipairs(q([[SELECT sender AS id, COUNT(*) AS n, COALESCE(SUM(amount), 0) AS total
        FROM billing WHERE target = ? GROUP BY sender]], { 'society_' .. society })) do
        unpaid[r.id] = r
    end

    -- temps de service
    local svc = {}
    for _, r in ipairs(q([[SELECT identifier AS id, COALESCE(SUM(minutes), 0) AS total,
            COALESCE(SUM(CASE WHEN ended_at >= NOW() - INTERVAL 7 DAY THEN minutes ELSE 0 END), 0) AS week
        FROM ltd_service_log WHERE society = ? GROUP BY identifier]], { society })) do
        svc[r.id] = r
    end

    local myGrade, now = tonumber(job.grade) or 0, os.time()
    local list = {}
    for _, r in ipairs(rows) do
        local status = 'Hors ligne'
        local sv = r.src and inService[r.src]
        if r.src then status = sv and 'En service' or 'Connecté' end
        local b, bl, up, s = buys[r.identifier] or {}, bills[r.identifier] or {}, unpaid[r.identifier] or {}, svc[r.identifier] or {}
        local cur = sv and math.floor((now - sv.start) / 60) or 0 -- service en cours
        local billsN, billsT = tonumber(bl.n) or 0, tonumber(bl.total) or 0
        local unpaidN, unpaidT = math.min(tonumber(up.n) or 0, billsN), math.min(tonumber(up.total) or 0, billsT)
        list[#list + 1] = {
            identifier = r.identifier,
            name = (r.name and r.name ~= '') and r.name or 'Inconnu',
            grade = r.gradeLabel or gradeLabel[r.job_grade] or ('Grade ' .. r.job_grade),
            status = status, src = r.src,
            canFire = r.identifier ~= xPlayer.identifier and r.job_grade < myGrade,
            buys = tonumber(b.n) or 0, buysQty = tonumber(b.qty) or 0, buysTotal = tonumber(b.total) or 0,
            buysWeek = tonumber(b.week) or 0, buysLast = b.last, top = tops[r.identifier] or {},
            bills = billsN, billsTotal = billsT, billsWeek = tonumber(bl.week) or 0, billsWeekN = tonumber(bl.weekN) or 0,
            billsLast = bl.last, unpaid = unpaidN, unpaidTotal = unpaidT,
            paid = billsN - unpaidN, paidTotal = billsT - unpaidT,
            svcTotal = (tonumber(s.total) or 0) + cur, svcWeek = (tonumber(s.week) or 0) + cur, svcNow = sv and cur or nil,
        }
    end
    return list
end)

-- licencier un employé (patron, grade inférieur uniquement, jamais soi-même)
local lastFire = {}
lib.callback.register('prlf_ltd:fireEmployee', function(src, identifier)
    local xPlayer, job = ltdJob(src)
    if not xPlayer or type(identifier) ~= 'string' then return { ok = false, msg = 'Action impossible.' } end
    if job.grade_name ~= 'boss' then return { ok = false, msg = 'Réservé au patron.' } end
    if identifier == xPlayer.identifier then return { ok = false, msg = 'Tu ne peux pas te licencier toi-même.' } end
    local now = os.time()
    if lastFire[src] and now - lastFire[src] < 2 then return { ok = false, msg = 'Patiente un instant.' } end
    lastFire[src] = now
    local society, myGrade = job.name, tonumber(job.grade) or 0

    local xTarget = ESX.GetPlayerFromIdentifier(identifier)
    if xTarget then
        local j = xTarget.getJob()
        if not j or j.name ~= society then return { ok = false, msg = "Cette personne ne fait plus partie de l'entreprise." } end
        if (tonumber(j.grade) or 0) >= myGrade then return { ok = false, msg = 'Tu ne peux pas licencier ce grade.' } end
        local name = xTarget.getName()
        xTarget.setJob('unemployed', 0)
        endService(xTarget.source)
        PRLF_Core.NotifyPlayer(xTarget.source, ('Tu as été licencié de ~r~%s~s~.'):format(job.label or society), 'Entreprise')
        print(('[PRLF_Core][LTD] %s (%s) a licencié %s (%s) de %s'):format(xPlayer.getName(), xPlayer.identifier, name, identifier, society))
        SendWebhookMessage("LTD Licenciement", ("**%s** a licencié **%s** (%s)."):format(xPlayer.getName(), name, society), 15158332)
        return { ok = true, msg = ('~g~%s~s~ a été licencié.'):format(name) }
    end

    local row = MySQL.single.await('SELECT firstname, lastname, job_grade FROM users WHERE identifier = ? AND job = ?', { identifier, society })
    if not row then return { ok = false, msg = "Cette personne ne fait plus partie de l'entreprise." } end
    if (tonumber(row.job_grade) or 0) >= myGrade then return { ok = false, msg = 'Tu ne peux pas licencier ce grade.' } end
    MySQL.update.await("UPDATE users SET job = 'unemployed', job_grade = 0 WHERE identifier = ? AND job = ?", { identifier, society })
    local name = ((row.firstname or '') .. ' ' .. (row.lastname or '')):gsub('^%s+', ''):gsub('%s+$', '')
    print(('[PRLF_Core][LTD] %s (%s) a licencié %s (%s, hors ligne) de %s'):format(xPlayer.getName(), xPlayer.identifier, name, identifier, society))
    SendWebhookMessage("LTD Licenciement", ("**%s** a licencié **%s** (hors ligne, %s)."):format(xPlayer.getName(), name, society), 15158332)
    return { ok = true, msg = ('~g~%s~s~ a été licencié.'):format(name ~= '' and name or 'Employé') }
end)

AddEventHandler('playerDropped', function() lastFire[source] = nil; lastBill[source] = nil end)
