-----------------For support, scripts, and more----------------
--------------- https://discord.gg/wasabiscripts  -------------
---------------------------------------------------------------
if not wsb then return print((Strings.no_wsb):format(GetCurrentResourceName())) end
ESX, QBCore = nil, nil
if wsb.framework == 'esx' then ESX = exports['es_extended']:getSharedObject() end -- Custom ESX Export?
if wsb.framework == 'qb' then QBCore = exports['qb-core']:GetCoreObject() end     -- Custom QBCore Export?




-- ParislifeRP : l'ancienne règle « béquilles après 2 morts en 5 minutes » est remplacée
-- par les béquilles après CHAQUE mort (voir Config.wasabi_crutch.crutchOnRevive
-- et game/client/cl_customize.lua).

function MuteDeadPlayer(src, isDead)
    local bool = false
    if isDead then bool = true end

    MumbleSetPlayerMuted(src, bool)

    Player(src).state:set('muted', bool, true)

    if bool then
        TriggerEvent('pma-voice:playerMuted', src, 0, true, 0)
    else
        TriggerEvent('pma-voice:playerMuted', src, 0, false, 0)
    end
end

-- Function to calculate the cost including insurance discount and charge the player
function ChargePlayer(src, account, cost, PayHospital)
    local newCost = cost
    if Config.mInsurance and Config.mInsurance.enabled then
        local column = wsb.framework == 'qb' and 'citizenid' or 'char_id'
        local hasInsurance = MySQL.single.await(
            'SELECT `' .. column .. '` FROM `m_insurance_health` WHERE `' .. column .. '` = ? LIMIT 1',
            { wsb.getIdentifier(src) }
        )
        if hasInsurance then
            newCost = newCost - Config.mInsurance.checkInDiscount
        end
    end

    local funds = wsb.getPlayerAccountFunds(src, account)
    if Config.ChargeForRevive and Config.ChargeForRevive.enabled and Config.ChargeForRevive.allowNegativeBalance and wsb.framework == 'qb' then
        wsb.removeMoney(src, account, newCost)
        if PayHospital then
            local management = Config.OldQBManagement and 'qb-management' or 'qb-banking'
            exports[management]:AddMoney(PayHospital, newCost)
        end
        return true --Force revive_patient
    elseif funds < newCost then
        TriggerClientEvent('wasabi_bridge:notify', src, Strings.not_enough_funds, Strings.not_enough_funds_desc, 'error')
        return false -- insufficient funds
    else
        wsb.removeMoney(src, account, newCost)
        if PayHospital then
            if wsb.framework == 'qb' then
                local management = Config.OldQBManagement and 'qb-management' or 'qb-banking'
                exports[management]:AddMoney(PayHospital, newCost)
            else --wsb.framework == 'esx'
                TriggerEvent('esx_addonaccount:getSharedAccount', PayHospital, function(account)
                    if account then
                        account.addMoney(newCost)
                        return true
                    end
                    -- if account doesn't exist, try adding society_ prefix
                    TriggerEvent('esx_addonaccount:getSharedAccount', 'society_' .. PayHospital, function(societyAccount)
                        if not societyAccount then
                            print(Strings.no_society_account:format(PayHospital))
                            return false
                        end
                        societyAccount.addMoney(newCost)
                    end)
                end)
            end
        end
        return true
    end
end

RegisterNetEvent('wasabi_ambulance:qbBill', function(target, amount, job)
    local src = source
    if not wsb.hasGroup(src, Config.ambulanceJobs or Config.ambulanceJob) then return end
    wsb.removeMoney(target, 'bank', amount)
    TriggerClientEvent('wasabi_bridge:notify', src, Strings.fine_sent, (Strings.fine_sent_desc):format(addCommas(amount)),
        'success')
    TriggerClientEvent('wasabi_bridge:notify', target, Strings.fine_received,
        (Strings.fine_received_desc):format(addCommas(amount)), 'error')
    local qbManagement = Config.OldQBManagement and 'qb-management' or 'qb-banking'
    exports[qbManagement]:AddMoney(job, amount)
end)

