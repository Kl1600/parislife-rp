-- ParislifeRP : anti-mélange légal / illégal
-- =====================================================================
--  PRLF_Wype : un joueur ne peut pas passer d'un métier légal « sensible »
--  à l'illégal (job2), ni l'inverse, sans wype.
-- =====================================================================
local WypeConfig = {
    -- Job1 légaux concernés (nom dans la table jobs)
    LegalJobs = { police = true, gn = true, pompier = true, ambulance = true, gouv = true },

    -- Job2 : TOUS sont illégaux, sauf celui-ci (Civil)
    CivilJob2 = 'unemployed2',

    -- Joueurs qui ont DÉJÀ les deux au moment de l'installation :
    --   'next_change' = jail au prochain changement de job1 ou de job2 (conseillé)
    --   'jail'        = jail immédiat
    --   'ignore'      = jamais (ils sont simplement marqués)
    ExistingPlayers = 'next_change',

    -- Staff exemptés (groupes wolf-admin, colonne « name » de la table wolfadmin_ranks).
    -- Mettre ici tous les grades à partir de Modérateur.
    ExemptGroups = {
        f  = true, -- Fondateur
        gm = true, -- G.M
        gs = true, -- G.S
        m  = true, -- M (Modérateur)
    },

    CheckEvery = 300, -- secondes : vérification de secours (les changements de métier sont détectés tout de suite)

    Reason = "Mélange légal / illégal : wype obligatoire (VIP RSA)",

    Messages = {
        jailed = "Tu as mélangé un métier légal (police, gendarmerie, pompiers, CHU, gouvernement) et l'illégal : un wype est obligatoire. Contacte le staff (VIP RSA requis).",
    },

    -- Webhook Discord (alertes staff) : dans le server.cfg
    --   set prlf_wype_webhook "https://discord.com/api/webhooks/..."
}


-- =====================================================================
--  Anti-mélange légal / illégal (ex-PRLF_Wype, intégré à wolf-admin)
--  Table prlf_wype : ce que chaque personnage a déjà été (légal / illégal).
--  Le marquage ne s'efface qu'avec un wype (wolf-admin) ou /wypereset.
-- =====================================================================
ESX = ESX or exports['es_extended']:getSharedObject()
local cfg = WypeConfig
local cache = {}     -- [identifier] = ligne prlf_wype
local lastJobs = {}  -- [identifier] = "job1|job2" vu au dernier passage

CreateThread(function()
    MySQL.query([[
        CREATE TABLE IF NOT EXISTS `prlf_wype` (
            `identifier`   VARCHAR(60) NOT NULL,
            `legal_job`    VARCHAR(50) DEFAULT NULL,
            `illegal_job`  VARCHAR(50) DEFAULT NULL,
            `existing`     TINYINT(1) NOT NULL DEFAULT 0,
            `sanctioned`   TINYINT(1) NOT NULL DEFAULT 0,
            `updated_at`   TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
            PRIMARY KEY (`identifier`)
        )
    ]])
end)

local function Webhook(title, desc, color)
    local url = GetConvar('prlf_wype_webhook', '')
    if url == '' then return end
    PerformHttpRequest(url, function() end, 'POST', json.encode({
        username = 'Parislife RP',
        embeds = { { title = title, description = desc, color = color or 15158332, timestamp = os.date('!%Y-%m-%dT%H:%M:%SZ') } },
    }), { ['Content-Type'] = 'application/json' })
end

local function Load(identifier)
    if cache[identifier] ~= nil then return cache[identifier] end
    local row = MySQL.single.await('SELECT * FROM prlf_wype WHERE identifier = ?', { identifier })
    cache[identifier] = row or false
    return cache[identifier]
end

