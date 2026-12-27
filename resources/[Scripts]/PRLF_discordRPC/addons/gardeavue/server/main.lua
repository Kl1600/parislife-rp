-- =====================================================================
--  GARDE À VUE (serveur)
--  Le client n'envoie plus de coordonnées : il envoie le poste + le numéro
--  de cellule, et le serveur retrouve la position dans la config.
-- =====================================================================

local function IsCop(xPlayer)
    if not xPlayer then return false end
    for _, job in pairs(GAV.JobAllowed) do
        if xPlayer.job.name == job then
            return true
        end
    end
    return false
end

local function Dist(a, b)
    return #(vector3(a.x, a.y, a.z) - vector3(b.x, b.y, b.z))
end

-- Retrouve la cellule (poste, index, label) qui correspond à une position
local function FindCell(x, y, z, onlyStation)
    local pos = vector3(tonumber(x) or 0.0, tonumber(y) or 0.0, tonumber(z) or 0.0)
    for key, station in pairs(GAV.GardeVuePosition) do
        if not onlyStation or onlyStation == key then
            for i, cell in ipairs(station.GardeVue) do
                if Dist(pos, cell.position) < 1.0 then
                    return key, i, cell.label
                end
            end
        end
    end
    return nil
end

-- Le policier doit être au poste pour ouvrir / utiliser le menu
local function GetStationNear(source, wanted)
    local coords = GetEntityCoords(GetPlayerPed(source))
    local station = GAV.GardeVuePosition[wanted]
    if station and #(coords - vector3(station.position.x, station.position.y, station.position.z)) <= 25.0 then
        return wanted, station
    end
    return nil
end

-- =====================================================================
--  ParislifeRP : nettoyage des gardes à vue fantômes
--  * lignes sans identifiant, temps écoulé, personnage supprimé (wype) : effacées
--  * détenu absent depuis plus de GAV.OfflineExpireHours heures : effacée
--  * une cellule n'est « occupée » que si son détenu est connecté
-- =====================================================================
local OFFLINE_EXPIRE_HOURS = (GAV and GAV.OfflineExpireHours) or 48

local function CleanGhosts()
    MySQL.query("DELETE FROM gardevue WHERE steam IS NULL OR steam = '' OR time IS NULL OR time <= 0")
    -- personnages qui n'existent plus (wype, suppression)
    MySQL.query("DELETE g FROM gardevue g LEFT JOIN users u ON u.identifier = g.steam WHERE u.identifier IS NULL")
    -- détenus partis depuis trop longtemps
    MySQL.query(("DELETE FROM gardevue WHERE last_update < (NOW() - INTERVAL %d HOUR)"):format(OFFLINE_EXPIRE_HOURS))
end

MySQL.ready(function() CreateThread(function()
    -- colonne de date de dernière mise à jour (ajoutée une seule fois)
    local col = MySQL.scalar.await([[
        SELECT COUNT(*) FROM information_schema.COLUMNS
        WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'gardevue' AND COLUMN_NAME = 'last_update'
    ]])
    if tonumber(col) == 0 then
        MySQL.query.await("ALTER TABLE gardevue ADD COLUMN last_update TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP")
        print('^2[GAV]^7 colonne last_update ajoutée à la table gardevue')
    end
    local before = MySQL.scalar.await("SELECT COUNT(*) FROM gardevue") or 0
    CleanGhosts()
    Wait(1000)
    local after = MySQL.scalar.await("SELECT COUNT(*) FROM gardevue") or 0
    print(('^2[GAV]^7 nettoyage : %d garde(s) à vue fantôme(s) supprimée(s), %d en cours'):format(before - after, after))
    -- puis toutes les 30 minutes
    while true do
        Wait(30 * 60 * 1000)
        CleanGhosts()
    end
end) end)

-- wype d'un joueur (wolf-admin) : sa garde à vue disparaît aussi
AddEventHandler('prlf_wype:playerWiped', function(identifier)
    if type(identifier) == 'string' and identifier ~= '' then
        MySQL.query('DELETE FROM gardevue WHERE steam = ?', { identifier })
    end
end)

-- commande console : vider toutes les gardes à vue (ex. après un wype général)
RegisterCommand('gav_reset', function(source)
    if source ~= 0 then return end
    MySQL.query('DELETE FROM gardevue', {}, function()
        print('^2[GAV]^7 toutes les gardes à vue ont été supprimées')
    end)
end, true)

local function GetAllDetentions()
    local rows = MySQL.query.await([[
        SELECT g.steam, g.posx, g.posy, g.posz, g.time, u.firstname, u.lastname
        FROM gardevue g LEFT JOIN users u ON u.identifier = g.steam
    ]]) or {}
    return rows
end