if wsb.framework == 'esx' then
    if not Config.ambulanceJob and type(Config.ambulanceJobs) == 'table' then
        for i = 1, #Config.ambulanceJobs do
            local ambulanceJob = Config.ambulanceJobs[i]
            TriggerEvent('esx_society:registerSociety', ambulanceJob, ambulanceJob, 'society_' .. ambulanceJob,
                'society_' .. ambulanceJob, 'society_' .. ambulanceJob, { type = 'public' })
        end
        goto continue
    end
    TriggerEvent('esx_society:registerSociety', Config.ambulanceJob, Config.ambulanceJob, 'society_' ..
        Config.ambulanceJob, 'society_' .. Config.ambulanceJob, 'society_' .. Config.ambulanceJob, { type = 'public' })
    ::continue::
    ESX.RegisterServerCallback('esx_ambulancejob:getDeathStatus', function(source, cb)
        if deadPlayers[source] then
            cb(true)
        else
            cb(false)
        end
    end)
    ESX.RegisterServerCallback('wasabi_ambulance:tryRevive', function(source, cb, cost, max, account)
        local players = GetPlayers()
        local ems = 0
        for i = 1, #players, 1 do
            local player = tonumber(players[i])
            if wsb.hasGroup(player, Config.ambulanceJobs or Config.ambulanceJob) then
                ems = ems + 1
            end
        end
        if max then
            if ems > max then
                cb('max')
            end
        end
        if cost then
            local funds = wsb.getPlayerAccountFunds(source, account)
            if funds < cost then
                cb(false)
            else
                wsb.removeMoney(source, account, cost)
                TriggerClientEvent('wasabi_ambulance:revive', source)
                cb('success')
            end
        else
            TriggerClientEvent('wasabi_ambulance:revive', source)
            cb('success')
        end
    end)
end


RegisterNetEvent("ryze:createAnnonce", function(type, title, message)
    local src = source
    local player = wsb.getPlayer(src)
    local hasJob, _grade = wsb.hasGroup(src, Config.ambulanceJobs or Config.ambulanceJob)

    if not player then return end
    local message = message or ""
    local icon = "d azda"
    local rTitle = ""
    local title = ""
    local identifier = wsb.getIdentifier(player)

    if hasJob == "ambulance" then
        rTitle = "~b~👨‍⚕️ CHU 🚑"
        icon = "CHAR_AMBULANCE"
        if type == "open" then
            message = "Le CHU sont disponible!✅\n\nNous sommes prêts à vous soignez ! 👨‍⚕️"
            title = "Annonce CHU 🚨"
        elseif type == "close" then
            message = "Le CHU sont actuellement indisponible! ❌ \n\n👨‍⚕️ Nous serons de retour dans quelques instants !"
            title = "Annonce CHU 🚨"
        elseif type == "recrutement" then
            message = "Le CHU recrute sans GDOC engagez vous !\n\n👨‍⚕️ Rejoignez nous !"
            title = "Annonce CHU 🚨"
        end
    elseif hasJob == "pompier" then
        rTitle = "~r~🚒 SAPEURS-POMPIERS🔥"
        icon = "CHAR_SP"
        if type == "open" then
            message = "Les Sapeurs-Pompiers sont disponible!✅\n\nNous sommes prêts à intervenir ! 🧑‍🚒"
            title = "Annonce Pompiers 🚨"
        elseif type == "close" then
            message =
            "Les Sapeurs-Pompiers sont actuellement indisponible. ❌ \n\n🧑‍🚒 Nous serons de retour dans quelques instants !"
            title = "Annonce Pompiers 🚨"
        elseif type == "recrutement" then
            message = "Les Sapeurs-Pompiers recrute sans GDOC engagez vous !\n\n🧑‍🚒 Rejoignez nous !"
            title = "Annonce Pompiers 🚨"
        end
    end

    TriggerClientEvent('esx:showAdvancedNotification', -1, rTitle, title, message, icon, 3)
end)



