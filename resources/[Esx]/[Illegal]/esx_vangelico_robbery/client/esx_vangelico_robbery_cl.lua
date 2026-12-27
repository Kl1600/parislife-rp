local holdingup = false
local store = ""
local blipRobbery = nil
local vetrineRotte = 0 

local vetrine = {
    {x = 147.085, y = -1048.612, z = 29.346, heading = 70.326, isOpen = false},
    {x = -626.735, y = -238.545, z = 38.057, heading = 214.907, isOpen = false},
    {x = -625.697, y = -237.877, z = 38.057, heading = 217.311, isOpen = false},
    {x = -626.825, y = -235.347, z = 38.057, heading = 33.745, isOpen = false},
    {x = -625.77, y = -234.563, z = 38.057, heading = 33.572, isOpen = false},
    {x = -627.957, y = -233.918, z = 38.057, heading = 215.214, isOpen = false},
    {x = -626.971, y = -233.134, z = 38.057, heading = 215.532, isOpen = false},
    {x = -624.433, y = -231.161, z = 38.057, heading = 305.159, isOpen = false},
    {x = -623.045, y = -232.969, z = 38.057, heading = 303.496, isOpen = false},
    {x = -620.265, y = -234.502, z = 38.057, heading = 217.504, isOpen = false},
    {x = -619.225, y = -233.677, z = 38.057, heading = 213.35, isOpen = false},
    {x = -620.025, y = -233.354, z = 38.057, heading = 34.18, isOpen = false},
    {x = -617.487, y = -230.605, z = 38.057, heading = 309.177, isOpen = false},
    {x = -618.304, y = -229.481, z = 38.057, heading = 304.243, isOpen = false},
    {x = -619.741, y = -230.32, z = 38.057, heading = 124.283, isOpen = false},
    {x = -619.686, y = -227.753, z = 38.057, heading = 305.245, isOpen = false},
    {x = -620.481, y = -226.59, z = 38.057, heading = 304.677, isOpen = false},
    {x = -621.098, y = -228.495, z = 38.057, heading = 127.046, isOpen = false},
    {x = -623.855, y = -227.051, z = 38.057, heading = 38.605, isOpen = false},
    {x = -624.977, y = -227.884, z = 38.057, heading = 48.847, isOpen = false},
    {x = -624.056, y = -228.228, z = 38.057, heading = 216.443, isOpen = false},
}

ESX = exports["es_extended"]:getSharedObject()

-- Affichage de texte en 3D
function DrawText3D(x, y, z, text, scale)
    local onScreen, _x, _y = World3dToScreen2d(x, y, z)
    SetTextScale(scale, scale)
    SetTextFont(4)
    SetTextProportional(1)
    SetTextEntry("STRING")
    SetTextCentre(1)
    SetTextColour(255, 255, 255, 215)
    AddTextComponentString(text)
    DrawText(_x, _y)
end

-- Affichage d'un message d'aide
function DisplayHelpText(str)
    SetTextComponentFormat("STRING")
    AddTextComponentString(str)
    DisplayHelpTextFromStringLabel(0, 0, 1, -1)
end

RegisterNetEvent("mt:missiontext")
AddEventHandler("mt:missiontext", function(text, time)
    ClearPrints()
    SetTextEntry_2("STRING")
    AddTextComponentString(text)
    DrawSubtitleTimed(time, 1)
end)

function loadAnimDict(dict)
    while not HasAnimDictLoaded(dict) do
        RequestAnimDict(dict)
        Citizen.Wait(5)
    end
end

-- Gestion des événements de casse
RegisterNetEvent('esx_vangelico_robbery:currentlyrobbing')
AddEventHandler('esx_vangelico_robbery:currentlyrobbing', function(robb)
    holdingup = true
    store = robb
end)

RegisterNetEvent('esx_vangelico_robbery:killblip')
AddEventHandler('esx_vangelico_robbery:killblip', function()
    RemoveBlip(blipRobbery)
end)

RegisterNetEvent('esx_vangelico_robbery:setblip')
AddEventHandler('esx_vangelico_robbery:setblip', function(position)
    blipRobbery = AddBlipForCoord(position.x, position.y, position.z)
    SetBlipSprite(blipRobbery, 617)
    SetBlipScale(blipRobbery, 2.0)
    SetBlipColour(blipRobbery, 3)
    PulseBlip(blipRobbery)
end)

RegisterNetEvent('esx_vangelico_robbery:toofarlocal')
AddEventHandler('esx_vangelico_robbery:toofarlocal', function(robb)
    holdingup = false
    robbingName = ""
    incircle = false
end)

RegisterNetEvent('esx_vangelico_robbery:robberycomplete')
AddEventHandler('esx_vangelico_robbery:robberycomplete', function(robb)
    holdingup = false
    ESX.ShowNotification(_U('robbery_complete'))
    store = ""
    incircle = false
end)