local function Save(identifier, row)
    cache[identifier] = row
    MySQL.insert([[
        INSERT INTO prlf_wype (identifier, legal_job, illegal_job, existing, sanctioned) VALUES (?, ?, ?, ?, ?)
        ON DUPLICATE KEY UPDATE legal_job = VALUES(legal_job), illegal_job = VALUES(illegal_job),
            existing = VALUES(existing), sanctioned = VALUES(sanctioned)
    ]], { identifier, row.legal_job, row.illegal_job, row.existing and 1 or 0, row.sanctioned and 1 or 0 })
end

local function Job2Name(xPlayer)
    local j2 = xPlayer.job2 or (xPlayer.getJob2 and xPlayer.getJob2())
    return j2 and j2.name or nil
end

local function Sanction(xPlayer, row, why)
    local src = xPlayer.source
    local ok, done = pcall(function() return WolfAdmin_WypeJail(src, cfg.Reason) end)
    if not ok or not done then
        print(('^1[Wype] Impossible de jail %s (%s)^0'):format(GetPlayerName(src) or '?', xPlayer.identifier))
        return
    end
    row.sanctioned = true
    Save(xPlayer.identifier, row)
    TriggerClientEvent('prlf_wype:notify', src, cfg.Messages.jailed)
    -- métiers ACTUELS du joueur (libellé + grade), en plus de l'historique
    local j1 = xPlayer.job or {}
    local j2 = xPlayer.job2 or (xPlayer.getJob2 and xPlayer.getJob2()) or {}
    local function fmt(j)
        if not j.name then return '?' end
        return ('%s (`%s`) — %s'):format(j.label or j.name, j.name, j.grade_label or tostring(j.grade or '?'))
    end
    local rp = ((xPlayer.get and xPlayer.get('firstName')) or '') .. ' ' .. ((xPlayer.get and xPlayer.get('lastName')) or '')
    Webhook('🚨 Mélange légal / illégal détecté',
        ('**Joueur :** %s (ID %s)\n**Personnage :** %s\n**Identifiant :** `%s`\n\n'
            .. '**Job1 actuel :** %s\n**Job2 actuel :** %s\n\n'
            .. '**Métier légal enregistré :** `%s`\n**Job2 illégal enregistré :** `%s`\n**Détail :** %s\n\nJail jusqu\'au wype.')
            :format(GetPlayerName(src) or '?', src, rp, xPlayer.identifier, fmt(j1), fmt(j2),
                row.legal_job or '?', row.illegal_job or '?', why))
    print(('[Wype] %s jail (%s / %s)'):format(xPlayer.identifier, row.legal_job or '?', row.illegal_job or '?'))
end

local function IsExempt(src)
    local data = Splayer and Splayer:get(src)
    return data and data.group and cfg.ExemptGroups[data.group] == true
end