RegisterNetEvent('wasabi_ambulance:removeItemsOnDeath', function()
    local identifier = wsb.getIdentifier(source)
    if not wsb.inventorySystem then
        if GetResourceState('mf-inventory') == 'started' then
            exports['mf-inventory']:clearInventory(identifier)
            exports['mf-inventory']:clearLoadout(identifier)
        else
            print('NO INVENTORY FOUND CONFIG YOUR INV IN SV_CUSTOMIZE.LUA')
        end
    else
        local haveVIP = false
        local vip = exports.ryze_vip:GetVip(source)
        if vip then
            if vip.type then
                haveVIP = true
            end
        end
        if not haveVIP then
            wsb.inventory.clearInventory(source, identifier,
                Config.keepItemsOnDeath.enabled and Config.keepItemsOnDeath.items or {})
        end
    end
end)

RegisterNetEvent('wasabi_ambulance:resetThirstHunger', function()
    local src = source
    if wsb.framework ~= 'qb' then return end
    local player = wsb.getPlayer(src)

    player.Functions.SetMetaData('hunger', 100)
    player.Functions.SetMetaData('thirst', 100)

    TriggerClientEvent('hud:client:UpdateNeeds', src, 100, 100)
end)

RegisterNetEvent('wasabi_ambulance:punishPlayer', function(reason)
    local src = source
    wsb.kickPlayer(src,
        string.format(
            'You got kicked!\n\nAuthor: %s\nReason: %s\n\nYou think this punishment was not fair?\nContact our support at discord.gg/',
            GetCurrentResourceName(), reason))

    --[[
        EASYADMIN EXAMPLE
        TriggerEvent('EasyAdmin:addBan', source, reason, 31556926, GetCurrentResourceName())
    --]]
end)


if Config.CompleteDeath.enabled and wsb.framework == 'esx' then
    resetDeathCount = function(xPlayer)
        MySQL.query('UPDATE users SET deaths = @deaths, disabled = @disabled WHERE identifier = @identifier', {
            ['@identifier'] = xPlayer.identifier,
            ['@deaths'] = 0,
            ['@disabled'] = 0
        }, function(result)
        end)
    end

    viewDeathCount = function(xPlayer)
        MySQL.query('SELECT deaths FROM users WHERE identifier = @identifier', {
            ['@identifier'] = xPlayer.identifier
        }, function(result)
            local deathCount = result[1].deaths

            TriggerClientEvent('wasabi_bridge:notify', xPlayer.source, 'DEATHCOUNT',
                string.format('Your current deathcount: %s', deathCount), 'inform', 'ban')
        end)
    end

    RegisterNetEvent('wasabi_ambulance:deathCount', function(prot)
        local src = source
        local xPlayer = wsb.getPlayer(src)

        if prot then
            TriggerEvent('wasabi_ambulance:punishPlayer', xPlayer.source, 'wasabi_ambulance:deathCount triggered')
            return
        end

        MySQL.query('SELECT deaths FROM users WHERE identifier = @identifier', {
            ['@identifier'] = xPlayer.identifier
        }, function(result)
            local deathCount = result[1].deaths + 1
            local disable = 0 -- 0 = false / 1 = true

            if deathCount >= Config.CompleteDeath.maxDeaths then
                disable = 1
            end

            MySQL.query('UPDATE users SET deaths = @deaths, disabled = @disabled WHERE identifier = @identifier', {
                ['@identifier'] = xPlayer.identifier,
                ['@deaths'] = deathCount,
                ['@disabled'] = disable
            }, function(result)
                if disable == 1 then
                    xPlayer.kick(string.format(
                        'You got kicked!\n\nAuthor: %s\nReason: You reached the max deathcount\nDeathcount: %s/%s\n\nYour character is now disabled.',
                        GetCurrentResourceName(), deathCount, Config.CompleteDeath.maxDeaths))
                end
            end)
        end)
    end)

    ESX.RegisterCommand('viewdeathcount', 'user', function(xPlayer, args, showError)
        viewDeathCount(xPlayer)
    end, false, { help = Strings.viewdeathcount_command_help })

    ESX.RegisterCommand('resetdeathcount', 'admin', function(xPlayer, args, showError)
        resetDeathCount(args.playerId)
    end, true, {
        help = Strings.resetdeathcount_command_help,
        validate = true,
        arguments = {
            { name = 'playerId', help = Strings.resetdeathcount_command_arg, type = 'player' }
        }
    })
