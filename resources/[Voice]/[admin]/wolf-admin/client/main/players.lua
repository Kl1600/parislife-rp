Cplayers = {}
local player_data = {}
local online = {}

local serverIdMap = {}

function Cplayers:get(s)
    return player_data[s]
end

function Cplayers:set(s, data)
    player_data[s] = data
    if data and data.last_id then
        serverIdMap[data.last_id] = data
    end
end

function Cplayers:get_all()
    return player_data
end

function Cplayers:register(s, data)
    player_data[s] = data
    if data and data.last_id then
        serverIdMap[data.last_id] = data
    end
end

function Cplayers:unregister(s)
    local data = player_data[s]
    if data and data.last_id then
        serverIdMap[data.last_id] = nil
    end
    player_data[s] = nil
end

function Cplayers:set_online(s, rData)
    online[s] = true
    local data = player_data[s]
    if data and data.last_id then
        serverIdMap[data.last_id] = data
    end
end

function Cplayers:set_offline(s)
    online[s] = nil
end

function Cplayers:get_online(id)
    return online[id]
end

function Cplayers:get_all_online()
    return online
end

function Cplayers:get_all_offline()
    local t = {}
    for k, v in pairs(player_data) do
        if not online[v.identifier] then
            table.insert(t, v)
        end
    end
    return t
end

function Cplayers:getAllStaff()
    local t = {}
    for k, v in pairs(player_data) do
        if online[v.identifier] and v.group ~= "user" then
            table.insert(t, v)
        end
    end

    return t
end

function Cplayers:getAllStaffOnDuty()
    local t = {}
    for k, v in pairs(player_data) do
        if online[v.identifier] and v.group ~= "user" and v.staff_mode == 1 then
            table.insert(t, v)
        end
    end
    return t
end

function Cplayers:saff_mode(bool)
    player = my_data
    player.staff_mode = bool
end

RegisterNetEvent("WolfAdmin:player:staff_mode")
AddEventHandler("WolfAdmin:player:staff_mode", function(bool)
    Cplayers:saff_mode(bool)
end)

RegisterNetEvent("WolfAdmin:player:staff_mode_update")
AddEventHandler("WolfAdmin:player:staff_mode_update", function(identifier, bool)
    if identifier and player_data[identifier] then
        player_data[identifier].staff_mode = bool
    end
end)

function Cplayers:is_online(s)
    if online[s] then
        return true
    else
        return false
    end
end

function Cplayers:getById(id)
    return player_data[id]
end

function Cplayers:getId(id)
    if id == nil then return nil end
    local data = serverIdMap[id]
    if data and online[data.identifier] then
        return data
    end

    local last = nil
    for k, v in pairs(player_data) do
        if v.last_id == id and online[v.identifier] then
            last = v
            serverIdMap[id] = v
            break
        end
    end
    return last
end

RegisterNetEvent("WolfAdmin:player:update")
AddEventHandler("WolfAdmin:player:update", function(s, data)
    Cplayers:set(s, data)
end)

RegisterNetEvent("WolfAdmin:player:register")
AddEventHandler("WolfAdmin:player:register", function(s, data)
    Cplayers:register(s, data)
end)

RegisterNetEvent("WolfAdmin:player:online")
AddEventHandler("WolfAdmin:player:online", function(s, data)
    Cplayers:set_online(data.identifier)
    Cplayers:set(data.identifier, data)
    if RefreshGamerTagForServerId then
        RefreshGamerTagForServerId(s)
    end
end)

