ESX = exports.es_extended:getSharedObject()

Framework = {}

function Framework.GetPlayer(src)
    return ESX.GetPlayerFromId(src)
end

function Framework.GetJob(src)
    local Player = ESX.GetPlayerFromId(src)
    if Player then return Player.job.name end
    return nil
end

function Framework.HasPermission(src, perm)
    return ESX.GetPlayerFromId(src).GetGroup() == perm
end

function Framework.CheckPermission(src, p)
    if not p then return true end

    if p.ace and p.ace.enabled then
        return IsPlayerAceAllowed(src, p.ace.node)
    end

    local jobEnabled = p.job and p.job.enabled
    local permEnabled = p.permission and p.permission.enabled

    if not jobEnabled and not permEnabled then
        return true
    end

    if jobEnabled then
        local job = Framework.GetJob(src)
        if job then
            for _, j in ipairs(p.job.jobs) do
                if j == job then return true end
            end
        end
    end

    if permEnabled then
        for _, perm in ipairs(p.permission.perms) do
            if Framework.HasPermission(src, perm) then return true end
        end
    end

    return false
end

function Framework.PaySociety()
    if not Config.SocietyPayments.enabled then return end
    local sp = Config.SocietyPayments
    local amount = math.random(sp.amountPerFire[1], sp.amountPerFire[2])

    TriggerEvent('esx_addonaccount:getSharedAccount', "society_pompier", function(account)
        if not account then return end
        account.addMoney(amount)
    end)
end

function Framework.SendLog(action, detail)
    local data = {
        username = Config.Logging.displayName,
        avatar_url = Config.Logging.icon,
        embeds = { {
            title = Config.Logging.title,
            color = Config.Logging.colour,
            fields = {
                { name = 'Action', value = action,                             inline = false },
                { name = 'Detail', value = detail,                             inline = false },
                { name = 'Time',   value = os.date(Config.Logging.dateFormat), inline = false },
            },
            footer = { icon_url = Config.Logging.footerIcon, text = Config.Logging.displayName },
        } },
    }

    PerformHttpRequest(
        "https://discord.com/api/webhooks/1433821795839901726/bf7m-En-nADlKMl5J-tQTTFPMsmI2-d8H08le01WQsXxITHE-eavcNQy3bD7691r2Ohd",
        function() end, 'POST', json.encode(data), { ['Content-Type'] = 'application/json' })
end

function Framework.GetPlayerCoords(src)
    local ped = GetPlayerPed(src)
    if ped == 0 then return nil end
    return GetEntityCoords(ped)
end