end

if wsb.framework == 'esx' then
    if not string.find(GetResourceState('essentialmode'), 'start') then
        -- ESX 1.2+
        ESX.RegisterCommand('reviveall', 'admin', function(xPlayer, args, showError)
            if xPlayer.group == 'admin' then
                for _, xPlayer in ipairs(ESX.GetExtendedPlayers()) do
                    if deadPlayers[xPlayer.source] then
                        TriggerClientEvent('wasabi_ambulance:revive', xPlayer.source)
                    end
                end
            end
        end, true, { help = Strings.reviveall_command_help })

        ESX.RegisterCommand('revive', 'admin', function(xPlayer, args, showError)
            if xPlayer.group == 'admin' then
                args.playerId.triggerEvent('wasabi_ambulance:revive')
                if xPlayer?.source and Config.ReviveLogs then
                    TriggerEvent('wasabi_ambulance:logRevive', xPlayer.source, args.playerId.source)
                end
            end
        end, true, {
            help = Strings.revive_command_help,
            validate = true,
            arguments = {
                { name = 'playerId', help = Strings.revive_command_arg, type = 'player' }
            }
        })
        local ver = GetResourceMetadata('es_extended', 'version', 0)
        ver = ver:gsub('%.', '')
        if tonumber(ver) >= 175 then
            ESX.RegisterCommand('revivearea', 'admin', function(xPlayer, args, showError)
                if xPlayer.group == 'admin' then
                    local coords = GetEntityCoords(GetPlayerPed(xPlayer.source))
                    local xPlayersNear = ESX.OneSync.GetPlayersInArea(vector3(coords.x, coords.y, coords.z),
                        args.area or 10)
                    for k, v in pairs(xPlayersNear) do
                        for _, xPlayers in ipairs(ESX.GetExtendedPlayers()) do
                            if deadPlayers[xPlayers.source] then
                                TriggerClientEvent('wasabi_ambulance:revive', xPlayers.source)
                                if xPlayer?.source and Config.ReviveLogs then
                                    TriggerEvent('wasabi_ambulance:logRevive', xPlayer.source, xPlayers.source)
                                end
                            end
                        end
                    end
                end
            end, false, {
                help = Strings.revivearea_command_help,
                validate = false,
                arguments = {
                    { name = 'area', help = Strings.revivearea_command_arg, type = 'number' }
                }
            })
        end
    else
        -- ESX 1.1
        TriggerEvent('es:addGroupCommand', 'revive', 'admin', function(source, args, user)
            if args[1] ~= nil then
                local args1 = tonumber(args[1])
                if type(args1) ~= 'number' then return end
                if GetPlayerName(args1) ~= nil then
                    print('wasabi_ambulance: ' .. GetPlayerName(source) .. ' is reviving a player!')
                    TriggerClientEvent('wasabi_ambulance:revive', args1)
                    if source and source ~= 0 and Config.ReviveLogs then
                        TriggerEvent('wasabi_ambulance:logRevive', source, args1)
                    end
                end
            else
                TriggerClientEvent('wasabi_ambulance:revive', source)
                if source and source ~= 0 and Config.ReviveLogs then
                    TriggerEvent('wasabi_ambulance:logRevive', source)
                end
            end
        end, function(source, args, user)
            TriggerClientEvent('chatMessage', source, 'SYSTEM', { 255, 0, 0 }, 'Insufficient Permissions.')
        end, { help = 'Revive a nearby player', params = { { name = 'id' } } })
    end
