local _ENV = PRLF_Core.Env("farm") -- environnement isolé du module (évite les conflits de variables)
if not PRLF_Core.IsEnabled("farm") then return end

-- =====================================================================
--  ParislifeRP : onglet « Employés » du menu F6
--  Ce que chaque employé a rapporté à la société, en € :
--    - ventes aux points de vente du farm (part versée à la société)
--    - factures payées par les clients (envoyées par cet employé)
-- =====================================================================

local ESX = exports['es_extended']:getSharedObject()
local SocietyCfg = Config.Society or {}

local function isBoss(xPlayer)
    local gradeName = xPlayer.job and xPlayer.job.grade_name
    for _, name in ipairs(SocietyCfg.BossGrades or { 'boss' }) do
        if gradeName == name then return true end
    end
    return false
end

MySQL.ready(function()
    MySQL.query.await([[
        CREATE TABLE IF NOT EXISTS `prlf_farm_employee_stats` (
            `society`    VARCHAR(60)  NOT NULL,
            `identifier` VARCHAR(80)  NOT NULL,
            `day`        DATE         NOT NULL,
            `name`       VARCHAR(100) NOT NULL DEFAULT '',
            `sales`      INT          NOT NULL DEFAULT 0,
            `bills`      INT          NOT NULL DEFAULT 0,
            PRIMARY KEY (`society`, `identifier`, `day`)
        )
    ]])
    MySQL.update('DELETE FROM `prlf_farm_employee_stats` WHERE `day` < (CURDATE() - INTERVAL ? DAY)', { SocietyCfg.HistoryDays or 56 })
end)

-- Ajoute un montant aux stats d'un employé pour aujourd'hui
-- kind = 'sales' ou 'bills'
local function addEarning(society, identifier, name, kind, amount)
    amount = math.floor(tonumber(amount) or 0)
    if amount <= 0 or not society or not identifier then return end
    local sales = kind == 'sales' and amount or 0
    local bills = kind == 'bills' and amount or 0
    MySQL.insert([[
        INSERT INTO `prlf_farm_employee_stats` (`society`, `identifier`, `day`, `name`, `sales`, `bills`)
        VALUES (?, ?, CURDATE(), ?, ?, ?)
        ON DUPLICATE KEY UPDATE `sales` = `sales` + VALUES(`sales`),
                                `bills` = `bills` + VALUES(`bills`),
                                `name`  = IF(VALUES(`name`) = '', `name`, VALUES(`name`))
    ]], { society, identifier, name or '', sales, bills })
end

-- Appelé par server_action.lua à chaque vente
function RecordFarmEarning(xPlayer, kind, amount)
    if not xPlayer or not xPlayer.job or not Config.Jobs[xPlayer.job.name] then return end
    addEarning(GetFarmSociety(xPlayer.job.name), xPlayer.identifier, xPlayer.getName(), kind, amount)
end

-- Facture payée (module bank) : on la compte pour l'employé qui l'a envoyée,
-- si elle était adressée au compte d'une société de farm
local farmSocieties = {}
CreateThread(function()
    for jobName in pairs(Config.Jobs) do farmSocieties[GetFarmSociety(jobName)] = true end
end)

AddEventHandler('prlf_farm:billPaid', function(society, senderIdentifier, amount)
    if not farmSocieties[society] or not senderIdentifier then return end
    local xSender = ESX.GetPlayerFromIdentifier(senderIdentifier)
    addEarning(society, senderIdentifier, xSender and xSender.getName() or '', 'bills', amount)
end)

-- ====== Callback : liste des employés ======
local PERIODS = { today = 0, week = 6, month = 29 }

lib.callback.register('prlf_farm:getEmployees', function(src, period)
    local xPlayer = ESX.GetPlayerFromId(src)
    if not xPlayer or not xPlayer.job or not Config.Jobs[xPlayer.job.name] then return nil end
    if not (isBoss(xPlayer) or SocietyCfg.ShowEmployeesToAll) then return nil end

    local jobName = xPlayer.job.name
    local society = GetFarmSociety(jobName)
    local days = PERIODS[period] or (SocietyCfg.HistoryDays or 56)

    -- Employés actuels (table users d'ESX) + libellé de leur grade
    local staff = MySQL.query.await([[
        SELECT u.`identifier`, u.`firstname`, u.`lastname`, u.`job_grade`, g.`label` AS `grade_label`
        FROM `users` u
        LEFT JOIN `job_grades` g ON g.`job_name` = u.`job` AND g.`grade` = u.`job_grade`
        WHERE u.`job` = ?
    ]], { jobName }) or {}

    -- Gains sur la période
    local stats = MySQL.query.await([[
        SELECT `identifier`, MAX(`name`) AS `name`, SUM(`sales`) AS `sales`, SUM(`bills`) AS `bills`
        FROM `prlf_farm_employee_stats`
        WHERE `society` = ? AND `day` >= (CURDATE() - INTERVAL ? DAY)
        GROUP BY `identifier`
    ]], { society, days }) or {}

    local byId, list = {}, {}
    for _, s in ipairs(stats) do byId[s.identifier] = s end

    local function online(identifier)
        local x = ESX.GetPlayerFromIdentifier(identifier)
        if not (x and x.job and x.job.name == jobName) then return false, false end
        return true, (IsFarmOnDuty and IsFarmOnDuty(x.source, jobName)) or false
    end

    for _, u in ipairs(staff) do
        local s = byId[u.identifier]
        byId[u.identifier] = nil
        local isOnline, isOnDuty = online(u.identifier)
        local sales = s and math.floor(tonumber(s.sales) or 0) or 0
        local bills = s and math.floor(tonumber(s.bills) or 0) or 0
        list[#list + 1] = {
            name = ((u.firstname or '') .. ' ' .. (u.lastname or '')):gsub('^%s+', ''):gsub('%s+$', ''),
            grade = u.grade_label or ('Grade ' .. tostring(u.job_grade)),
            gradeLevel = tonumber(u.job_grade) or 0,
            sales = sales,
            bills = bills,
            total = sales + bills,
            online = isOnline,
            duty = isOnDuty,
        }
    end

    -- Anciens employés qui ont encore des gains sur la période
    for identifier, s in pairs(byId) do
        local sales = math.floor(tonumber(s.sales) or 0)
        local bills = math.floor(tonumber(s.bills) or 0)
        list[#list + 1] = {
            name = (s.name ~= '' and s.name) or 'Inconnu',
            grade = 'Ancien employé',
            gradeLevel = -1,
            former = true,
            sales = sales,
            bills = bills,
            total = sales + bills,
            online = false,
        }
    end

    table.sort(list, function(a, b)
        if a.total ~= b.total then return a.total > b.total end
        return a.gradeLevel > b.gradeLevel
    end)

    return { period = period, list = list }
end)