Citizen.CreateThread(function()
    for k, v in pairs(Stores) do
        local ve = v.position
        local blip = AddBlipForCoord(ve.x, ve.y, ve.z)
        SetBlipSprite(blip, 617)
        SetBlipScale(blip, 0.8)
        SetBlipColour(blip, 1) 
        SetBlipAsShortRange(blip, true)
        BeginTextCommandSetBlipName("STRING")
        AddTextComponentString(_U('shop_robbery'))
        EndTextCommandSetBlipName(blip)
    end
end)


local animazione = false
local incircle = false
local soundid = GetSoundId()

function drawTxt(x, y, scale, text, red, green, blue, alpha)
    SetTextFont(4)
    SetTextProportional(1)
    SetTextScale(0.64, 0.64)
    SetTextColour(red, green, blue, alpha)
    SetTextDropShadow(0, 0, 0, 0, 255)
    SetTextEdge(1, 0, 0, 0, 255)
    SetTextDropShadow()
    SetTextOutline()
    SetTextEntry("STRING")
    AddTextComponentString(text)
    DrawText(0.155, 0.935)
end

local borsa = nil

AddEventHandler('skinchanger:loadSkin', function(skin)
    borsa = skin and skin['bags_1'] or nil
end)

RegisterNetEvent('esx:playerLoaded', function()
    TriggerEvent('skinchanger:getSkin', function(skin)
        borsa = skin and skin['bags_1'] or nil
    end)
end)

function attemptRobbery(storeIndex, pos2)
    ESX.TriggerServerCallback('esx_vangelico_robbery:conteggio', function(CopsConnected)
        if CopsConnected >= Config.RequiredCopsRob then
       --     ESX.TriggerServerCallback('ryzeVangelico:getItemAmount', function(quantity)
           --     if quantity >= 1 then
                    TriggerServerEvent('esx_vangelico_robbery:rob', storeIndex)
                    PlaySoundFromCoord(soundid, "VEHICLES_HORNS_AMBULANCE_WARNING", pos2.x, pos2.y, pos2.z)
             --   else
               --     ESX.ShowNotification("~r~Il faut avoir une carte de bijouterie !")
                --end
         --   end, "cartebijouterie")
        else
            ESX.ShowNotification("~r~Il dois y avoir minimum ~b~" .. Config.RequiredCopsRob .. "~r~ policier présent en ville!")
        end
    end)
end

-- Thread principal de gestion du casse
Citizen.CreateThread(function()
    while true do
        local sleep = 1500
        local playerPed = PlayerPedId()
        local pos = GetEntityCoords(playerPed, true)

        for k, v in pairs(Stores) do
            local pos2 = v.position
            local dist = #(vector3(pos.x, pos.y, pos.z) - vector3(pos2.x, pos2.y, pos2.z))
            if dist < 15.0 then
                sleep = 0
                if not holdingup then
                    DrawMarker(27, pos2.x, pos2.y, pos2.z - 0.9, 0, 0, 0, 0, 0, 0, 2.001, 2.0001, 0.5001, 255, 0, 0, 200, 0, 0, 0, 0)
					if dist < 2.0 then
						RageUI.Text({ message = "Tirer en l'air pour commencer le casse!", time_display = 1 })
						if IsPedShooting(playerPed) then
							if Config.NeedBag then
								if borsa == 40 or borsa == 41 or borsa == 44 or borsa == 45 then
									attemptRobbery(k, pos2)
								else
									ESX.ShowNotification("Tu as besoin d'un sac pour faire ce casse !")
								end
							else
								attemptRobbery(k, pos2)
							end
						end
					end
                end
            end
        end

        if holdingup then
            sleep = 0
            drawTxt(0.3, 1.4, 0.45, _U('smash_case') .. ' :~r~ ' .. vetrineRotte .. '/' .. Config.MaxWindows, 185, 185, 185, 255)
            for i, v in pairs(vetrine) do
                local distVetrina = GetDistanceBetweenCoords(pos, v.x, v.y, v.z, true)
                if distVetrina < 10.0 and not v.isOpen and Config.EnableMarker then
                    DrawMarker(20, v.x, v.y, v.z, 0, 0, 0, 0, 0, 0, 0.5, 0.5, 0.5, 255, 0, 0, 200, 1, 1, 0, 0)
                end
                if distVetrina < 0.75 and not v.isOpen then
                    ESX.ShowHelpNotification("Appuyez sur ~INPUT_CONTEXT~ pour voler les bijoux")
                    if IsControlJustPressed(0, 38) then
                        animazione = true
                        SetEntityCoords(playerPed, v.x, v.y, v.z - 0.95)
                        SetEntityHeading(playerPed, v.heading)
                        v.isOpen = true
                        PlaySoundFromCoord(-1, "Glass_Smash", v.x, v.y, v.z, "", 0, 0, 0)
                        if not HasNamedPtfxAssetLoaded("scr_jewelheist") then
                            RequestNamedPtfxAsset("scr_jewelheist")
                        end
                        while not HasNamedPtfxAssetLoaded("scr_jewelheist") do
                            Citizen.Wait(0)
                        end
                        SetPtfxAssetNextCall("scr_jewelheist")
                        StartParticleFxLoopedAtCoord("scr_jewel_cab_smash", v.x, v.y, v.z, 0.0, 0.0, 0.0, 1.0, false, false, false, false)
                        loadAnimDict("missheist_jewel")
                        TaskPlayAnim(playerPed, "missheist_jewel", "smash_case", 8.0, 1.0, -1, 2, 0, 0, 0, 0)
                        TriggerEvent("mt:missiontext", _U('collectinprogress'), 3000)
                        DrawSubtitleTimed(5000, 1)
                        Citizen.Wait(5000)
                        ClearPedTasksImmediately(playerPed)
                        TriggerServerEvent('esx_vangelico_robbery:gioielli')
                        PlaySound(-1, "PICK_UP", "HUD_FRONTEND_DEFAULT_SOUNDSET", 0, 0, 1)
                        vetrineRotte = vetrineRotte + 1
                        animazione = false
                        if vetrineRotte == Config.MaxWindows then
                            for i, v in pairs(vetrine) do
                                v.isOpen = false
                            end
                            vetrineRotte = 0
                            TriggerServerEvent('esx_vangelico_robbery:endrob', store)
                            ESX.ShowNotification(_U('lester'))
                            TriggerEvent('lester:createBlip', -1100.75, 2722.53, 17.800, 30.413)
                            SetNewWaypoint(-1100.75, 2722.53)
                            holdingup = false
                            StopSound(soundid)
                        end
                    end
                end	
            end

            local storePos = Stores[store] and Stores[store].position
            if storePos and #(GetEntityCoords(playerPed) - vector3(-622.566, -230.183, 38.057)) > 20.0 then
                TriggerServerEvent('esx_vangelico_robbery:toofar', store)
                holdingup = false
                for i, v in pairs(vetrine) do
                    v.isOpen = false
                end
                vetrineRotte = 0
                StopSound(soundid)
            end
        end

        Citizen.Wait(sleep)
    end
end)

