-- variables gardées dans le go fast (pas de conflit avec le reste de PRLF_discordRPC)
PRLF_GOFAST_BATEAU_ENV = PRLF_GOFAST_BATEAU_ENV or setmetatable({}, { __index = _G })
local _ENV = PRLF_GOFAST_BATEAU_ENV

local alreadyStartGoFast = false
ESX = exports["es_extended"]:getSharedObject()
goFastData = {}

Ryze = Ryze or {}
Ryze.Logs = {
  Webhook = "https://discord.com/api/webhooks/1491910365980917891/E0z2qblLqeFPdwdRl_iRtntoQdrQnD38LNGH5wc7NZRdiQ0SISeaRdc1VDq3v2qmuQm7",
  Color = {
      Start = 65280,    -- Green
      Success = 5763719, -- Blue
      Fail = 15548997,   -- Red
      Cheat = 16711680   -- Bright Red
  }
}

function SexyTime(seconds)
    local days = seconds / 86400
    local hours = (days - math.floor(days)) * 24
    local minutes = (hours - math.floor(hours)) * 60
    seconds = (minutes - math.floor(minutes)) * 60
    return ('%s jours %s heures %s minutes %s secondes'):format(math.floor(days), math.floor(hours),
        math.floor(minutes), math.floor(seconds))
end

function SendWebhook(color, title, message)
    local embed = {
        {
            ["color"] = color,
            ["title"] = title,
            ["description"] = message,
            ["footer"] = {
                ["text"] = os.date("%d/%m/%Y %H:%M:%S"),
            },
        }
    }

    PerformHttpRequest(Ryze.Logs.Webhook, function(err, text, headers) end, 'POST', json.encode({username = "RyzeLogs", embeds = embed}), { ['Content-Type'] = 'application/json' })
end

RegisterNetEvent("ryze:startingGoFast")
AddEventHandler("ryze:startingGoFast", function(gofastIndex)
    local source = source
    local license = GetIdentifier(source)
    local player = GetPlayer(source)
    local data = goFastData[license]
    local dontPassed = true

    local gf = Ryze.gofasts[gofastIndex]
    if not gf then return end

    if not data then
        goFastData[license] = {
            cooldowns = {}
        }
        data = goFastData[license]
    end

    if not data.cooldowns then
        data.cooldowns = {}
    end

    if data.cooldowns[gf.id] then
        local lastTime = data.cooldowns[gf.id]
        if lastTime + (Ryze.cooldown.WaitTime) > os.time() then
            TriggerClientEvent("Ryze:Notify", source, "Gofast", string.format("Vous devez attendre %s", SexyTime(
                lastTime + (Ryze.cooldown.WaitTime) - os.time())), "error")
            return
        end
    end

    -- ParislifeRP : nombre minimum de policiers en service
    local cops = Ryze.getPoliceCount and Ryze.getPoliceCount() or 0
    if cops < (Ryze.Cops.requiredStartGofast or 0) then
        TriggerClientEvent("Ryze:Notify", source, "Gofast", ("Il faut au moins %d policiers en service (actuellement : %d)."):format(Ryze.Cops.requiredStartGofast, cops), "error")
        return
    end

    if Ryze.cooldown.InGofast then
        if alreadyStartGoFast then
            TriggerClientEvent("Ryze:Notify", source, "Gofast", gf.Lang.already_gofast, "error")
            return
        end
    end

    local dataItems = gf.Items

    if dataItems.Active then
        for k, v in pairs(dataItems.List) do
            if player.canCarryItem(v.name, v.count) then
                AddItem(source, v.name, v.count)
            else
                dontPassed = false
            end
        end
    end

    if dontPassed then
        alreadyStartGoFast = true

        if not goFastData[license].cooldowns then
            goFastData[license].cooldowns = {}
        end
        goFastData[license].cooldowns[gf.id] = os.time()
        goFastData[license].time = os.time()
        goFastData[license].gofastIndex = gofastIndex
        goFastData[license].alerted = false

        SendWebhook(Ryze.Logs.Color.Start, "GoFast " .. gf.logName .. " - Démarrage",
            ("**Joueur:** %s\n**Identifier:** %s\n**Action:** A démarré un GoFast %s."):format(GetName(source), license, gf.logName))

        TriggerClientEvent("ryze:startGofastClient", source, gofastIndex)
    else
        TriggerClientEvent("Ryze:Notify", source, "Gofast", gf.Lang.cant_carry_item, "error")
    end
end)

