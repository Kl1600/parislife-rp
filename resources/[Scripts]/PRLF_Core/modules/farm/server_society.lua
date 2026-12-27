local _ENV = PRLF_Core.Env("farm") -- environnement isolé du module (évite les conflits de variables)
if not PRLF_Core.IsEnabled("farm") then return end

-- =====================================================================
--  ParislifeRP : compte de la société (menu F6)
--  - Le solde est seulement affiché (dépôts / retraits via le LB Phone).
--  - Le graphique revenus / dépenses est construit en relevant le solde
--    du compte à intervalle régulier (factures, LB Phone, ventes... tout est compté).
-- =====================================================================

local ESX = exports['es_extended']:getSharedObject()
local SocietyCfg = Config.Society or {}

-- Compte de société d'un métier (ex. society_tabac)
function GetFarmSociety(jobName)
    local jobConfig = Config.Jobs[jobName]
    return (jobConfig and jobConfig.Society) or ('society_' .. ((jobConfig and jobConfig.BillingName) or jobName))
end

local function isBoss(xPlayer)
    local gradeName = xPlayer.job and xPlayer.job.grade_name
    for _, name in ipairs(SocietyCfg.BossGrades or { 'boss' }) do
        if gradeName == name then return true end
    end
    return false
end

local function getFarmPlayer(src)
    local xPlayer = ESX.GetPlayerFromId(src)
    if not xPlayer or not xPlayer.job then return end
    local jobConfig = Config.Jobs[xPlayer.job.name]
    if not jobConfig then return end
    return xPlayer, jobConfig
end

local function getBalance(society)
    local p, done = promise.new(), false
    TriggerEvent('esx_addonaccount:getSharedAccount', society, function(account)
        if done then return end
        done = true
        p:resolve(account and math.floor(account.money or 0) or false)
    end)
    SetTimeout(3000, function()
        if done then return end
        done = true
        p:resolve(false)
    end)
    return Citizen.Await(p) or nil
end

-- ====== Historique (graphique) ======
MySQL.ready(function()
    MySQL.query.await([[
        CREATE TABLE IF NOT EXISTS `prlf_farm_society` (
            `society` VARCHAR(60) NOT NULL,
            `day`     DATE        NOT NULL,
            `income`  INT         NOT NULL DEFAULT 0,
            `expense` INT         NOT NULL DEFAULT 0,
            `balance` INT         NOT NULL DEFAULT 0,
            PRIMARY KEY (`society`, `day`)
        )
    ]])
    MySQL.update('DELETE FROM `prlf_farm_society` WHERE `day` < (CURDATE() - INTERVAL ? DAY)', { SocietyCfg.HistoryDays or 56 })
end)

local lastBalance = {}

-- Relève le solde d'une société et enregistre la différence depuis le dernier relevé
local function trackSociety(society)
    local money = getBalance(society)
    if not money then return nil end

    local last = lastBalance[society]
    lastBalance[society] = money
    if last == nil or last == money then return money end

    local delta = money - last
    MySQL.insert([[
        INSERT INTO `prlf_farm_society` (`society`, `day`, `income`, `expense`, `balance`)
        VALUES (?, CURDATE(), ?, ?, ?)
        ON DUPLICATE KEY UPDATE `income` = `income` + VALUES(`income`),
                                `expense` = `expense` + VALUES(`expense`),
                                `balance` = VALUES(`balance`)
    ]], { society, delta > 0 and delta or 0, delta < 0 and -delta or 0, money })
    return money
end

CreateThread(function()
    Wait(10000) -- laisse esx_addonaccount charger les comptes
    while true do
        local done = {}
        for jobName in pairs(Config.Jobs) do
            local society = GetFarmSociety(jobName)
            if not done[society] then
                done[society] = true
                trackSociety(society)
            end
        end
        Wait(math.max(1, SocietyCfg.PollMinutes or 2) * 60000)
    end
end)

-- ====== Callbacks ======
lib.callback.register('prlf_farm:getSociety', function(src)
    local xPlayer, jobConfig = getFarmPlayer(src)
    if not xPlayer then return nil end

    local boss = isBoss(xPlayer)
    local society = GetFarmSociety(xPlayer.job.name)
    local data = { boss = boss, society = society }

    if boss or SocietyCfg.ShowBalanceToAll then
        data.balance = trackSociety(society) -- relevé à jour à l'ouverture
        data.history = MySQL.query.await([[
            SELECT DATE_FORMAT(`day`, '%Y-%m-%d') AS `day`, `income`, `expense`
            FROM `prlf_farm_society`
            WHERE `society` = ? AND `day` >= (CURDATE() - INTERVAL ? DAY)
            ORDER BY `day` ASC
        ]], { society, SocietyCfg.HistoryDays or 56 }) or {}
    end

    return data
end)


-- ====== Noms RP des joueurs proches (onglet Facturation) ======
-- Ne renvoie que les joueurs réellement proches de celui qui demande.
lib.callback.register('prlf_farm:getNames', function(src, ids)
    local names = {}
    if type(ids) ~= 'table' or not getFarmPlayer(src) then return names end

    local myPed = GetPlayerPed(src)
    if not myPed or myPed == 0 then return names end
    local myCoords = GetEntityCoords(myPed)

    for i = 1, math.min(#ids, 32) do
        local id = tonumber(ids[i])
        local xTarget = id and ESX.GetPlayerFromId(id)
        local ped = xTarget and GetPlayerPed(id)
        if ped and ped ~= 0 and #(GetEntityCoords(ped) - myCoords) <= 15.0 then
            names[tostring(id)] = xTarget.getName()
        end
    end
    return names
end)
