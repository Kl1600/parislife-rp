local _ENV = PRLF_Core.Env("parrainage") -- environnement isolé du module (évite les conflits de variables)
if not PRLF_Core.IsEnabled("parrainage") then return end

-- =====================================================================
--  PRLF_Core : parrainage
--  - code parrain = ID boutique (F3) du parrain
--  - récompense au parrain quand le filleul atteint X h de jeu (temps du module « retour »)
--  - commission : X % des GoldCoins dépensés par le filleul dans la boutique, reversés au parrain
-- =====================================================================
local Config = ConfigParrainage
local T = Config.Texts
local ESX = exports['es_extended']:getSharedObject()

MySQL.ready(function()
    MySQL.query.await([[
        CREATE TABLE IF NOT EXISTS `prlf_parrainage` (
            `filleul`      VARCHAR(60) NOT NULL,
            `parrain`      VARCHAR(60) NOT NULL,
            `created_at`   INT         NOT NULL DEFAULT 0,
            `rewarded`     TINYINT     NOT NULL DEFAULT 0,
            `reward_paid`  TINYINT     NOT NULL DEFAULT 0,
            `coins_total`  INT         NOT NULL DEFAULT 0,
            PRIMARY KEY (`filleul`),
            KEY `parrain` (`parrain`)
        ) DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci
    ]])
end)

local function money(n)
    return (tostring(math.floor(n)):reverse():gsub('(%d%d%d)', '%1 '):reverse():gsub('^ ', '')) .. ' €'
end

local function notify(src, msg, title)
    PRLF_Core.NotifyPlayer(src, msg, title or 'Parrainage', 10000)
end

-- partie « licence » d'un identifiant (deux personnages d'un même compte = même licence)
local function licenseOf(identifier)
    return tostring(identifier or ''):match('([%x]+)$')
end

local function playMinutes(identifier)
    return MySQL.scalar.await('SELECT `play_min` FROM `prlf_player_activity` WHERE `identifier` = ?', { identifier }) or 0
end

local function rpName(identifier)
    local r = MySQL.single.await('SELECT `firstname`, `lastname` FROM `users` WHERE `identifier` = ?', { identifier })
    local n = r and ((r.firstname or '') .. ' ' .. (r.lastname or '')):gsub('^%s+', ''):gsub('%s+$', '')
    return (n and n ~= '') and n or 'ton filleul'
end

-- ---------------------------------------------------------------- liaison filleul → parrain
local function link(src, identifier, code, late)
    code = tonumber(tostring(code or ''):match('%d+'))
    if not code then return false end
    if MySQL.scalar.await('SELECT 1 FROM `prlf_parrainage` WHERE `filleul` = ?', { identifier }) then
        notify(src, T.already) return false
    end
    if late and playMinutes(identifier) > Config.LateLinkMaxHours * 60 then
        notify(src, T.tooLate:format(Config.LateLinkMaxHours)) return false
    end
    local parrain = MySQL.scalar.await('SELECT `citizenID` FROM `boutique` WHERE `boutique_code` = ?', { code })
    if not parrain then notify(src, T.badCode) return false end
    if parrain == identifier or licenseOf(parrain) == licenseOf(identifier) then
        notify(src, T.selfCode) return false
    end
    MySQL.insert.await('INSERT IGNORE INTO `prlf_parrainage` (`filleul`, `parrain`, `created_at`) VALUES (?, ?, ?)',
        { identifier, parrain, os.time() })

    notify(src, T.linked:format(rpName(parrain), Config.RewardHours))
    local xParrain = ESX.GetPlayerFromIdentifier(parrain)
    if xParrain then
        notify(xParrain.source, T.linkedParrain:format(rpName(identifier), money(Config.RewardMoney), Config.RewardHours, Config.CommissionPercent))
    end
    print(('[PRLF_Core:parrainage] %s parrainé par %s (code %s)'):format(identifier, parrain, code))
    return true
end

-- case « Parrain » de la création de personnage (PRLF_creator)
AddEventHandler('prlf:characterCreatedServer', function(src, identifier, parrainCode)
    if parrainCode and tostring(parrainCode) ~= '' then
        CreateThread(function() link(src, identifier, parrainCode, false) end)
    end
end)

-- rattrapage : /parrain <code> pendant les premières heures de jeu
RegisterCommand('parrain', function(src, args)
    if src == 0 then return end
    local x = ESX.GetPlayerFromId(src)
    if not x then return end
    if not args[1] then return notify(src, "Utilisation : ~b~/parrain <ID boutique de ton parrain>") end
    link(src, x.identifier, args[1], true)
end, false)

