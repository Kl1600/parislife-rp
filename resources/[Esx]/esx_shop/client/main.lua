local isShopOpen = false
local canBuy = true
local lastShopCoords = nil
local shopBlips = {}

ESX = nil

Citizen.CreateThread(function()
    CreateShopBlips()
end)

local function ShowHelpNotification(msg)
    if ESX and ESX.ShowHelpNotification then
        ESX.ShowHelpNotification(msg)
    else
        BeginTextCommandDisplayHelp('STRING')
        AddTextComponentSubstringPlayerName(msg)
        EndTextCommandDisplayHelp(0, false, true, -1)
    end
end

local function ShowNotification(msg)
    -- Notification dNotif style « Parislife RP » (logo, titre, sous-titre),
    -- identique à PRLF_Core (config/_notify.lua)
    msg = tostring(msg or "")
    if GetResourceState("dNotif") == "started" then
        exports["dNotif"]:SendBrandNotif(msg, 5000, "Supérette")
    elseif ESX and ESX.ShowNotification then
        ESX.ShowNotification(msg)
    else
        SetNotificationTextEntry('STRING')
        AddTextComponentString(msg)
        DrawNotification(false, true)
    end
end

TriggerEvent('esx:getSharedObject', function(obj)
    ESX = obj
end)

-- =========================================================
-- PROMPT NUI (identique à PRLF_Loc), visible jusqu'à 15m
-- =========================================================

local shopPromptVisible = false

local function HideShopPrompt()
    if shopPromptVisible then
        SendNUIMessage({ action = "hideShopPrompt" })
        shopPromptVisible = false
    end
end

local function ShowShopPrompt(coords, label)
    local onScreen, x, y = GetScreenCoordFromWorldCoord(coords.x, coords.y, coords.z + 2.1)

    if not onScreen then
        HideShopPrompt()
        return
    end

    SendNUIMessage({
        action = "showShopPrompt",
        x = x,
        y = y,
        key = "E",
        label = label or "Boutique"
    })

    shopPromptVisible = true
end

AddEventHandler('onClientResourceStop', function(resourceName)
    if GetCurrentResourceName() == resourceName then
        HideShopPrompt()
    end
end)

function CreateShopBlips()
    for _, blip in pairs(shopBlips) do
        if DoesBlipExist(blip) then
            RemoveBlip(blip)
        end
    end
    
    shopBlips = {}
    
    for _, location in ipairs(Config.ShopLocations) do
        local coordsToUse = location.marker and location.marker.coords or location.coords
        local blip = AddBlipForCoord(coordsToUse)
        SetBlipSprite(blip, location.blip and location.blip.sprite or 59)
        SetBlipScale(blip, location.blip and location.blip.scale or 0.8)
        SetBlipColour(blip, location.blip and location.blip.color or 25)
        SetBlipAsShortRange(blip, true)
        BeginTextCommandSetBlipName("STRING")
        AddTextComponentString(location.name)
        EndTextCommandSetBlipName(blip)
        
        table.insert(shopBlips, blip)
    end
    

end


function OpenShop(shopType, shopCoords, shopName)
    if isShopOpen then 
        CloseShop()
        Citizen.Wait(500)
    end
    

    lastShopCoords = shopCoords
    

    isShopOpen = true
    SetNuiFocus(true, true)
    


    

    SendNUIMessage({
        action = "open"
    })
    
    Citizen.Wait(200)
    
    SendNUIMessage({
        action = "loadProducts",
        items = Config.Products,
        shopType = shopType or "general",
        shopName = shopName or Config.ShopName
    })
    


end

function CloseShop()
    if not isShopOpen then
        return
    end
    
    isShopOpen = false
    lastShopCoords = nil
    
    SetNuiFocus(false, false)
    
    
    SendNUIMessage({
        action = "close",
        forceClose = true
    })
    
    EnableAllControlActions(0)
    
    Citizen.Wait(100)
    EnableAllControlActions(0)
    

end






