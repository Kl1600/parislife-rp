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

-- ParislifeRP : prise en charge du client PNJ (position relevée côté serveur, pas envoyée par le client)
local TAXI_MIN_FARE   = 80    -- prix minimum d'une course
local TAXI_MAX_FARE   = 500   -- prix maximum d'une course
local TAXI_PER_METER  = 0.10  -- euros par mètre parcouru (à vol d'oiseau, prise en charge -> dépose)
local TAXI_MAX_SPEED  = 70.0  -- m/s : au-delà la distance est plafonnée (anti téléportation)
local taxi_pickup     = {}

RegisterNetEvent("taxi:MissionPickup", function()
    local src = source
    local xPlayer = ESX.GetPlayerFromId(src)
    if not xPlayer or not (xPlayer.job and xPlayer.job.name == "taxi") then return end
    local ped = GetPlayerPed(src)
    if not ped or ped == 0 then return end
    taxi_pickup[src] = { coords = GetEntityCoords(ped), time = GetGameTimer() }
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

    -- ParislifeRP : prix de la course selon la distance (80 à 500 €), 100 % pour l'entreprise
    local gain = TAXI_MIN_FARE
    local pick = taxi_pickup[src]
    taxi_pickup[src] = nil
    local ped = GetPlayerPed(src)
    if pick and ped and ped ~= 0 then
        local dist = #(GetEntityCoords(ped) - pick.coords)
        local maxDist = ((now - pick.time) / 1000.0) * TAXI_MAX_SPEED
        if dist > maxDist then dist = maxDist end
        gain = math.floor(TAXI_MIN_FARE + dist * TAXI_PER_METER + 0.5)
    end
    if gain < TAXI_MIN_FARE then gain = TAXI_MIN_FARE end
    if gain > TAXI_MAX_FARE then gain = TAXI_MAX_FARE end

    TriggerEvent('esx_addonaccount:getSharedAccount', 'society_taxi', function(account)
        if account then
            account.addMoney(gain)
        else
            print("[Taxi] Error: Society account 'society_taxi' not found during FinishMission.")
        end
    end)

    TriggerClientEvent("esx:showNotification", src,
        ("Course terminée.\nGain entreprise: ~g~%d~s~€"):format(gain)
    )
end)

AddEventHandler('playerDropped', function()
    finish_state[source] = nil
    taxi_pickup[source] = nil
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
