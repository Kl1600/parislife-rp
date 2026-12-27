-- =====================================================================
-- ParislifeRP : argent de l'entreprise pour la barre du haut du HUD
-- Seul le grade « boss » du métier voit l'argent, les autres voient 0 €.
-- Le serveur décide tout seul (le client ne peut pas lire le compte d'une autre entreprise).
-- =====================================================================
local ESX = exports['es_extended']:getSharedObject()
-- ParislifeRP : seul le grade « boss » voit l'argent de l'entreprise
local function IsBoss(job)
    return job ~= nil and job.name ~= nil and job.name ~= 'unemployed' and job.grade_name == 'boss'
end

-- Optimisation (profiler) :
--  * le métier de chaque joueur est gardé en mémoire (événements ESX) au lieu d'appeler
--    ESX.GetPlayerFromId + getJob() à chaque demande ;
--  * l'argent d'une entreprise est gardé 20 s en cache (tous les patrons d'un même métier
--    partagent la même lecture).
local jobOf = {}          -- [src] = { name, grade_name }
local moneyCache = {}     -- [jobName] = { value, t }
local CACHE_MS = 20000

local function keepJob(src, job)
    src = tonumber(src); if not src then return end
    jobOf[src] = job and { name = job.name, grade_name = job.grade_name } or nil
end
AddEventHandler('esx:playerLoaded', function(src, xPlayer) if type(xPlayer) == 'table' then keepJob(src, xPlayer.job) end end)
AddEventHandler('esx:setJob', function(src, job) keepJob(src, job) end)
AddEventHandler('esx:playerLogout', function(src) src = tonumber(src); if src then jobOf[src] = nil end end)
AddEventHandler('playerDropped', function() jobOf[source] = nil end)

local function SocietyMoney(jobName)
    local c = moneyCache[jobName]
    if c and GetGameTimer() - c.t < CACHE_MS then return c.value end
    local p = promise.new()
    TriggerEvent('esx_addonaccount:getSharedAccount', 'society_' .. jobName, function(account)
        p:resolve(account and tonumber(account.money) or nil)
    end)
    SetTimeout(2000, function() if p.state == 0 then p:resolve(nil) end end)
    local money = Citizen.Await(p)
    if not money then
        -- secours : lecture directe en base
        local row = MySQL.scalar.await('SELECT money FROM addon_account_data WHERE account_name = ? AND (owner IS NULL OR owner = "") LIMIT 1', { 'society_' .. jobName })
        money = tonumber(row) or 0
    end
    moneyCache[jobName] = { value = money, t = GetGameTimer() }
    return money
end

ESX.RegisterServerCallback('prlf_hud:getSocietyMoney', function(source, cb)
    local job = jobOf[source]
    if not job then
        -- 1re demande après un restart : on lit une seule fois chez ESX
        local xPlayer = ESX.GetPlayerFromId(source)
        if not xPlayer then return cb(0) end
        keepJob(source, xPlayer.job)
        job = jobOf[source]
    end
    if not IsBoss(job) then return cb(0) end
    cb(SocietyMoney(job.name))
end)