local function Check(xPlayer)
    if not xPlayer or not xPlayer.identifier then return end
    -- Staff à partir de Modérateur : jamais marqué ni sanctionné
    if IsExempt(xPlayer.source) then return end
    local id = xPlayer.identifier
    local job1 = xPlayer.job and xPlayer.job.name
    local job2 = Job2Name(xPlayer)
    local isLegal = job1 and cfg.LegalJobs[job1] == true
    local isIllegal = job2 and job2 ~= cfg.CivilJob2

    local row = Load(id)
    local first = not row
    row = row or { legal_job = nil, illegal_job = nil, existing = false, sanctioned = false }
    local changed = false

    -- Joueur déjà « légal + illégal » à la première observation (installation du script)
    if first and isLegal and isIllegal then
        row.legal_job, row.illegal_job = job1, job2
        if cfg.ExistingPlayers == 'jail' then
            Save(id, row)
            return Sanction(xPlayer, row, 'déjà légal et illégal à l\'installation')
        end
        row.existing = true
        Save(id, row)
        lastJobs[id] = job1 .. '|' .. job2
        Webhook('ℹ️ Joueur déjà légal + illégal', ('**%s** (`%s`) : %s / %s. %s')
            :format(GetPlayerName(xPlayer.source) or '?', id, job1, job2,
                cfg.ExistingPlayers == 'ignore' and 'Ignoré.' or 'Jail au prochain changement de métier.'), 16776960)
        return
    end

    if isLegal and row.legal_job == nil then row.legal_job = job1; changed = true end
    if isIllegal and row.illegal_job == nil then row.illegal_job = job2; changed = true end
    if changed then Save(id, row) end

    -- Les deux côtés ont été touchés
    if row.legal_job and row.illegal_job then
        if row.sanctioned then
            return -- déjà sanctionné (le jail reste jusqu'au wype)
        end
        if row.existing then
            if cfg.ExistingPlayers == 'ignore' then return end
            local now = (job1 or '') .. '|' .. (job2 or '')
            if lastJobs[id] == nil then lastJobs[id] = now return end
            if lastJobs[id] == now then return end -- pas de changement de métier depuis
        end
        Sanction(xPlayer, row, ('%s puis %s'):format(row.legal_job, row.illegal_job))
    end
    lastJobs[id] = (job1 or '') .. '|' .. (job2 or '')
end

-- Vérification immédiate aux changements de métier, et régulière pour tout le monde
AddEventHandler('esx:setJob', function(src) SetTimeout(500, function() Check(ESX.GetPlayerFromId(src)) end) end)
AddEventHandler('esx:setJob2', function(src) SetTimeout(500, function() Check(ESX.GetPlayerFromId(tonumber(src) or src)) end) end)
AddEventHandler('esx:playerLoaded', function(src) SetTimeout(8000, function() Check(ESX.GetPlayerFromId(src)) end) end)

-- Optimisation (profiler) : avant, ESX.GetExtendedPlayers() copiait TOUS les joueurs d'un coup
-- (≈ 54 ms de blocage). Maintenant : 1 joueur par frame, et la vérif de secours toutes les 5 min
-- (les changements de métier sont de toute façon détectés tout de suite par les événements).
CreateThread(function()
    Wait(20000)
    while true do
        for _, pid in ipairs(GetPlayers()) do
            local xPlayer = ESX.GetPlayerFromId(tonumber(pid))
            if xPlayer then Check(xPlayer) end
            Wait(0)
        end
        Wait((cfg.CheckEvery or 300) * 1000)
    end
end)

-- Wype par wolf-admin : on efface tout pour ce personnage
AddEventHandler('prlf_wype:playerWiped', function(identifier)
    if not identifier then return end
    cache[identifier] = false
    lastJobs[identifier] = nil
    MySQL.update('DELETE FROM prlf_wype WHERE identifier = ?', { identifier })
    print(('[Wype] Wype de %s : marquage effacé.'):format(identifier))
end)

-- /wypereset [id] : efface le marquage et lève le jail (exception accordée par le staff)
RegisterCommand('wypereset', function(source, args)
    local xTarget = ESX.GetPlayerFromId(tonumber(args[1] or -1))
    local reply = function(m) if source == 0 then print('[Wype] ' .. m) else TriggerClientEvent('prlf_wype:notify', source, m) end end
    if not xTarget then return reply('Utilisation : wypereset <ID serveur>') end
    cache[xTarget.identifier] = false
    lastJobs[xTarget.identifier] = nil
    MySQL.update('DELETE FROM prlf_wype WHERE identifier = ?', { xTarget.identifier })
    pcall(function() WolfAdmin_WypeClearJail(xTarget.identifier) end)
    reply(('Marquage effacé et jail levé pour %s.'):format(GetPlayerName(xTarget.source) or '?'))
    Webhook('✅ Marquage réinitialisé', ('**%s** (`%s`) par %s'):format(GetPlayerName(xTarget.source) or '?', xTarget.identifier,
        source == 0 and 'la console' or (GetPlayerName(source) or '?')), 3066993)
end, true)

AddEventHandler('playerDropped', function()
    local xPlayer = ESX.GetPlayerFromId(source)
    if xPlayer then lastJobs[xPlayer.identifier] = nil end
end)
