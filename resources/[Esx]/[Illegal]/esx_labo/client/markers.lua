local inTreatment = false
local inBlanchiment = false
local blanchBusy = {} -- [k] = true tant qu'un autre joueur blanchit sur ce point
local blanchDismantledUntil = {} -- [k] = GetGameTimer() jusqu'auquel le point est démantelé

local function IsPoliceJob()
    if not ESX.PlayerData or not ESX.PlayerData.job then return false end
    for _, v in ipairs(Config.PoliceJobs or {}) do
        if ESX.PlayerData.job.name == v then return true end
    end
    return false
end

RegisterNetEvent("ryze_drugs:TreatmentAnimation")
AddEventHandler("ryze_drugs:TreatmentAnimation", function(type, heading)
    inTreatment = true
    RequestAnimDict("anim@amb@casino@valet_scenario@pose_b@") 
    while not HasAnimDictLoaded('anim@amb@casino@valet_scenario@pose_b@') do 
        Wait(100) 
    end

    local coords = GetEntityCoords(PlayerPedId())
    TaskPlayAnimAdvanced(GetPlayerPed(-1), 'anim@amb@casino@valet_scenario@pose_b@', 'base_a_m_y_vinewood_01', coords.x, coords.y, coords.z, 0.0, 0.0, heading, 1.0, 1.0, -1)
    SetEntityHeading(PlayerPedId(), heading)
    FreezeEntityPosition(PlayerPedId(), true)
    Wait(20000)
    FreezeEntityPosition(PlayerPedId(), false)
    ClearPedTasksImmediately(PlayerPedId())
    inTreatment = false
end)

function traitementAction(type)
    TriggerServerEvent("ryze_drugs:treatment", type)
end

Citizen.CreateThread(function()
    while true do
        local pCoords = GetEntityCoords(PlayerPedId())
        local OnMarker = false

        for k,v in pairs(DrugsHandler.traitement) do
            local distance = #(pCoords - v.position)
            if distance < 5.0 then
                OnMarker = true
                DrawMarker(1, v.position.x, v.position.y, v.position.z-0.97,  0, 0, 0, 0, 0, 0, 2.01, 2.01, 0.9, 255, 0, 0, 135, 0, 0, 2, 0, 0, 0, 0)                              
            end
            if not inTreatment and not inBlanchiment then
                if distance < 2.0 then
                    ESX.ShowHelpNotification("Appuyez sur ~INPUT_CONTEXT~ pour commencer a traiter (~b~"..k.."~w~)")
                    if IsControlJustPressed(1, 51) then
                        traitementAction(k)
                    end
                end
            end
        end
        if OnMarker then
            Citizen.Wait(1)
        else
            Citizen.Wait(1000)
        end
    end
end)

local currentBlanchPoint = nil

function blanchissementAction(k)
    if blanchBusy[k] then
        ESX.ShowNotification("~r~Ce point est déjà utilisé, attendez qu'il se libère.")
        return
    end

    currentBlanchPoint = k
    local v = DrugsHandler.Blanchissement[k]
    inBlanchiment = true
    SetNuiFocus(true, true)
    SendNUIMessage({
        action = "open",
        requiredMoney = v.requiredMoney,
        percent = v.percent,
    })
    TriggerServerEvent("ryze:blanchiment:requestBalance")
end

function openDismantleMenu(k)
    currentBlanchPoint = k
    local v = DrugsHandler.Blanchissement[k]
    inBlanchiment = true
    SetNuiFocus(true, true)
    SendNUIMessage({
        action = "openPolice",
        label = v.label or "Point de blanchiment",
        durationHours = Config.DismantleDurationHours or 5,
    })
    TriggerServerEvent("ryze:blanchiment:requestPoliceCount")
end