-- /parrainage : mon code et mes filleuls
RegisterCommand('parrainage', function(src)
    if src == 0 then return end
    local x = ESX.GetPlayerFromId(src)
    if not x then return end
    local code = MySQL.scalar.await('SELECT `boutique_code` FROM `boutique` WHERE `citizenID` = ?', { x.identifier }) or '?'
    local rows = MySQL.query.await([[SELECT p.`rewarded`, p.`coins_total`, COALESCE(a.`play_min`, 0) AS play_min
        FROM `prlf_parrainage` p LEFT JOIN `prlf_player_activity` a ON a.`identifier` COLLATE utf8mb4_unicode_ci = p.`filleul` COLLATE utf8mb4_unicode_ci
        WHERE p.`parrain` = ?]], { x.identifier }) or {}
    local done, coins, pending = 0, 0, 0
    for _, r in ipairs(rows) do
        if r.rewarded == 1 then done = done + 1 else pending = pending + 1 end
        coins = coins + (r.coins_total or 0)
    end
    notify(src, ("Ton code parrain : ~b~%s~s~ (ton ID boutique)\nFilleuls : ~b~%d~s~ · %d à %d h · %d en cours\nGoldCoins gagnés : ~y~%d")
        :format(code, #rows, done, Config.RewardHours, pending, coins), 'Mon parrainage')
end, false)

-- ---------------------------------------------------------------- récompense des 10 h
local function payPending(xParrain)
    local rows = MySQL.query.await('SELECT `filleul` FROM `prlf_parrainage` WHERE `parrain` = ? AND `rewarded` = 1 AND `reward_paid` = 0',
        { xParrain.identifier }) or {}
    for _, r in ipairs(rows) do
        local ok = MySQL.update.await('UPDATE `prlf_parrainage` SET `reward_paid` = 1 WHERE `filleul` = ? AND `reward_paid` = 0', { r.filleul })
        if ok and ok > 0 then
            xParrain.addAccountMoney(Config.RewardAccount, Config.RewardMoney)
            notify(xParrain.source, T.reward:format(rpName(r.filleul), Config.RewardHours, money(Config.RewardMoney)))
        end
    end
end

CreateThread(function()
    Wait(30000)
    while true do
        -- filleuls qui viennent de passer le cap
        local rows = MySQL.query.await([[SELECT p.`filleul`, p.`parrain` FROM `prlf_parrainage` p
            JOIN `prlf_player_activity` a ON a.`identifier` COLLATE utf8mb4_unicode_ci = p.`filleul` COLLATE utf8mb4_unicode_ci
            WHERE p.`rewarded` = 0 AND a.`play_min` >= ?]], { Config.RewardHours * 60 }) or {}
        for _, r in ipairs(rows) do
            local ok = MySQL.update.await('UPDATE `prlf_parrainage` SET `rewarded` = 1 WHERE `filleul` = ? AND `rewarded` = 0', { r.filleul })
            if ok and ok > 0 then
                local filleul = rpName(r.filleul)
                TriggerEvent('prlf:retour:dm', r.parrain, 'parrain', Config.Discord.Reward,
                    { filleul = filleul, hours = Config.RewardHours, money = money(Config.RewardMoney) })
                print(('[PRLF_Core:parrainage] %s a atteint %d h : récompense pour %s'):format(r.filleul, Config.RewardHours, r.parrain))
            end
        end
        -- versement aux parrains connectés (les absents sont payés à leur prochaine connexion)
        PRLF_Core.EachXPlayer(payPending, 0)
        Wait(Config.CheckEveryMinutes * 60000)
    end
end)

AddEventHandler('esx:playerLoaded', function(src, x)
    SetTimeout(15000, function()
        x = ESX.GetPlayerFromId(src)
        if x then payPending(x) end
    end)
end)

-- ---------------------------------------------------------------- commission boutique
-- appelé par la boutique (F3) après chaque dépense de GoldCoins du filleul
AddEventHandler('prlf:boutique:spent', function(citizenId, coins)
    coins = math.floor(tonumber(coins) or 0)
    if coins <= 0 then return end
    local parrain = MySQL.scalar.await('SELECT `parrain` FROM `prlf_parrainage` WHERE `filleul` = ?', { citizenId })
    if not parrain then return end
    local gain = math.floor(coins * Config.CommissionPercent / 100)
    if gain <= 0 then return end

    local up = MySQL.update.await('UPDATE `boutique` SET `points` = `points` + ? WHERE `citizenID` = ?', { gain, parrain })
    if not up or up == 0 then return end
    MySQL.update.await('UPDATE `prlf_parrainage` SET `coins_total` = `coins_total` + ? WHERE `filleul` = ?', { gain, citizenId })

    local xParrain = ESX.GetPlayerFromIdentifier(parrain)
    if xParrain then
        local pts = MySQL.scalar.await('SELECT `points` FROM `boutique` WHERE `citizenID` = ?', { parrain })
        if pts then TriggerClientEvent('ReceivePlayerCredit', xParrain.source, pts) end
        notify(xParrain.source, T.commission:format(rpName(citizenId), gain))
    end
    print(('[PRLF_Core:parrainage] commission %d GoldCoins pour %s (achat de %s : %d)'):format(gain, parrain, citizenId, coins))
end)