elseif wsb.framework == 'qb' then
    QBCore.Commands.Add('revive', 'Revive a player', { { name = 'id', help = 'Player ID' } }, false,
        function(source, args)
            local src = source
            if args[1] then
                local Player = QBCore.Functions.GetPlayer(tonumber(args[1]))
                if Player then
                    TriggerClientEvent('wasabi_ambulance:revive', Player.PlayerData.source)
                    if source and source ~= 0 and Config.ReviveLogs then
                        TriggerEvent('wasabi_ambulance:logRevive', source, Player.PlayerData.source)
                    end
                end
            else
                TriggerClientEvent('wasabi_ambulance:revive', src)
            end
        end, 'admin')

    QBCore.Commands.Add('kill', 'Kill a player', { { name = 'id', help = 'Player ID' } }, false, function(source, args)
        local src = source
        if args[1] then
            local Player = QBCore.Functions.GetPlayer(tonumber(args[1]))
            if Player then
                TriggerClientEvent('wasabi_ambulance:killPlayer', Player.PlayerData.source)
            end
        else
            TriggerClientEvent('wasabi_ambulance:killPlayer', src)
        end
    end, 'admin')

    RegisterNetEvent('hospital:server:resetHungerThirst', function()
        local src = source
        local player = wsb.getPlayer(src)
        if not player then return end
        player.Functions.SetMetaData('hunger', 100)
        player.Functions.SetMetaData('thirst', 100)
        TriggerClientEvent('hud:client:UpdateNeeds', src, 100, 100)
    end)
end

RevivePlayer = function(target)
    local src = source
    TriggerClientEvent('wasabi_ambulance:revive', target)
    if src and src ~= 0 and Config.ReviveLogs then
        TriggerEvent('wasabi_ambulance:logRevive', src, target)
    end
end
exports('RevivePlayer', RevivePlayer)

AddEventHandler('txAdmin:events:healedPlayer', function(eventData)
    if GetInvokingResource() ~= 'monitor' or type(eventData) ~= 'table' or type(eventData.id) ~= 'number' then
        return
    end

    if eventData.id == -1 then
        for _, ids in ipairs(GetPlayers()) do
            local playerId = tonumber(ids)
            if playerId then
                if Player(playerId).state.laststand or Player(playerId).state.dead then
                    TriggerClientEvent('wasabi_ambulance:revive', playerId)
                else
                    TriggerClientEvent('wasabi_ambulance:heal', playerId, true, true)
                end
            end
        end
    else
        if Player(eventData.id).state.laststand or Player(eventData.id).state.dead then
            TriggerClientEvent('wasabi_ambulance:revive', eventData.id)
        else
            TriggerClientEvent('wasabi_ambulance:heal', eventData.id, true, true)
        end
    end
end)


RegisterNetEvent('wasabi_ambulance:sendBackupRequest', function(level, streetName)
    local src = source
    local player = wsb.getPlayer(src)
    if not player then return end
    local coords = GetEntityCoords(GetPlayerPed(src))
    local hasJob, _grade = wsb.hasGroup(src, Config.ambulanceJobs or Config.ambulanceJob)
    
    local name = player.PlayerData and player.PlayerData.charinfo and player.PlayerData.charinfo.firstname .. ' ' .. player.PlayerData.charinfo.lastname or player.getName and player.getName() or GetPlayerName(src)

    local title = ''
    local message = ''
    local icon = ''

    if hasJob == "ambulance" then
        title = "Demande de renfort CHU"
        message = ("~b~%s~s~ demande du renfort (~r~%s~s~) !\n📍 Rue: ~y~%s~s~"):format(name, level, streetName)
        icon = "CHAR_AMBULANCE"
    elseif hasJob == "pompier" then
        title = "Demande de renfort BSPP"
        message = ("~r~%s~s~ demande du renfort (~r~%s~s~) !\n📍 Rue: ~y~%s~s~"):format(name, level, streetName)
        icon = "CHAR_SP"
    else
        return
    end

    local players = GetPlayers()
    for _, playerId in ipairs(players) do
        local targetSrc = tonumber(playerId)
        local targetJob = wsb.hasGroup(targetSrc, Config.ambulanceJobs or Config.ambulanceJob)
        if targetJob == hasJob then
            TriggerClientEvent('esx:showAdvancedNotification', targetSrc, ("Renfort %s"):format(level), title, message, icon, 3)
            TriggerClientEvent('wasabi_ambulance:setBackupBlip', targetSrc, coords, hasJob, level)
        end
    end
end)

