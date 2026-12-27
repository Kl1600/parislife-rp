local _ENV = PRLF_Core.Env("farm") -- environnement isolé du module (évite les conflits de variables)
if not PRLF_Core.IsEnabled("farm") then return end

-- =====================================================================
--  ParislifeRP : points de farm ajoutés en jeu
--
--  /farmpoint list <job>              liste les points modèles du métier (avec leur numéro)
--  /farmpoint add <job> <numéro>      ajoute à tes pieds une copie du point n° <numéro>
--                                     (même objet, même quantité, même prix, même type)
--  /farmpoint remove                  retire le point ajouté le plus proche (5 m max)
--  /farmpoint count <job>             nombre de points ajoutés pour ce métier (par point modèle)
--  /farmpoint show                    (admin) affiche/masque TOUS les points, sans la rotation
--  /farmpoint heading                 affiche (et copie) ton orientation, à coller dans
--                                     un point de config : Heading = 123.4,
--
--  Les points sont enregistrés en base (table prlf_farm_points) et rechargés au démarrage.
-- =====================================================================

local ESX = exports['es_extended']:getSharedObject()
local AdminCfg = Config.PointsAdmin or {}

local points = {} -- [id] = { id, job, template, x, y, z }

local function isAdmin(src)
    if src == 0 then return true end
    local xPlayer = ESX.GetPlayerFromId(src)
    local group = xPlayer and xPlayer.getGroup and xPlayer.getGroup()
    for _, g in ipairs(AdminCfg.Groups or { 'admin', 'superadmin' }) do
        if group == g then return true end
    end
    return false
end

local function reply(src, msg)
    if src == 0 then return print(msg:gsub('~%a~', '')) end
    PRLF_Core.NotifyPlayer(src, msg, 'Points de farm', 8000)
end

local function clonePoint(template)
    local copy = {}
    for k, v in pairs(template) do copy[k] = v end
    return copy
end

-- Ajoute le point dans Config.Jobs (indice 1000 + id, identique côté client)
local function applyPoint(p)
    local job = Config.Jobs[p.job]
    local template = job and job.Position and job.Position[p.template]
    if not template or template.dynamic then return false end
    local point = clonePoint(template)
    point.coords = vector3(p.x, p.y, p.z)
    point.dynamic = true
    point.dbId = p.id
    point.template = p.template
    if p.heading then point.Heading = p.heading end
    job.Position[1000 + p.id] = point
    return true
end