-- Données envoyées au menu : personnes proches, cellules, détenus du poste
local function BuildMenuData(source, stationKey, serverIds)
    local station = GAV.GardeVuePosition[stationKey]
    local sourceCoords = GetEntityCoords(GetPlayerPed(source))
    local rows = GetAllDetentions()

    local detainedIds = {}
    local occupied = {}
    local detainees = {}

    for _, row in ipairs(rows) do
        -- ligne sans identifiant (ancienne entrée invalide) : ignorée
        local ident = row.steam
        if ident ~= nil and ident ~= '' then
            detainedIds[ident] = true
            local key, idx, label = FindCell(row.posx, row.posy, row.posz, stationKey)
            if key then
                local xTarget = ESX.GetPlayerFromIdentifier(ident)
                if xTarget then occupied[idx] = true end -- ParislifeRP : détenu déconnecté = cellule libre
                local name = xTarget and xTarget.getName()
                    or ((row.firstname or row.lastname) and ((row.firstname or '') .. ' ' .. (row.lastname or '')))
                    or 'Inconnu'
                detainees[#detainees + 1] = {
                    key = ident,
                    id = xTarget and xTarget.source or nil,
                    name = xTarget and name or (name .. ' (déconnecté)'),
                    cell = label,
                    time = tonumber(row.time) or 0,
                }
            end
        end
    end
    table.sort(detainees, function(a, b) return a.time < b.time end)

    local players = {}
    if type(serverIds) == 'table' then
        for _, targetId in ipairs(serverIds) do
            targetId = tonumber(targetId)
            if targetId and targetId ~= source then
                local targetPed = GetPlayerPed(targetId)
                if targetPed and targetPed > 0 and #(sourceCoords - GetEntityCoords(targetPed)) <= GAV.TargetDistance then
                    local xTarget = ESX.GetPlayerFromId(targetId)
                    if xTarget and not detainedIds[xTarget.identifier] then
                        players[#players + 1] = { id = targetId, name = xTarget.getName() }
                    end
                end
            end
        end
    end

    local cells = {}
    for i, cell in ipairs(station.GardeVue) do
        cells[#cells + 1] = { index = i, label = cell.label, occupied = occupied[i] == true }
    end

    return {
        station = stationKey,
        stationLabel = (GAV.StationLabels and GAV.StationLabels[stationKey]) or stationKey,
        players = players,
        cells = cells,
        detainees = detainees,
        max = GAV.MaxMinuteGardeAvue,
        presets = GAV.Presets or {},
        defaultTime = GAV.DefaultMinutes or 10,
    }
end

-- ---------------------------------------------------------------------
--  Ouverture / actualisation du menu
-- ---------------------------------------------------------------------
ESX.RegisterServerCallback('PRLF_GAV:getMenuData', function(source, cb, stationKey, serverIds)
    local xPlayer = ESX.GetPlayerFromId(source)
    if not IsCop(xPlayer) or not GetStationNear(source, stationKey) then return cb(nil) end
    cb(BuildMenuData(source, stationKey, serverIds))
end)

-- ---------------------------------------------------------------------
--  Placer en garde à vue
-- ---------------------------------------------------------------------
ESX.RegisterServerCallback('PRLF_GAV:place', function(source, cb, stationKey, targetId, cellIndex, time, serverIds)
    local xPlayer = ESX.GetPlayerFromId(source)
    if not xPlayer then return cb({ error = 'Erreur.' }) end

    if not IsCop(xPlayer) then
        print(("[Anti-Cheat] Le joueur %s a tenté de mettre qqn en GAV sans avoir le métier."):format(xPlayer.identifier))
        Discord.sendLog(Config.Webhooks.Gardeavue, "Anti-Cheat - Garde à vue", ("**Joueur:** %s\n**Identifier:** %s\n**Action:** A tenté de mettre en GAV sans avoir le métier policier."):format(xPlayer.getName(), xPlayer.identifier), 16711680)
        return cb({ error = 'Accès refusé.' })
    end

    local key, station = GetStationNear(source, stationKey)
    if not key then return cb({ error = 'Vous devez être au poste.' }) end

    local refresh = function(err) cb({ error = err, data = BuildMenuData(source, key, serverIds) }) end

    targetId = tonumber(targetId)
    time = math.floor(tonumber(time) or 0)
    if time <= 0 or time > GAV.MaxMinuteGardeAvue then return refresh('Durée invalide.') end

    local cell = station.GardeVue[tonumber(cellIndex) or 0]
    if not cell then return refresh('Cellule invalide.') end

    local xTarget = targetId and ESX.GetPlayerFromId(targetId)
    if not xTarget or targetId == source then return refresh('Cible introuvable.') end

    local targetPed = GetPlayerPed(targetId)
    if #(GetEntityCoords(GetPlayerPed(source)) - GetEntityCoords(targetPed)) > GAV.TargetDistance then
        return refresh('La cible est trop loin.')
    end

    for _, row in ipairs(GetAllDetentions()) do
        if row.steam == xTarget.identifier then return refresh('Cette personne est déjà en garde à vue.') end
        if row.steam and ESX.GetPlayerFromIdentifier(row.steam)
            and Dist({ x = tonumber(row.posx) or 0.0, y = tonumber(row.posy) or 0.0, z = tonumber(row.posz) or 0.0 }, cell.position) < 1.0 then
            return refresh(cell.label .. ' est déjà occupée.')
        end
    end

    local p = cell.position
    MySQL.insert.await('REPLACE INTO gardevue (steam, posx, posy, posz, time) VALUES (?, ?, ?, ?, ?)', {
        xTarget.identifier, p.x, p.y, p.z, time
    })

    TriggerClientEvent('SetGardeVue', targetId, p.x, p.y, p.z, time, cell.label)
    Discord.sendLog(Config.Webhooks.Gardeavue, "Garde à vue - Début", ("**Policier:** %s (%s)\n**Cible:** %s (%s)\n**Cellule:** %s\n**Temps:** %s minutes"):format(xPlayer.getName(), xPlayer.identifier, xTarget.getName(), xTarget.identifier, cell.label, time), 3447003)

    cb({ ok = true, name = xTarget.getName(), cell = cell.label, time = time })
end)

-- ---------------------------------------------------------------------
--  Libérer (fonctionne aussi pour un détenu déconnecté)
-- ---------------------------------------------------------------------
ESX.RegisterServerCallback('PRLF_GAV:release', function(source, cb, stationKey, identifier, serverIds)
    local xPlayer = ESX.GetPlayerFromId(source)
    if not IsCop(xPlayer) then return cb({ error = 'Accès refusé.' }) end

    local key = GetStationNear(source, stationKey)
    if not key then return cb({ error = 'Vous devez être au poste.' }) end
    if type(identifier) ~= 'string' or identifier == '' then return cb({ error = 'Cible invalide.' }) end

    local row = MySQL.single.await('SELECT g.steam, u.firstname, u.lastname FROM gardevue g LEFT JOIN users u ON u.identifier = g.steam WHERE g.steam = ?', { identifier })
    if not row then return cb({ error = "Cette personne n'est plus en garde à vue.", data = BuildMenuData(source, key, serverIds) }) end

    MySQL.query.await('DELETE FROM gardevue WHERE steam = ?', { identifier })

    local xTarget = ESX.GetPlayerFromIdentifier(identifier)
    if xTarget then TriggerClientEvent('StopGardeVueClient', xTarget.source) end

    local targetName = xTarget and xTarget.getName() or (((row.firstname or '') .. ' ' .. (row.lastname or '')):gsub('^%s+', ''))
    Discord.sendLog(Config.Webhooks.Gardeavue, "Garde à vue - Fin", ("**Policier:** %s (%s)\n**Cible:** %s (%s)\n**Action:** A retiré la garde à vue de la cible."):format(xPlayer.getName(), xPlayer.identifier, targetName, identifier), 16711680)

    cb({ ok = true, data = BuildMenuData(source, key, serverIds) })
end)

-- ---------------------------------------------------------------------
--  Décompte (1 minute) + reprise à la connexion
-- ---------------------------------------------------------------------
local timeCooldowns = {}

RegisterNetEvent('SetGardeVueTime', function()
    local source = source
    local xPlayer = ESX.GetPlayerFromId(source)
    if not xPlayer then return end

    local currentTime = os.time()
    if timeCooldowns[source] and (currentTime - timeCooldowns[source]) < 58 then
        return
    end
    timeCooldowns[source] = currentTime

    MySQL.single('SELECT time FROM gardevue WHERE steam = ?', { xPlayer.identifier }, function(result)
        if result and result.time then
            local newTime = result.time - 1

            if newTime <= 0 then
                MySQL.query('DELETE FROM gardevue WHERE steam = ?', { xPlayer.identifier })
                timeCooldowns[source] = nil
                Discord.sendLog(Config.Webhooks.Gardeavue, "Garde à vue - Fin Automatique", ("**Cible:** %s (%s)\n**Action:** La garde à vue est terminée (temps écoulé)."):format(xPlayer.getName(), xPlayer.identifier), 16711680)
            else
                MySQL.update('UPDATE gardevue SET time = ? WHERE steam = ?', { newTime, xPlayer.identifier })
            end
        end
    end)
end)

RegisterNetEvent('GetGardeVue', function()
    local source = source
    local xPlayer = ESX.GetPlayerFromId(source)
    if not xPlayer then return end

    MySQL.single('SELECT posx, posy, posz, time FROM gardevue WHERE steam = ?', { xPlayer.identifier }, function(result)
        if result then
            local _, _, label = FindCell(result.posx, result.posy, result.posz)
            TriggerClientEvent('SetGardeVue', source, tonumber(result.posx), tonumber(result.posy), tonumber(result.posz), tonumber(result.time), label)
        end
    end)
end)

AddEventHandler('playerDropped', function()
    local source = source
    if timeCooldowns[source] then
        timeCooldowns[source] = nil
    end
end)