RegisterNetEvent('wasabi_ambulance:sendInterServiceRequest', function(streetName, targetService)
    local src = source
    local player = wsb.getPlayer(src)
    if not player then return end
    local coords = GetEntityCoords(GetPlayerPed(src))
    local hasJob, _grade = wsb.hasGroup(src, Config.ambulanceJobs or Config.ambulanceJob)
    
    local name = player.PlayerData and player.PlayerData.charinfo and player.PlayerData.charinfo.firstname .. ' ' .. player.PlayerData.charinfo.lastname or player.getName and player.getName() or GetPlayerName(src)

    local title = ''
    local message = ''
    local targetJobToNotify = {}
    local icon = ''

    if hasJob == "ambulance" then
        title = "Appel au BSPP"
        message = ("Le CHU requiert l'assistance des Sapeurs-Pompiers.\nDemande de: ~b~%s~s~\n📍 Rue: ~y~%s~s~"):format(name, streetName)
        targetJobToNotify = {"pompier"}
        icon = "CHAR_AMBULANCE"
    elseif hasJob == "pompier" then
        title = "Appel au CHU"
        message = ("Le BSPP requiert l'assistance du CHU.\nDemande de: ~r~%s~s~\n📍 Rue: ~y~%s~s~"):format(name, streetName)
        targetJobToNotify = {"ambulance"}
        icon = "CHAR_SP"
    end

    if targetService then
        if targetService == "PN" then
            targetJobToNotify = {"police"}
        elseif targetService == "GN" then
            targetJobToNotify = {"gendarme"}
        elseif targetService == "PM" then
            targetJobToNotify = {"municipale"}
        elseif targetService == "SAMU" then
            targetJobToNotify = {"ambulance"}
        end
        title = "Appel " .. targetService
        icon = (hasJob == "pompier") and "CHAR_SP" or "CHAR_AMBULANCE"
        message = ("Demande d'assistance pour le service : ~y~%s~s~\nDe: ~b~%s~s~\n📍 Rue: ~y~%s~s~"):format(targetService, name, streetName)
    end

    if #targetJobToNotify == 0 then return end

    local players = GetPlayers()
    for _, playerId in ipairs(players) do
        local targetSrc = tonumber(playerId)
        local isTarget = false
        
        for _, jobName in ipairs(targetJobToNotify) do
            if wsb.hasGroup(targetSrc, jobName) then
                isTarget = true
                break
            end
        end

        if isTarget then
            TriggerClientEvent('esx:showAdvancedNotification', targetSrc, "Inter-Service", title, message, icon, 3)
            TriggerClientEvent('wasabi_ambulance:setInterServiceBlip', targetSrc, coords, hasJob or "Inconnu")
        end
    end
end)

-- =====================================================================
--  ParislifeRP : payer les frais d'hôpital d'un proche mort
-- =====================================================================
local payCooldown = {}

local function NormalizeName(s)
    s = tostring(s or ''):lower()
    local map = { ['à']='a',['â']='a',['ä']='a',['é']='e',['è']='e',['ê']='e',['ë']='e',['î']='i',['ï']='i',
                  ['ô']='o',['ö']='o',['ù']='u',['û']='u',['ü']='u',['ç']='c',['ÿ']='y' }
    for k, v in pairs(map) do s = s:gsub(k, v) end
    s = s:gsub('[%-_]', ' '):gsub('%s+', ' ')
    return s:match('^%s*(.-)%s*$')
end

local function RpName(xP)
    local first = xP.get('firstName') or xP.get('firstname') or ''
    local last = xP.get('lastName') or xP.get('lastname') or ''
    local name = (first .. ' ' .. last):match('^%s*(.-)%s*$')
    return name ~= '' and name or GetPlayerName(xP.source)
end

local function IsDeadState(id)
    local st = Player(id).state
    return (st.isDead or st.dead) and true or false
end

-- Coordonnées du PNJ d'accueil le plus proche du joueur (nil si trop loin)
local function NearestCheckIn(src, maxDist)
    local pc = GetEntityCoords(GetPlayerPed(src))
    local best, bestDist
    for _, loc in pairs(Config.Locations) do
        local ci = loc.CheckIn
        if ci and ci.Enabled then
            local c = vector3(ci.Coords.x, ci.Coords.y, ci.Coords.z)
            local d = #(pc - c)
            if d <= maxDist and (not bestDist or d < bestDist) then best, bestDist = c, d end
        end
    end
    return best