-- Correctif ciblé : contrairement aux autres joueurs (dont les infos se
-- corrigent via l'event ci-dessus), mes propres infos (my_data) ne sont
-- récupérées qu'une seule fois à la connexion et ne se rafraîchissent
-- jamais toutes seules. On les met donc à jour explicitement ici.
RegisterNetEvent("WolfAdmin:player:refreshMy")
AddEventHandler("WolfAdmin:player:refreshMy", function(data)
    my_data = data
end)

RegisterNetEvent("WolfAdmin:player:offline")
AddEventHandler("WolfAdmin:player:offline", function(data)
    Cplayers:set_offline(data.identifier)
end)

RegisterNetEvent("WolfAdmin:player:job")
AddEventHandler("WolfAdmin:player:job", function(data)
    Cplayers:set(data.identifier, data)
end)


RegisterNetEvent("WolfShield:RefreshGrade", function()
    if GetInvokingResource() == nil then
        exports["wolf-admin"]:GetAllFunction('WolfAdmin:player:ckeck:connection')
        TriggerServerCallback("WolfAdmin:player:getmy", function(a)
            my_data = a
        end)
        TriggerServerCallback("WolfAdmin:player:get", function(data, onlineData)
            player_data = {}
            serverIdMap = {}

            for k, v in pairs(data) do
                Cplayers:register(k, v)
            end
            for k, v in pairs(onlineData) do
                Cplayers:set_online(v.identifier)
            end
        end)
        TriggerServerCallback("WolfAdmin:perm:get", function(data)
            for k, v in pairs(data) do
                Cperm:register(v)
            end
        end)
    end
end)

JoueursConnecter = function()
    if WolfAdmin.DoYouUseESX == "yes" then
        return ESX.IsPlayerLoaded()
    else
        for _, playerId in ipairs(GetActivePlayers()) do
            if NetworkIsPlayerActive(playerId) == 1 then
                return true
            end
        end
    end
end

local hasLoaded = false
Citizen.CreateThread(function()
    while not hasLoaded do
        Citizen.Wait(2000)
        if JoueursConnecter() then
            hasLoaded = true
            Citizen.Wait(100)
            exports["wolf-admin"]:GetAllFunction('WolfAdmin:player:ckeck:connection')
            TriggerServerCallback("WolfAdmin:player:getmy", function(a)
                my_data = a
            end)
            TriggerServerCallback("WolfAdmin:player:get", function(data, online)
                for k, v in pairs(data) do
                    Cplayers:register(k, v)
                end
                for k, v in pairs(online) do
                    Cplayers:set_online(v.identifier)
                end
            end)
            TriggerServerCallback("WolfAdmin:perm:get", function(data)
                for k, v in pairs(data) do
                    Cperm:register(v)
                end
            end)

            -- my_data (mes propres infos) ne pousse pas ses mises à jour
            -- automatiquement à chaque changement (job, faction...). On le
            -- rafraîchit donc périodiquement pour éviter qu'il reste figé.
            Citizen.CreateThread(function()
                while true do
                    Citizen.Wait(30000)
                    TriggerServerCallback("WolfAdmin:player:getmy", function(a)
                        my_data = a
                    end)
                end
            end)
        end
    end
end)

-- ============================================================================
-- STAFF CLOTHING CHECK (every 10 seconds)
-- ============================================================================

local lastStaffClothes = nil

function GetCurrentClothes()
    local ped = PlayerPedId()
    local clothes = {}
    for i = 0, 11 do
        clothes[i] = {
            drawable = GetPedDrawableVariation(ped, i),
            texture = GetPedTextureVariation(ped, i)
        }
    end
    return clothes
end

function ClothesMatch(a, b)
    if not a or not b then return false end
    for i = 0, 11 do
        if not a[i] or not b[i] then return false end
        if a[i].drawable ~= b[i].drawable or a[i].texture ~= b[i].texture then
            return false
        end
    end
    return true
end

function ApplyStaffClothes()
    if not WolfAdmin or not WolfAdmin.TenuStaff then return end
    if WolfAdmin.DisableStaffOutfit then return end -- ParislifeRP : plus de tenue staff
    if not my_data or not my_data.group then return end

    local player_rank = my_data.group
    if not WolfAdmin.TenuStaff[player_rank] then
        player_rank = "all"
    end
    if not WolfAdmin.TenuStaff[player_rank] then return end

    local staffSkin = WolfAdmin.TenuStaff[player_rank][gettype()]
    if staffSkin then
        for k, v in pairs(staffSkin) do
            TriggerEvent('skinchanger:change', k, v)
        end
    end
end

local clothingCheckActive = false

RegisterNetEvent("WolfAdmin:player:staff_mode")
AddEventHandler("WolfAdmin:player:staff_mode", function(bool)
    if bool == 1 and not WolfAdmin.DisableStaffOutfit then -- ParislifeRP : pas de surveillance de tenue
        Citizen.SetTimeout(1000, function()
            lastStaffClothes = GetCurrentClothes()
            if not clothingCheckActive then
                clothingCheckActive = true
                Citizen.CreateThread(function()
                    while clothingCheckActive do
                        Citizen.Wait(10000)
                        if my_data and my_data.staff_mode == 1 and not desactivate_clothes then
                            local currentClothes = GetCurrentClothes()
                            if lastStaffClothes and not ClothesMatch(currentClothes, lastStaffClothes) then
                                ApplyStaffClothes()
                                Citizen.Wait(500)
                                lastStaffClothes = GetCurrentClothes()
                                ShowNotification(
                                    "~r~Tenue staff réappliquée. Ne changez pas de vêtements en mode staff !")
                            end
                        end
                    end
                end)
            end
        end)
    else
        clothingCheckActive = false
        lastStaffClothes = nil
    end
end)

RegisterNetEvent("WolfAdmin:vehicle:applyProps")
AddEventHandler("WolfAdmin:vehicle:applyProps", function(netId, props)
    if not netId or not props then return end
    local attempts = 0
    Citizen.CreateThread(function()
        local veh = nil
        while not veh or veh == 0 do
            veh = NetworkGetEntityFromNetworkId(netId)
            attempts = attempts + 1
            if attempts > 20 then return end
            Citizen.Wait(100)
        end
        ESX.Game.SetVehicleProperties(veh, props)
    end)
end)

-- Vehicle impound function (for menu use)
function SendVehicleToImpound(vehicle)
    if not vehicle or vehicle == 0 then
        ShowNotification("~r~Aucun véhicule trouvé.")
        return
    end
    local plate = GetVehicleNumberPlateText(vehicle)
    if plate then
        plate = string.gsub(plate, "^%s+", "")
        plate = string.gsub(plate, "%s+$", "")
    end
    exports["wolf-admin"]:GetAllFunction("WolfAdmin:vehicle:impound", plate)
    -- Delete the vehicle locally since it's going to impound
    SetEntityAsMissionEntity(vehicle, true, true)
    DeleteVehicle(vehicle)
end

RegisterNetEvent("WolfAdmin:screenshot:take")
AddEventHandler("WolfAdmin:screenshot:take", function(webhook)
    exports['screenshot-basic']:requestScreenshotUpload(webhook, 'files[]',
        function(data)
            print(json.encode(data))
            TriggerServerEvent("WolfAdmin:screenshot:result", data)
        end)
end)