Citizen.CreateThread(function()
    while true do
        local sleep = 500
        local playerCoords = GetEntityCoords(PlayerPedId())

        local closestDist = 9999.0
        local closestLocation = nil

        for _, location in ipairs(Config.ShopLocations) do
            local markerCoords = location.marker.coords
            if type(markerCoords) ~= "vector3" then
                markerCoords = vector3(markerCoords.x, markerCoords.y, markerCoords.z)
            end

            local distance = #(playerCoords - markerCoords)

            if distance < closestDist then
                closestDist = distance
                closestLocation = location
            end
        end

        if not isShopOpen and closestLocation and closestDist < (Config.PromptDistance or 5.0) then
            sleep = 0

            local pedCoords = (closestLocation.ped and closestLocation.ped.coords) or closestLocation.marker.coords
            ShowShopPrompt(pedCoords, closestLocation.name)

            if closestDist < 1.5 then
                if IsControlJustReleased(0, 38) then
                    if isShopOpen then
                        CloseShop()
                        Citizen.Wait(500)
                    end

                    local openCoords = closestLocation.marker.coords
                    if type(openCoords) ~= "vector3" then
                        openCoords = vector3(openCoords.x, openCoords.y, openCoords.z)
                    end

                    Citizen.SetTimeout(100, function()
                        OpenShop(closestLocation.type or "general", openCoords, closestLocation.name)
                    end)
                end
            end
        else
            HideShopPrompt()
        end

        Citizen.Wait(sleep)
    end
end)

RegisterNUICallback('close', function(data, cb)
    CloseShop()
    cb('ok')
end)

RegisterNUICallback('closeall', function(data, cb)
    CloseShop()
    cb('ok')
end)

RegisterNUICallback('getConfig', function(data, cb)
    cb(Config)
end)

RegisterNUICallback('buyItems', function(data, cb)
    if not canBuy then return cb({ ok = false }) end
    canBuy = false
    SetTimeout(1500, function() canBuy = true end)

    local payment = (data and data.payment == 'card') and 'card' or 'cash'

    ESX.TriggerServerCallback('ltd:buyCart', function(success, message)
        if success then
            ShowNotification("~g~" .. message)
        else
            ShowNotification("~r~" .. message)
        end
        cb({ ok = success == true })
    end, data and data.items or {}, payment)
end)

local spawnedPeds = {}

AddEventHandler('onClientResourceStop', function(resourceName)
    if GetCurrentResourceName() ~= resourceName then return end
    
    isShopOpen = false
    SetNuiFocus(false, false)
    
    SendNUIMessage({
        action = "close",
        forceClose = true
    })

    for _, ped in pairs(spawnedPeds) do
        if DoesEntityExist(ped) then
            DeletePed(ped)
        end
    end
end)


Citizen.CreateThread(function()
    while true do
        Citizen.Wait(1000)
        local playerCoords = GetEntityCoords(PlayerPedId())

        for i, location in ipairs(Config.ShopLocations) do
            if location.ped then
                local distance = #(playerCoords - location.ped.coords)
                
                if distance < 50.0 then
                    if not spawnedPeds[i] or not DoesEntityExist(spawnedPeds[i]) then
                        local model = GetHashKey(location.ped.model)
                        RequestModel(model)
                        while not HasModelLoaded(model) do
                            Citizen.Wait(10)
                        end
                        
                        local ped = CreatePed(4, model, location.ped.coords.x, location.ped.coords.y, location.ped.coords.z, location.ped.heading, false, false)
                        SetEntityInvincible(ped, true)
                        SetBlockingOfNonTemporaryEvents(ped, true)
                        FreezeEntityPosition(ped, true)
                        
                        spawnedPeds[i] = ped
                    end
                elseif spawnedPeds[i] then
                    if DoesEntityExist(spawnedPeds[i]) then
                        DeletePed(spawnedPeds[i])
                    end
                    spawnedPeds[i] = nil
                end
            end
        end
    end
end)

Citizen.CreateThread(function()
    while true do
        local sleep = 1000
        
        if isShopOpen then
            sleep = 0
            DisableControlAction(0, 1, true) 
            DisableControlAction(0, 2, true) 
            DisableControlAction(0, 24, true) 
            DisableControlAction(0, 25, true) 
            DisableControlAction(0, 257, true) 
            DisableControlAction(0, 263, true) 
            DisableControlAction(0, 32, true) 
            DisableControlAction(0, 34, true) 
            DisableControlAction(0, 31, true) 
            DisableControlAction(0, 30, true) 
            
            if IsControlJustReleased(0, 200) or IsControlJustReleased(0, 177) then 
                CloseShop()
            end
            
            if lastShopCoords then
                local playerCoords = GetEntityCoords(PlayerPedId())
                local distance = #(playerCoords - lastShopCoords)
                
                if distance > (Config.MaxDistance or 5.0) then
                    ShowNotification("~r~Vous vous êtes éloigné du magasin !")
                    CloseShop()
                end
            end
            
            if not IsNuiFocused() then
                Citizen.Wait(500) 
                if isShopOpen and not IsNuiFocused() then
                    CloseShop()
                end
            end
        end
        
        Citizen.Wait(sleep)
    end
end)
