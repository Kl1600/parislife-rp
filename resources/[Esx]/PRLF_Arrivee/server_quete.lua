-- =====================================================================
--  PRLF_Arrivee - quête de bienvenue (serveur)
--  Le serveur décide de tout : étape en cours, validations, récompenses.
--  Le client ne fait qu'afficher et signaler « je suis arrivé ».
-- =====================================================================
local ESX = exports['es_extended']:getSharedObject()
local RES = 'prlf_quete' -- préfixe des événements de la quête
local Steps = QueteConfig.Steps

-- Webhook Discord (côté serveur uniquement, jamais dans config.lua qui est envoyé aux joueurs)
local WEBHOOK = ""          -- colle ici ton lien de webhook Discord
local LOG_EACH_STEP = true  -- log à chaque étape (sinon seulement fin / abandon)

local players = {}      -- [src] = { identifier, name, step, data }
local newPlayers = {}   -- [src] = identifier : personnage créé pendant cette session
local skipConfirm = {}  -- [src] = os.time() de la 1re demande /passerquete

-- ---------------------------------------------------------------------
--  Base de données
-- ---------------------------------------------------------------------
CreateThread(function()
    MySQL.query.await([[
        CREATE TABLE IF NOT EXISTS `prlf_quete` (
            `identifier` VARCHAR(60) NOT NULL,
            `step` INT NOT NULL DEFAULT 1,
            `status` VARCHAR(10) NOT NULL DEFAULT 'active',
            `data` TEXT NULL,
            `started_at` TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
            `updated_at` TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
            PRIMARY KEY (`identifier`)
        )
    ]])

    -- avertissements de config
    for i, s in ipairs(Steps) do
        if (s.type == 'goto' or s.type == 'interact') and not s.coords then
            print(('[^3PRLF_Arrivee/quête^7] Étape %d « %s » : coordonnées manquantes, elle sera passée automatiquement. Utilise /quetepos en jeu.'):format(i, s.id))
        end
    end
end)

local function Save(src)
    local p = players[src]
    if not p then return end
    MySQL.update('UPDATE prlf_quete SET step = ?, status = ?, data = ? WHERE identifier = ?',
        { p.step, p.status, json.encode(p.data or {}), p.identifier })
end

-- ---------------------------------------------------------------------
--  Outils
-- ---------------------------------------------------------------------
local function FirstName(xPlayer)
    local fn = xPlayer.get and xPlayer.get('firstName')
    if fn and fn ~= '' then return fn end
    local name = xPlayer.getName and xPlayer.getName() or ''
    return name:match('^(%S+)') or name
end

local function TotalMoney(xPlayer)
    local cash = xPlayer.getMoney and xPlayer.getMoney() or 0
    local bank = 0
    local acc = xPlayer.getAccount and xPlayer.getAccount('bank')
    if acc then bank = acc.money or 0 end
    return cash + bank
end

local function Log(title, src, extra, color)
    if WEBHOOK == '' then return end
    local p = players[src]
    PerformHttpRequest(WEBHOOK, function() end, 'POST', json.encode({
        username = "Parislife RP",
        embeds = { {
            title = title,
            color = color or 1984255,
            description = ("**Joueur :** %s (ID %s)\n**Identifiant :** `%s`%s"):format(
                GetPlayerName(src) or '?', src, p and p.identifier or '?', extra and ('\n' .. extra) or ''),
            footer = { text = "PRLF_Arrivee - quête" },
            timestamp = os.date("!%Y-%m-%dT%H:%M:%SZ"),
        } },
    }), { ['Content-Type'] = 'application/json' })
end