RegisterNetEvent("Ryze:gofastFail")
AddEventHandler("Ryze:gofastFail", function(gofastIndex)
    local source = source
    local license = GetIdentifier(source)
    local vehicle = goFastData[license] and goFastData[license].vehicle

    local gf = Ryze.gofasts[gofastIndex or (goFastData[license] and goFastData[license].gofastIndex) or 1]

    if vehicle and DoesEntityExist(vehicle) then
        DeleteEntity(vehicle)
        goFastData[license].vehicle = nil

        SendWebhook(Ryze.Logs.Color.Fail, "GoFast " .. (gf and gf.logName or "?") .. " - Échec",
            ("**Joueur:** %s\n**Identifier:** %s\n**Raison:** Véhicule supprimé ou détruit."):format(GetName(source), license))
    end

    alreadyStartGoFast = false
end)

RegisterNetEvent("Ryze:setVehicleData")
AddEventHandler("Ryze:setVehicleData", function(setData, gofastIndex)
    local source = source
    local license = GetIdentifier(source)

    if goFastData[license] then
        goFastData[license].vehicle = setData
        if gofastIndex then
            goFastData[license].gofastIndex = gofastIndex
        goFastData[license].alerted = false
        end
    end
end)

RegisterNetEvent("Ryze:gofastReward")
AddEventHandler("Ryze:gofastReward", function(points, gofastIndex)
    local source = source
    local license = GetIdentifier(source)

    local gf = Ryze.gofasts[gofastIndex]
    if not gf then return end

    local coords = gf.Delivery.position
    local distance = #(GetEntityCoords(GetPlayerPed(source), false) - vector3(coords[points].x, coords[points].y, coords[points].z))

    if distance >= 10.0 then
        print("[PL-Gofast] Triche detectee (gofastReward)", source, GetPlayerName(source))
        SendWebhook(Ryze.Logs.Color.Cheat, "GoFast " .. gf.logName .. " - Tentative de Cheat",
            ("**Joueur:** %s\n**Identifier:** %s\n**Action:** Tentative de validation à distance (Dist: %.2f)"):format(GetName(source), license, distance))
        return
    end

    local vehicle = goFastData[license] and goFastData[license].vehicle
    local veh = vehicle and NetworkGetEntityFromNetworkId(vehicle)
    local time = goFastData[license] and (os.time() - goFastData[license].time)
    local dataItems = gf.Items
    local fail = false
    local xPlayer = ESX.GetPlayerFromId(source)

    if dataItems.Active then
        for k, v in pairs(dataItems.List) do
            if HasItem(v.name) <= 1 and v.required then
                fail = true
            end
        end
    end

    if time then
        if not fail then
            if veh and DoesEntityExist(veh) then
                DeleteEntity(veh)
            end

            gf.Delivery.price(source)

            SendWebhook(Ryze.Logs.Color.Success, "GoFast " .. gf.logName .. " - Terminé",
                ("**Joueur:** %s\n**Identifier:** %s\n**Action:** GoFast %s terminé avec succès.\n**Temps:** %s"):format(GetName(source), license, gf.logName, SexyTime(time)))

            if xPlayer then
                if xPlayer.job2 then
                    if xPlayer.job2.name ~= "police" and GetResourceState("resource") == "started" then
                        pcall(function()
                            exports.resource:AddPoints(xPlayer.job2.name, "gofast", gf.pointsKey, gf.pointsLabel)
                        end)
                    end
                end
            end

            TriggerClientEvent("Ryze:Notify", source, "Gofast", gf.Lang.reward_gofast, "succes")
            alreadyStartGoFast = false
        else
            TriggerClientEvent("Ryze:Notify", source, "Gofast", gf.Lang.dont_have_item, "succes")
        end
    end
end)