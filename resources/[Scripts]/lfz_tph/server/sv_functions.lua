-- =====================================================================
--  ParislifeRP : nom dans la liste radio = [TAG] Prénom Nom RP
--  - /modifiernom COM      -> « [COM] Prénom Nom » (le joueur ne choisit que le tag)
--  - /modifiernom          -> enlève le tag (nom RP seul)
--  - le prénom / nom RP ne peut pas être modifié
--  - le tag est sauvegardé (déco / reco ET redémarrage du serveur)
--  Ce fichier est chargé AVANT le script chiffré (voir fxmanifest.lua).
-- =====================================================================
local CMD = (ac and ac.ChangeNameCommand) or 'modifiernom'
local TAG_MAX = 10           -- longueur max du tag (sans les crochets)
local handler = nil

local function licenseOf(src)
    for _, id in ipairs(GetPlayerIdentifiers(src)) do
        if id:sub(1, 8) == 'license:' then return id:sub(9) end
    end
end

-- prénom nom du personnage (ESX), sinon nom FiveM
local function rpName(src)
    local ok, ESX = pcall(function() return exports[(ac and ac.es_extended_name) or 'es_extended']:getSharedObject() end)
    local xP = ok and ESX and ESX.GetPlayerFromId(src)
    local n = xP and xP.getName and xP.getName()
    if type(n) == 'string' and n:gsub('%s', '') ~= '' then return n end
    return GetPlayerName(src) or ('ID ' .. src)
end

-- nettoie le tag : pas de crochets, pas d'espaces au bord, longueur limitée
local function cleanTag(txt)
    txt = tostring(txt or ''):gsub('[%[%]]', ''):gsub('^%s+', ''):gsub('%s+$', ''):gsub('%s+', ' ')
    if #txt > TAG_MAX then txt = txt:sub(1, TAG_MAX) end
    return txt
end

local function buildName(src, tag)
    local name = rpName(src)
    if tag ~= '' then name = ('[%s] %s'):format(tag, name) end
    return name
end

local function callWith(cb, src, fullName, ...)
    local args = {}
    for w in fullName:gmatch('%S+') do args[#args + 1] = w end
    return cb(src, args, CMD .. ' ' .. fullName, ...)
end

local _RegisterCommand = RegisterCommand
RegisterCommand = function(name, cb, restricted, ...)
    if name == CMD and type(cb) == 'function' then
        handler = cb
        return _RegisterCommand(name, function(source, args, raw, ...)
            if source <= 0 then return cb(source, args, raw, ...) end
            local tag = cleanTag(table.concat(args or {}, ' '))
            local lic = licenseOf(source)
            if lic then
                if tag ~= '' then SetResourceKvp('prlf_radiotag:' .. lic, tag)
                else DeleteResourceKvp('prlf_radiotag:' .. lic) end
            end
            return callWith(cb, source, buildName(source, tag), ...)
        end, restricted, ...)
    end
    return _RegisterCommand(name, cb, restricted, ...)
end

-- remet le tag sauvegardé quand le joueur arrive en jeu
local function restoreName(src)
    if not handler then return end
    local lic = licenseOf(src)
    local tag = lic and GetResourceKvpString('prlf_radiotag:' .. lic)
    if not tag or tag == '' then return end
    pcall(callWith, handler, src, buildName(src, tag))
end

-- dès que le joueur est chargé, puis 2 petites relances au cas où la radio
-- remettrait le nom par défaut juste après
RegisterNetEvent('esx:playerLoaded', function(src)
    src = tonumber(src) or source
    for _, delay in ipairs({ 0, 300, 1200 }) do
        SetTimeout(delay, function() if GetPlayerName(src) then restoreName(src) end end)
    end
end)

-- après un redémarrage de la ressource : on remet le tag des joueurs déjà connectés
CreateThread(function()
    Wait(1000)
    for _, id in ipairs(GetPlayers()) do restoreName(tonumber(id)) end
end)

-- =====================================================================
--  ParislifeRP : les patrons (grade « boss » du métier OU du job2) ont leur nom en rouge
--  On envoie à tout le monde la liste des ID serveur des joueurs au grade boss.
-- =====================================================================
local BOSS_GRADES = { boss = true }
local lastBossList = ''
-- Optimisation (profiler) : plus aucun appel à l'export ESX en boucle.
-- La liste est tenue à jour avec les événements ESX (le job arrive directement dedans).
local isBoss1, isBoss2 = {}, {}
local pending = false

local function gradeIsBoss(job) return job and BOSS_GRADES[job.grade_name] == true or false end

local function buildIds()
    local ids = {}
    for src in pairs(isBoss1) do ids[#ids + 1] = src end
    for src in pairs(isBoss2) do if not isBoss1[src] then ids[#ids + 1] = src end end
    table.sort(ids)
    return ids
end

-- envoi groupé (anti-spam) : plusieurs changements en 1 s = 1 seul envoi
local function sendBossList(force)
    if pending and not force then return end
    pending = true
    SetTimeout(force and 0 or 1000, function()
        pending = false
        local ids = buildIds()
        local key = table.concat(ids, ',')
        if force or key ~= lastBossList then
            lastBossList = key
            TriggerClientEvent('prlf_radio:bossList', -1, ids)
        end
    end)
end

local function setBoss(t, src, job)
    src = tonumber(src); if not src then return end
    local v = gradeIsBoss(job)
    if (t[src] == true) ~= v then
        t[src] = v or nil
        sendBossList()
    end
end

AddEventHandler('esx:setJob', function(src, job) setBoss(isBoss1, src, job) end)
AddEventHandler('esx:setJob2', function(src, job2) setBoss(isBoss2, src, job2) end)
AddEventHandler('esx:playerLoaded', function(src, xPlayer)
    src = tonumber(src); if not src then return end
    if type(xPlayer) == 'table' then
        setBoss(isBoss1, src, xPlayer.job)
        setBoss(isBoss2, src, xPlayer.job2)
    end
    -- le joueur qui arrive reçoit la liste actuelle
    SetTimeout(1500, function()
        if GetPlayerName(src) then TriggerClientEvent('prlf_radio:bossList', src, buildIds()) end
    end)
end)
AddEventHandler('playerDropped', function()
    local src = source
    if isBoss1[src] or isBoss2[src] then
        isBoss1[src], isBoss2[src] = nil, nil
        sendBossList()
    end
end)

-- au démarrage / restart de la ressource : 1 seul scan, étalé (1 joueur par frame)
CreateThread(function()
    Wait(3000)
    local ok, ESX = pcall(function() return exports[(ac and ac.es_extended_name) or 'es_extended']:getSharedObject() end)
    if ok and ESX then
        for _, id in ipairs(GetPlayers()) do
            local xP = ESX.GetPlayerFromId(tonumber(id))
            if xP then
                local src = tonumber(id)
                isBoss1[src] = gradeIsBoss(xP.job) or nil
                isBoss2[src] = gradeIsBoss(xP.job2) or nil
            end
            Wait(0)
        end
    end
    sendBossList(true)
end)