MySQL.ready(function()
    MySQL.query.await([[
        CREATE TABLE IF NOT EXISTS `prlf_farm_points` (
            `id`         INT          NOT NULL AUTO_INCREMENT,
            `job`        VARCHAR(50)  NOT NULL,
            `template`   INT          NOT NULL,
            `x`          FLOAT        NOT NULL,
            `y`          FLOAT        NOT NULL,
            `z`          FLOAT        NOT NULL,
            `created_by` VARCHAR(100) NULL,
            PRIMARY KEY (`id`)
        )
    ]])

    -- colonne heading (ajoutée après coup : orientation vers la table)
    local hasHeading = MySQL.scalar.await([[
        SELECT COUNT(*) FROM information_schema.COLUMNS
        WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'prlf_farm_points' AND COLUMN_NAME = 'heading'
    ]])
    if tonumber(hasHeading) == 0 then
        MySQL.query.await('ALTER TABLE `prlf_farm_points` ADD COLUMN `heading` FLOAT NULL AFTER `z`')
    end

    local rows = MySQL.query.await('SELECT `id`, `job`, `template`, `x`, `y`, `z`, `heading` FROM `prlf_farm_points`') or {}
    local loaded = 0
    for _, r in ipairs(rows) do
        local p = { id = r.id, job = r.job, template = r.template, x = r.x, y = r.y, z = r.z, heading = r.heading }
        if applyPoint(p) then
            points[p.id] = p
            loaded = loaded + 1
        end
    end
    print(('[PRLF_Core:farm] %d point(s) de farm ajouté(s) en jeu chargé(s)'):format(loaded))

    -- les joueurs déjà connectés reçoivent la liste dès que la base est lue
    local list = {}
    for _, p in pairs(points) do list[#list + 1] = p end
    TriggerClientEvent('prlf_farm:pointsSync', -1, list)
end)

-- À la connexion d'un joueur : on lui renvoie la liste (au cas où il l'a demandée trop tôt)
AddEventHandler('esx:playerLoaded', function(src)
    local list = {}
    for _, p in pairs(points) do list[#list + 1] = p end
    TriggerClientEvent('prlf_farm:pointsSync', src, list)
end)

lib.callback.register('prlf_farm:getPoints', function()
    local list = {}
    for _, p in pairs(points) do list[#list + 1] = p end
    return list
end)

-- ====== Commande ======
local TYPES = { havrest = 'Récolte', transform = 'Traitement', sell = 'Vente' }

RegisterCommand('farmpoint', function(src, args)
    if not isAdmin(src) then
        return reply(src, "~r~Vous n'avez pas la permission.")
    end

    local action = (args[1] or ''):lower()

    if action == 'list' then
        local jobName = args[2]
        local job = jobName and Config.Jobs[jobName]
        if not job then
            local names = {}
            for name in pairs(Config.Jobs) do names[#names + 1] = name end
            return reply(src, "Usage : ~b~/farmpoint list <job>~s~\nMétiers : " .. table.concat(names, ', '))
        end
        local lines = {}
        for index, p in pairs(job.Position or {}) do
            if not p.dynamic then
                lines[#lines + 1] = ('~b~%s~s~ : %s (%s)'):format(index, p.LabelBlips or '?', TYPES[p.type] or p.type)
            end
        end
        table.sort(lines)
        return reply(src, ("Points modèles de ~b~%s~s~ :\n"):format(jobName) .. table.concat(lines, '\n'))

    elseif action == 'add' then
        if src == 0 then return print('Commande à utiliser en jeu.') end
        local jobName, index = args[2], tonumber(args[3])
        local job = jobName and Config.Jobs[jobName]
        local template = job and index and job.Position and job.Position[index]
        if not template or template.dynamic then
            return reply(src, "Usage : ~b~/farmpoint add <job> <numéro>~s~\nVoir les numéros avec ~b~/farmpoint list <job>~s~.")
        end

        local ped = GetPlayerPed(src)
        local c = GetEntityCoords(ped)
        local h = math.floor(GetEntityHeading(ped) * 10 + 0.5) / 10 -- l'orientation actuelle sera celle du joueur au travail
        local xPlayer = ESX.GetPlayerFromId(src)
        local id = MySQL.insert.await(
            'INSERT INTO `prlf_farm_points` (`job`, `template`, `x`, `y`, `z`, `heading`, `created_by`) VALUES (?, ?, ?, ?, ?, ?, ?)',
            { jobName, index, c.x, c.y, c.z, h, xPlayer and xPlayer.identifier or nil })
        if not id then return reply(src, "~r~Erreur lors de l'enregistrement.") end

        local p = { id = id, job = jobName, template = index, x = c.x, y = c.y, z = c.z, heading = h }
        applyPoint(p)
        points[id] = p
        TriggerClientEvent('prlf_farm:pointAdded', -1, p)
        return reply(src, ("Point ajouté (~g~#%s~s~) : %s"):format(id, template.LabelBlips or ''))

    elseif action == 'remove' then
        if src == 0 then return print('Commande à utiliser en jeu.') end
        local c = GetEntityCoords(GetPlayerPed(src))
        local best, bestDist = nil, (AdminCfg.RemoveRange or 5.0)
        for _, p in pairs(points) do
            local d = #(c - vector3(p.x, p.y, p.z))
            if d <= bestDist then best, bestDist = p, d end
        end
        if not best then
            return reply(src, "~r~Aucun point ajouté à moins de " .. (AdminCfg.RemoveRange or 5.0) .. " m.\n~s~Les points de la config se modifient dans config/farm.lua.")
        end
        MySQL.update.await('DELETE FROM `prlf_farm_points` WHERE `id` = ?', { best.id })
        points[best.id] = nil
        local job = Config.Jobs[best.job]
        if job and job.Position then job.Position[1000 + best.id] = nil end
        TriggerClientEvent('prlf_farm:pointRemoved', -1, best.job, best.id)
        return reply(src, ("Point ~r~#%s~s~ retiré."):format(best.id))

    elseif action == 'heading' then
        if src == 0 then return print('Commande à utiliser en jeu.') end
        local ped = GetPlayerPed(src)
        local c = GetEntityCoords(ped)
        local h = math.floor(GetEntityHeading(ped) * 10 + 0.5) / 10
        local text = ('coords = vector3(%.3f, %.3f, %.3f),\nHeading = %.1f,'):format(c.x, c.y, c.z, h)
        TriggerClientEvent('prlf_farm:clipboard', src, text)
        return reply(src, ("Orientation : ~b~%.1f~s~ (copiée avec les coordonnées).\nColle-la dans le point de config."):format(h))

    elseif action == 'show' then
        if src == 0 then return print('Commande à utiliser en jeu.') end
        TriggerClientEvent('prlf_farm:showAll', src)
        return

    elseif action == 'count' then
        local jobName = args[2]
        local n, perField = 0, {}
        for _, p in pairs(points) do
            if not jobName or p.job == jobName then
                n = n + 1
                local key = p.job .. ' n°' .. p.template
                perField[key] = (perField[key] or 0) + 1
            end
        end
        local lines = {}
        for key, c in pairs(perField) do lines[#lines + 1] = ('%s : %s'):format(key, c) end
        table.sort(lines)
        return reply(src, ("%s point(s) ajouté(s)%s.%s"):format(n, jobName and (' pour ~b~' .. jobName .. '~s~') or '',
            #lines > 0 and ('\n' .. table.concat(lines, '\n')) or ''))
    end

    reply(src, "Commandes :\n~b~/farmpoint list <job>~s~\n~b~/farmpoint add <job> <numéro>~s~\n~b~/farmpoint remove~s~\n~b~/farmpoint count [job]~s~\n~b~/farmpoint heading~s~\n~b~/farmpoint show~s~")
end, false)