Citizen.CreateThread(function()
    while true do
        local pCoords = GetEntityCoords(PlayerPedId())
        local OnMarkerR = false
        local isPolice = IsPoliceJob()

        for k,v in pairs(DrugsHandler.Blanchissement) do
            local distance = #(pCoords - v.position)
            local busy = blanchBusy[k]
            local dismantled = blanchDismantledUntil[k] and GetGameTimer() < blanchDismantledUntil[k]

            local mc
            if dismantled then
                mc = { r = 140, g = 140, b = 140 } -- gris : point démantelé
            elseif busy then
                mc = { r = 245, g = 60, b = 60 } -- rouge : occupé
            else
                mc = v.markerColor or { r = 0, g = 255, b = 0 }
            end

            if distance < (v.visibleDist or 30.0) then
                OnMarkerR = true
                DrawMarker(1, v.position.x, v.position.y, v.position.z - 0.97, 0, 0, 0, 0, 0, 0,
                    v.markerRadius or 3.0, v.markerRadius or 3.0, 0.9,
                    mc.r, mc.g, mc.b, 160, 0, 0, 2, 0, 0, 0, 0)
            end

            if not inTreatment and not inBlanchiment then
                if distance < (v.interactDist or 2.0) then
                    if isPolice and not dismantled then
                        ESX.ShowHelpNotification("Appuyez sur ~INPUT_CONTEXT~ pour ~r~démanteler ce point~w~")
                        if IsControlJustPressed(1, 51) then
                            openDismantleMenu(k)
                        end
                    elseif dismantled then
                        local remainingH = math.ceil((blanchDismantledUntil[k] - GetGameTimer()) / 3600000)
                        ESX.ShowHelpNotification(("~r~Point démantelé par les forces de l'ordre ~w~(encore ~y~%dh~w~)"):format(remainingH))
                    elseif busy then
                        ESX.ShowHelpNotification("~r~Ce point est occupé, attendez qu'il se libère...")
                    else
                        ESX.ShowHelpNotification("Appuyez sur ~INPUT_CONTEXT~ pour ~g~démarrer le blanchiment~w~")
                        if IsControlJustPressed(1, 51) then
                            blanchissementAction(k)
                        end
                    end
                end
            end
        end

        if OnMarkerR then
            Citizen.Wait(1)
        else
            Citizen.Wait(1000)
        end
    end
end)

-- ===================== Menu NUI de blanchiment =====================
RegisterNUICallback("start", function(data, cb)
    TriggerServerEvent("ryze:blanchissementAction", currentBlanchPoint, tonumber(data.amount))
    cb({})
end)

RegisterNUICallback("close", function(data, cb)
    SetNuiFocus(false, false)
    inBlanchiment = false
    currentBlanchPoint = nil
    cb({})
end)

RegisterNUICallback("confirmDismantle", function(data, cb)
    TriggerServerEvent("ryze:blanchiment:requestDismantle", currentBlanchPoint)
    cb({})
end)

RegisterNetEvent("ryze:blanchiment:receiveBalance")
AddEventHandler("ryze:blanchiment:receiveBalance", function(amount)
    SendNUIMessage({ action = "balance", amount = amount })
end)

RegisterNetEvent("ryze:blanchiment:receivePoliceCount")
AddEventHandler("ryze:blanchiment:receivePoliceCount", function(counts, required, jobsList, total, requiredTotal)
    SendNUIMessage({
        action = "policeCount",
        counts = counts,
        required = required,
        jobsList = jobsList,
        total = total,
        requiredTotal = requiredTotal
    })
end)

RegisterNetEvent("ryze:blanchiment:setBusy")
AddEventHandler("ryze:blanchiment:setBusy", function(k, state)
    blanchBusy[k] = state
end)

RegisterNetEvent("ryze:blanchiment:setDismantled")
AddEventHandler("ryze:blanchiment:setDismantled", function(k, durationSec)
    blanchDismantledUntil[k] = GetGameTimer() + (durationSec * 1000)
end)

RegisterNetEvent("ryze:blanchiment:result")
AddEventHandler("ryze:blanchiment:result", function(success, amountOrMessage)
    if success then
        SendNUIMessage({ action = "result", success = true, amount = amountOrMessage })
    else
        SendNUIMessage({ action = "result", success = false, message = amountOrMessage })
    end
end)

RegisterNetEvent("ryze:blanchiment:dismantleStarted")
AddEventHandler("ryze:blanchiment:dismantleStarted", function()
    SendNUIMessage({ action = "dismantleStarted" })
end)

RegisterNetEvent("ryze:blanchiment:policeResult")
AddEventHandler("ryze:blanchiment:policeResult", function(success, durationOrMessage)
    if success then
        SendNUIMessage({ action = "policeResult", success = true, durationHours = durationOrMessage })
    else
        SendNUIMessage({ action = "policeResult", success = false, message = durationOrMessage })
    end
end)