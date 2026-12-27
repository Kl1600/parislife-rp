local ESX = exports["es_extended"]:getSharedObject()

TriggerEvent('esx_phone:registerNumber', 'taxi', 'alerte taxi', true, true)
TriggerEvent('esx_society:registerSociety', 'taxi', 'taxi', 'society_taxi', 'society_taxi', 'society_taxi',
    { type = 'public' })



local taxiAnnounceCooldown = 0
local ANNOUNCE_COOLDOWN_MS = 15000


RegisterNetEvent('taxi:open', function()
    local src = source
    local xPlayer = ESX.GetPlayerFromId(src)
    if not xPlayer or xPlayer.job.name ~= 'taxi' then return end

    local now = GetGameTimer()
    if now < taxiAnnounceCooldown then return end
    taxiAnnounceCooldown = now + ANNOUNCE_COOLDOWN_MS

    TriggerClientEvent('esx:showAdvancedNotification', -1, 'Taxi', '~b~Annonce', 'Le taxi est désormais ~g~Ouvert~s~!',
        'CHAR_TAXI', 8)
end)

RegisterNetEvent('taxi:close', function()
    local src = source
    local xPlayer = ESX.GetPlayerFromId(src)
    if not xPlayer or xPlayer.job.name ~= 'taxi' then return end

    local now = GetGameTimer()
    if now < taxiAnnounceCooldown then return end
    taxiAnnounceCooldown = now + ANNOUNCE_COOLDOWN_MS

    TriggerClientEvent('esx:showAdvancedNotification', -1, 'Taxi', '~b~Annonce', 'Le taxi est désormais ~b~Fermé~s~!',
        'CHAR_TAXI', 8)
end)

-- Finish mission protection
local FINISH_COOLDOWN_MS    = 5000
local FINISH_WINDOW_MS      = 60000
local FINISH_MAX_PER_WINDOW = 10
local finish_state          = {}

RegisterNetEvent("taxi:FinishMission", function(bonus)
    local bonus = 0
    local src = source
    local now = GetGameTimer()

    local xPlayer = ESX.GetPlayerFromId(src)
    if not xPlayer then return end
    if not (xPlayer.job and xPlayer.job.name == "taxi") then return end

    local st = finish_state[src]
    if not st then
        st = { last = 0, window_start = now, count = 0 }
        finish_state[src] = st
    end

    if (now - st.last) < FINISH_COOLDOWN_MS then
        return
    end

    if (now - st.window_start) > FINISH_WINDOW_MS then
        st.window_start = now
        st.count = 0
    end

    st.count = st.count + 1
    st.last = now

    if st.count > FINISH_MAX_PER_WINDOW then
        TriggerEvent("AC:Violations", 24, ("Event taxi:FinishMission flood count:%d"):format(st.count), src)
        return
    end

    local gain = math.random(100, 150)
    if bonus and type(bonus) == 'number' and bonus > 0 then
        gain = math.floor(bonus)
    end

    xPlayer.addAccountMoney('bank', gain)

    TriggerEvent('esx_addonaccount:getSharedAccount', 'society_taxi', function(account)
        if account then
            account.addMoney(gain * 2)
        else
            print("[Taxi] Error: Society account 'society_taxi' not found during FinishMission.")
        end
    end)

    TriggerClientEvent("esx:showNotification", src,
        ("Vous avez terminé votre mission.\nGain: ~g~%d~s~€\nGain entreprise: ~g~%d~s~€"):format(gain, gain * 2)
    )
end)

AddEventHandler('playerDropped', function()
    finish_state[source] = nil
end)

RegisterNetEvent('taxi:personnalise', function(msg)
    local src = source
    local xPlayer = ESX.GetPlayerFromId(src)
    if not xPlayer or xPlayer.job.name ~= 'taxi' then return end

    local now = GetGameTimer()
    if now < taxiAnnounceCooldown then
        TriggerClientEvent("esx:showNotification", src, "~r~Veuillez patienter avant de refaire une annonce.")
        return
    end
    taxiAnnounceCooldown = now + ANNOUNCE_COOLDOWN_MS

    TriggerClientEvent('esx:showAdvancedNotification', -1, 'Taxi', '~b~Annonce:~s~ ' .. xPlayer.getName(), msg,
        'CHAR_TAXI',
        8)
end)