local function GiveReward(src, reward)
    local xPlayer = ESX.GetPlayerFromId(src)
    if not xPlayer or type(reward) ~= 'table' then return nil end
    local parts = {}
    if (reward.bank or 0) > 0 then
        xPlayer.addAccountMoney('bank', reward.bank)
        parts[#parts + 1] = ('%d € en banque'):format(reward.bank)
    end
    if (reward.money or 0) > 0 then
        xPlayer.addMoney(reward.money)
        parts[#parts + 1] = ('%d € en liquide'):format(reward.money)
    end
    for _, it in ipairs(reward.items or {}) do
        local ok, err = pcall(function() xPlayer.addInventoryItem(it.name, it.count or 1) end)
        if ok then
            parts[#parts + 1] = ('%dx %s'):format(it.count or 1, it.label or it.name)
        else
            print(('[PRLF_Arrivee/quête] Objet de récompense introuvable : %s (%s)'):format(it.name, tostring(err)))
        end
    end
    if #parts == 0 then return nil end
    return table.concat(parts, ', ')
end

local function HasLicense(identifier, license)
    local ok, res = pcall(function()
        return MySQL.scalar.await('SELECT COUNT(1) FROM user_licenses WHERE owner = ? AND type = ?', { identifier, license })
    end)
    return ok and (tonumber(res) or 0) > 0
end

local function HasItem(xPlayer, item, count)
    local ok, it = pcall(function() return xPlayer.getInventoryItem(item) end)
    return ok and it and (it.count or 0) >= (count or 1)
end

-- ---------------------------------------------------------------------
--  Déroulé
-- ---------------------------------------------------------------------
local StartStep -- déclaré plus bas

local function SendState(src, showDialogue)
    local p = players[src]
    if not p or p.status ~= 'active' then return end
    TriggerClientEvent(RES .. ':state', src, {
        index = p.step,
        total = #Steps,
        name = p.name,
        showDialogue = showDialogue,
        data = p.data,
    })
end

local function Finish(src)
    local p = players[src]
    if not p then return end
    p.status = 'done'
    Save(src)
    TriggerClientEvent(RES .. ':finished', src, p.name)
    Log("✅ Quête de bienvenue terminée", src, nil, 3066993)
    players[src] = nil
end

local function CompleteStep(src, index)
    local p = players[src]
    if not p or p.status ~= 'active' or p.step ~= index then return false end
    local step = Steps[index]
    local summary = GiveReward(src, step.reward)
    TriggerClientEvent(RES .. ':stepDone', src, index, summary)
    if LOG_EACH_STEP then
        Log(("Étape %d/%d terminée : %s"):format(index, #Steps, step.title), src,
            ("**Temps sur l'étape :** %d min"):format(math.floor((p.data.elapsed or 0) / 60)))
    end
    if index >= #Steps then
        Finish(src)
    else
        p.step = index + 1
        SetTimeout(2500, function()
            if players[src] then StartStep(src) end
        end)
    end
    return true
end

StartStep = function(src)
    local p = players[src]
    if not p then return end
    local step = Steps[p.step]
    if not step then return Finish(src) end
    local xPlayer = ESX.GetPlayerFromId(src)

    p.data = { elapsed = 0 }
    if step.type == 'earn' and xPlayer then
        p.data.baseline = TotalMoney(xPlayer)
    end
    Save(src)

    -- étape de déplacement sans coordonnées : on la passe
    if (step.type == 'goto' or step.type == 'interact') and not step.coords then
        p.step = p.step + 1
        if p.step > #Steps then return Finish(src) end
        return StartStep(src)
    end

    SendState(src, true)
end

-- reprise après reconnexion (sans réinitialiser la progression de l'étape)
local function Resume(src, row)
    local xPlayer = ESX.GetPlayerFromId(src)
    if not xPlayer then return end
    players[src] = {
        identifier = row.identifier,
        name = FirstName(xPlayer),
        step = math.max(1, math.min(tonumber(row.step) or 1, #Steps)),
        status = 'active',
        data = (row.data and json.decode(row.data)) or { elapsed = 0 },
    }
    local p = players[src]
    if Steps[p.step].type == 'earn' and not p.data.baseline then
        p.data.baseline = TotalMoney(xPlayer)
    end
    SendState(src, true)
end

local function LoadPlayer(src)
    if players[src] then return end -- déjà en cours
    local xPlayer = ESX.GetPlayerFromId(src)
    if not xPlayer then return end
    local row = MySQL.single.await('SELECT * FROM prlf_quete WHERE identifier = ?', { xPlayer.identifier })
    if row and row.status == 'active' then
        Resume(src, row)
    end
end

-- Démarrage : à la fin de la vidéo d'intro
RegisterNetEvent(RES .. ':begin', function()
    local src = source
    if players[src] then return SendState(src, true) end
    local xPlayer = ESX.GetPlayerFromId(src)
    if not xPlayer then return end

    local row = MySQL.single.await('SELECT * FROM prlf_quete WHERE identifier = ?', { xPlayer.identifier })
    if row then
        if row.status == 'active' then Resume(src, row) end
        return -- déjà terminée ou abandonnée
    end

    -- seulement pour un personnage créé pendant cette session
    if newPlayers[src] ~= xPlayer.identifier then return end
    newPlayers[src] = nil

    MySQL.insert.await('INSERT IGNORE INTO prlf_quete (identifier, step, status, data) VALUES (?, 1, ?, ?)',
        { xPlayer.identifier, 'active', '{}' })
    players[src] = { identifier = xPlayer.identifier, name = FirstName(xPlayer), step = 1, status = 'active', data = {} }
    Log("🆕 Quête de bienvenue commencée", src)
    StartStep(src)
end)

-- personnage tout juste créé (envoyé par PRLF_creator)
AddEventHandler('prlf:characterCreatedServer', function(src, identifier)
    newPlayers[src] = identifier
end)

-- le client signale qu'il est arrivé : on vérifie la position côté serveur
RegisterNetEvent(RES .. ':reached', function(index)
    local src = source
    local p = players[src]
    if not p or p.step ~= index then return end
    local step = Steps[index]
    if not step or (step.type ~= 'goto' and step.type ~= 'interact') or not step.coords then return end
    local ped = GetPlayerPed(src)
    if ped == 0 then return end
    local dist = #(GetEntityCoords(ped) - step.coords)
    if dist > (step.radius or 4.0) + 8.0 then return end -- marge pour la latence
    CompleteStep(src, index)
end)

-- location de véhicule réussie (PRLF_Core, module location : le véhicule loué vient d'apparaître)
RegisterNetEvent('ryze:confirmRentalSpawn', function()
    local src = source
    local p = players[src]
    if not p then return end
    local step = Steps[p.step]
    if step and step.type == 'rental' then
        SetTimeout(1500, function() CompleteStep(src, p.step) end)
    end
end)

-- choix final
RegisterNetEvent(RES .. ':choice', function(index, choiceId)
    local src = source
    local p = players[src]
    if not p or p.step ~= index then return end
    local step = Steps[index]
    if not step or step.type ~= 'choice' then return end
    local chosen
    for _, c in ipairs(step.choices or {}) do
        if c.id == choiceId then chosen = c end
    end
    if not chosen then return end
    p.data.choice = chosen.id
    TriggerClientEvent(RES .. ':choiceText', src, chosen.text)
    Log("Choix du camp : " .. chosen.label, src)
    CompleteStep(src, index)
end)

-- ---------------------------------------------------------------------
--  Vérifications automatiques (objet, licence, argent, temps de jeu)
-- ---------------------------------------------------------------------
local POLL = 5 -- secondes
CreateThread(function()
    local saveTick = 0
    while true do
        Wait(POLL * 1000)
        saveTick = saveTick + 1
        for src, p in pairs(players) do
            local step = Steps[p.step]
            local xPlayer = ESX.GetPlayerFromId(src)
            if step and xPlayer and p.status == 'active' then
                p.data.elapsed = (p.data.elapsed or 0) + POLL
                local done = false
                local progress

                if step.type == 'item' then
                    done = HasItem(xPlayer, step.item, step.count)
                elseif step.type == 'license' then
                    done = HasLicense(p.identifier, step.license)
                elseif step.type == 'earn' then
                    local gained = math.max(0, TotalMoney(xPlayer) - (p.data.baseline or 0))
                    done = gained >= (step.amount or 0)
                    progress = ('%d / %d €'):format(math.min(gained, step.amount or 0), step.amount or 0)
                elseif step.type == 'job' then
                    local job = xPlayer.getJob and xPlayer.getJob() or xPlayer.job
                    for _, j in ipairs(step.jobs or {}) do
                        if job and job.name == j then done = true end
                    end
                elseif step.type == 'playtime' then
                    local mins = math.floor(p.data.elapsed / 60)
                    done = mins >= (step.minutes or 5)
                    progress = ('%d / %d min'):format(mins, step.minutes or 5)
                end

                if not done and step.fallbackMinutes and p.data.elapsed >= step.fallbackMinutes * 60 then
                    done = true
                end

                if done then
                    CompleteStep(src, p.step)
                elseif progress and progress ~= p.lastProgress then
                    p.lastProgress = progress
                    TriggerClientEvent(RES .. ':progress', src, progress)
                end
            end
        end
        if saveTick % 6 == 0 then -- toutes les 30 s
            for src in pairs(players) do Save(src) end
        end
    end
end)

-- ---------------------------------------------------------------------
--  Connexion / déconnexion
-- ---------------------------------------------------------------------
AddEventHandler('esx:playerLoaded', function(src)
    SetTimeout(8000, function() LoadPlayer(src) end) -- laisse le temps au spawn / skin
end)

AddEventHandler('playerDropped', function()
    local src = source
    if players[src] then Save(src) end
    players[src] = nil
    newPlayers[src] = nil
    skipConfirm[src] = nil
end)

-- redémarrage de la ressource : on reprend les joueurs en ligne
CreateThread(function()
    Wait(2000)
    for _, xPlayer in pairs(ESX.GetExtendedPlayers()) do
        LoadPlayer(xPlayer.source)
    end
end)

-- ---------------------------------------------------------------------
--  Abandon (joueur) et commandes staff
-- ---------------------------------------------------------------------
RegisterCommand('passerquete', function(src)
    if src == 0 or not QueteConfig.AllowSkip then return end
    local p = players[src]
    if not p then return end
    local now = os.time()
    if not skipConfirm[src] or now - skipConfirm[src] > 15 then
        skipConfirm[src] = now
        TriggerClientEvent(RES .. ':notify', src, "Tape encore /passerquete dans les 15 secondes pour abandonner la quête (les récompenses restantes seront perdues).")
        return
    end
    skipConfirm[src] = nil
    p.status = 'skipped'
    Save(src)
    Log("⏭️ Quête abandonnée à l'étape " .. p.step .. "/" .. #Steps, src, nil, 15105570)
    players[src] = nil
    TriggerClientEvent(RES .. ':stop', src)
    TriggerClientEvent(RES .. ':notify', src, "Quête abandonnée. Bon jeu sur Parislife !")
end, false)

-- /resetquete [id] : relance la quête d'un joueur depuis le début (staff)
RegisterCommand('resetquete', function(src, args)
    local target = tonumber(args[1] or '')
    if not target then return print('Usage : resetquete [id]') end
    local xPlayer = ESX.GetPlayerFromId(target)
    if not xPlayer then return print('Joueur introuvable') end
    MySQL.insert.await([[
        INSERT INTO prlf_quete (identifier, step, status, data) VALUES (?, 1, 'active', '{}')
        ON DUPLICATE KEY UPDATE step = 1, status = 'active', data = '{}'
    ]], { xPlayer.identifier })
    players[target] = { identifier = xPlayer.identifier, name = FirstName(xPlayer), step = 1, status = 'active', data = {} }
    StartStep(target)
    print(('[PRLF_Arrivee/quête] Quête relancée pour %s'):format(GetPlayerName(target)))
end, true)

-- /quetestats : à quelle étape les nouveaux s'arrêtent (console serveur ou staff)
RegisterCommand('quetestats', function(src)
    local rows = MySQL.query.await('SELECT status, step, COUNT(*) AS n FROM prlf_quete GROUP BY status, step ORDER BY status, step') or {}
    local lines = { '--- Quête de bienvenue ---' }
    for _, r in ipairs(rows) do
        local s = Steps[r.step]
        lines[#lines + 1] = ('%-8s étape %d (%s) : %d joueur(s)'):format(r.status, r.step, s and s.title or '?', r.n)
    end
    local text = table.concat(lines, '\n')
    if src == 0 then print(text) else TriggerClientEvent('chat:addMessage', src, { args = { 'Quête', text } }) end
end, true)

-- Intégration : un autre script peut valider l'étape en cours
--   exports.PRLF_Arrivee:CompleteStep(src, "permis")
exports('CompleteStep', function(src, stepId)
    local p = players[src]
    if not p then return false end
    local step = Steps[p.step]
    if step and step.id == stepId then return CompleteStep(src, p.step) end
    return false
end)
exports('IsInQuest', function(src) return players[src] ~= nil end)
