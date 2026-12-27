local BankCooldowns = {}

function SendWebHook(webhook, color, title, description, footer)
    local embed = {
        {
            ["color"] = color,
            ["title"] = title,
            ["description"] = description,
            ["footer"] = {
                ["text"] = footer,
            },
        }
    }

    PerformHttpRequest(webhook, function(err, text, headers) end, 'POST',
        json.encode({ username = "Fleeca Bank", embeds = embed }), { ['Content-Type'] = 'application/json' })
end

RegisterNetEvent("Fleeca:OpenTheFleecaDoor")
AddEventHandler("Fleeca:OpenTheFleecaDoor", function(key, pos, hash)
    if Fleeca.Main[key] then
        TriggerClientEvent("Fleeca:OpenTheFleecaDoor", -1, pos, hash)
    end
end)

RegisterNetEvent("Fleeca:LockDoorFleecaSync")
AddEventHandler("Fleeca:LockDoorFleecaSync", function(data, bool)
    TriggerClientEvent("Fleeca:LockDoorFleecaSync", -1, data, bool)
end)


RegisterNetEvent("Fleeca:HackSuccess")
AddEventHandler("Fleeca:HackSuccess", function(key, bool)
    if Fleeca.Main[key] then
        TriggerClientEvent("Fleeca:HackSuccess", -1, key, bool)
    end
end)
RegisterNetEvent("Fleeca:IpHacking")
AddEventHandler("Fleeca:IpHacking", function(key, bool)
    if Fleeca.Main[key] then
        TriggerClientEvent("Fleeca:IpHacking", -1, key, bool)
    end
end)

RegisterNetEvent("Fleeca:StartBoucleGrab")
AddEventHandler("Fleeca:StartBoucleGrab", function(data, cam, door, key)
    if Fleeca.Main[key] then
        TriggerClientEvent("Fleeca:StartBoucleGrab", -1, data, cam, door, key)
    end
end)


RegisterNetEvent("Fleeca:DisableGrabFleeca")
AddEventHandler("Fleeca:DisableGrabFleeca", function(key, info)
    if Fleeca.Main[key] then
        TriggerClientEvent("Fleeca:DisableGrabFleeca", -1, key, info)
    end
end)

RegisterNetEvent("Fleeca:FleecaDone")
AddEventHandler("Fleeca:FleecaDone", function(key)
    if Fleeca.Main[key] then
        Fleeca.Main[key].Robber = nil
        -- Enregistrer le timestamp du cooldown pour cette banque
        BankCooldowns[key] = os.time()
        print("[Fleeca] Banque " .. key .. " en cooldown pour " .. Fleeca.TimeRestart .. " minutes.")

        TriggerClientEvent("Fleeca:FleecaDone", -1, key)

        local xPlayer = ESX.GetPlayerFromId(source)
        SendWebHook(
            "https://discord.com/api/webhooks/1268882795262906430/nC_1UHk0f53dv0x13iPJGuLITyYKRWLetK9Uy2NwL1ZV0UdmekshNelwBHoOXX4gH_N5",
            Fleeca.Webhook["done"].Color,
            Fleeca.Webhook["done"].Title,
            "Un braquage de banque a été finit par " ..
            xPlayer.getName() ..
            "\nId: " ..
            xPlayer.source ..
            "(license: " .. xPlayer.identifier ..
            ")\nOrganisation: " .. xPlayer.job2.label .. "\nMétier: " .. xPlayer.job.label,
            Fleeca.Webhook["done"].Footer
        )

        if xPlayer then
            if xPlayer.job2 then
                if xPlayer.job2.name ~= "unemployed2" then
                    exports.resource:AddPoints(
                        xPlayer.job2.name,
                        "heist",
                        "braquage_fleeca",
                        "Braquage Fleeca"
                    )
                end
            end
        end
    end
end)

RegisterNetEvent("Fleeca:SyncElectrical")
AddEventHandler("Fleeca:SyncElectrical", function(key, bool)
    if Fleeca.Main[key] then
        Fleeca.Main[key].electrical.started = bool
    end
end)


RegisterNetEvent("Fleeca:FinishElectricalSucces")
AddEventHandler("Fleeca:FinishElectricalSucces", function(key)
    if Fleeca.Main[key] then
        Fleeca.Main[key].electrical.done = true
        Fleeca.Main[key].electrical.started = false
    end
end)

RegisterNetEvent("Fleeca:FailElectrical")
AddEventHandler("Fleeca:FailElectrical", function(key)
    if Fleeca.Main[key] then
        Fleeca.Main[key].electrical.done = false
        Fleeca.Main[key].electrical.started = false
    end
end)

RegisterNetEvent("Fleeca:StartOrFinishHack")
AddEventHandler("Fleeca:StartOrFinishHack", function(key, bool)
    print("StartOrFinishHack", key, bool)
    if Fleeca.Main[key] then
        Fleeca.Main[key].HackStarted = bool
    end
end)

RegisterNetEvent("Fleeca:StartAlam")
AddEventHandler("Fleeca:StartAlam", function(key)
    if Fleeca.Main[key] then
        Fleeca.Main[key].Robber = source
    end

    TriggerClientEvent("Fleeca:StartAlam", -1, key)
    local xPlayer = ESX.GetPlayerFromId(source)
    -- Weebhook
    SendWebHook(
        "https://discord.com/api/webhooks/1268882795262906430/nC_1UHk0f53dv0x13iPJGuLITyYKRWLetK9Uy2NwL1ZV0UdmekshNelwBHoOXX4gH_N5",
        Fleeca.Webhook["start"].Color,
        Fleeca.Webhook["start"].Title,
        "Un braquage de banque a été lancé par " ..
        xPlayer.getName() ..
        "\nId: " ..
        xPlayer.source ..
        "(license: " .. xPlayer.identifier .. ")\nOrganisation: " .. xPlayer.job2.label ..
        "\nMétier: " .. xPlayer.job.label,
        Fleeca.Webhook["start"].Footer
    )
end)

-- Callback pour vérifier si une banque est en cooldown
CreateThread(function()
    while RegisterServerCallback == nil do Wait(1) end

    RegisterServerCallback("Fleeca:CheckBankCooldown", function(player, key)
        if BankCooldowns[key] then
            local elapsed = os.time() - BankCooldowns[key]
            local cooldownSeconds = Fleeca.TimeRestart * 60 -- Min -> Secondes

            if elapsed < cooldownSeconds then
                local remaining = cooldownSeconds - elapsed
                local remainingMinutes = math.ceil(remaining / 60)
                return false, remainingMinutes
            else
                -- Cooldown expiré
                BankCooldowns[key] = nil
                return true, 0
            end
        end
        return true, 0
    end)
end)