-- Thread pour maintenir l'animation pendant le casse
Citizen.CreateThread(function()
    while true do
        local sleep = 1000
        if animazione then
            sleep = 1 -- animation active → vérification rapide
            if not IsEntityPlayingAnim(PlayerPedId(), 'missheist_jewel', 'smash_case', 3) then
                TaskPlayAnim(PlayerPedId(), 'missheist_jewel', 'smash_case', 8.0, 8.0, -1, 17, 1, false, false, false)
            end
        end
        Citizen.Wait(sleep)
    end
end)


-- Création du blip pour la vente via Lester
RegisterNetEvent("lester:createBlip")
AddEventHandler("lester:createBlip", function(type, x, y, z)
    local blip = AddBlipForCoord(x, y, z)
    SetBlipSprite(blip, type)
    SetBlipColour(blip, 1)
    SetBlipScale(blip, 0.8)
    SetBlipAsShortRange(blip, true)
    if type == 77 then
        BeginTextCommandSetBlipName("STRING")
        AddTextComponentString("Lester")
        EndTextCommandSetBlipName(blip)
    end
end)

local blipSell = false
Citizen.CreateThread(function()
    while true do
        local sleep = 1500
        local playerPed = PlayerPedId()
        local coords = GetEntityCoords(playerPed)
        local sellPoint = vector3(-1100.75, 2722.53, 17.800)

        if #(coords - sellPoint) <= 10 and not blipSell then
            sleep = 0
            if #(coords - vector3(-1100.75, 2722.53, 18.800)) < 1.0 then
                DisplayHelpText(_U('press_to_sell'))
                if IsControlJustReleased(1, 51) then
                    blipSell = true
                    ESX.TriggerServerCallback('ryzeVangelico:getItemAmount', function(quantity)
                        if quantity >= Config.MaxJewelsSell then
                            ESX.TriggerServerCallback('esx_vangelico_robbery:conteggio', function(CopsConnected)
                                if CopsConnected >= Config.RequiredCopsSell then
                                    FreezeEntityPosition(playerPed, true)
                                    TriggerEvent('mt:missiontext', _U('goldsell'), 10000)
                                    Citizen.Wait(10000)
                                    FreezeEntityPosition(playerPed, false)
                                    TriggerServerEvent('lester:vendita')
                                    blipSell = false
                                else
                                    blipSell = false
                                    TriggerEvent('esx:showNotification', _U('copsforsell') .. Config.RequiredCopsSell .. _U('copsforsell2'))
                                end
                            end)
                        else
                            blipSell = false
                            TriggerEvent('esx:showNotification', _U('notenoughgold'))
                        end
                    end, 'jewels')
                end
            end
        end

        Citizen.Wait(sleep)
    end
end)

-- Alerte pour la police
RegisterNetEvent('ryzeJewelery:client:policeAlert')
AddEventHandler('ryzeJewelery:client:policeAlert', function(targetCoords)
    PlaySoundFrontend(-1, 'OOB_Start', 'GTAO_FM_Events_Soundset', 0) 
    exports.bulletin:SendAdvanced({
        message = '~y~Un braquage de bijouterie a été repéré près de cette position Gooo !',
        title = 'PREFECTURE',
        subject = '~b~INFO',
        icon = 'CHAR_PN',
        timeout = 10000
    })
end)