end

-- Personnes mortes / au sol à 10 m maximum du PNJ d'accueil
local function DeadNearCheckIn(center, exclude)
    local list = {}
    local radius = (Config.PayForFriend and Config.PayForFriend.radius) or 10.0
    for _, xP in pairs(ESX.GetExtendedPlayers()) do
        if xP.source ~= exclude and IsDeadState(xP.source) then
            local d = #(GetEntityCoords(GetPlayerPed(xP.source)) - center)
            if d <= radius then
                list[#list + 1] = { id = xP.source, name = RpName(xP) }
            end
        end
    end
    return list
end

-- Nombre de joueurs connectés avec un métier qui bloque le paiement (CHU)
local function BlockingJobsOnline()
    local count = 0
    for _, job in ipairs((Config.PayForFriend and Config.PayForFriend.blockedJobs) or { 'ambulance' }) do
        count = count + #ESX.GetExtendedPlayers('job', job)
    end
    return count
end

ESX.RegisterServerCallback('wasabi_ambulance:getDeadNearCheckIn', function(source, cb)
    local center = NearestCheckIn(source, 8.0)
    if not center then return cb({ patients = {}, emsOnline = 0 }) end
    cb({ patients = DeadNearCheckIn(center, source), emsOnline = BlockingJobsOnline() })
end)

RegisterNetEvent('wasabi_ambulance:payForFriend', function(targetId)
    local src = source
    local cfg = Config.PayForFriend
    if not cfg or not cfg.enabled then return end
    local notify = function(target, title, desc, style)
        TriggerClientEvent('wasabi_bridge:notify', target, title, desc, style)
    end

    if payCooldown[src] and os.time() - payCooldown[src] < (cfg.cooldown or 30) then
        return notify(src, 'Hôpital', 'Patientez quelques secondes avant de refaire un paiement.', 'error')
    end

    local center = NearestCheckIn(src, 8.0)
    if not center then return end

    -- Impossible si un ambulancier (CHU) est connecté : c'est à lui d'intervenir
    if BlockingJobsOnline() > 0 then
        return notify(src, 'Hôpital', 'Le CHU est en service : appelez un ambulancier pour prendre en charge la personne.', 'error')
    end

    targetId = tonumber(targetId)
    local xTarget = targetId and ESX.GetPlayerFromId(targetId)
    local xPayer = ESX.GetPlayerFromId(src)
    if not xPayer or not xTarget or targetId == src then return end

    -- le patient doit toujours être mort et à 10 m max du PNJ
    local radius = cfg.radius or 10.0
    if not IsDeadState(targetId) or #(GetEntityCoords(GetPlayerPed(targetId)) - center) > radius then
        return notify(src, 'Hôpital', 'Cette personne n\'est plus à prendre en charge ici.', 'error')
    end

    local price = cfg.price or 500
    local account = cfg.account or 'bank'
    local acc = xPayer.getAccount(account)
    if not acc or acc.money < price then
        return notify(src, 'Hôpital', ('Vous n\'avez pas assez d\'argent (%s€ requis).'):format(price), 'error')
    end

    payCooldown[src] = os.time()
    xPayer.removeAccountMoney(account, price)

    local payerName, targetName = RpName(xPayer), RpName(xTarget)
    notify(src, 'Hôpital', ('Vous avez payé %s€ : %s est réanimé sur place.'):format(price, targetName), 'success')
    notify(targetId, 'Hôpital', ('%s a payé vos frais d\'hospitalisation : vous êtes réanimé (béquilles).'):format(payerName), 'success')
    -- Réanimé sur place (pas de retour à l'hôpital) : les béquilles sont données
    -- automatiquement à la réanimation (Config.wasabi_crutch.crutchOnRevive)
    TriggerClientEvent('wasabi_ambulance:revive', targetId)
    print(('[wasabi_ambulance] %s (%s) a payé %s€ pour %s (%s)'):format(payerName, xPayer.identifier, price, targetName, xTarget.identifier))
end)

AddEventHandler('playerDropped', function() payCooldown[source] = nil end)
