local _ENV = PRLF_Core.Env("ammu") -- environnement isolé du module (évite les conflits de variables)
if not PRLF_Core.IsEnabled("ammu") then return end

ESX = nil

ESX = exports["es_extended"]:getSharedObject()

function KeyboardInput(entryTitle, textEntry, inputText, maxLength)
    AddTextEntry(entryTitle, textEntry)
    DisplayOnscreenKeyboard(1, entryTitle, '', inputText, '', '', '', maxLength)
    while UpdateOnscreenKeyboard() ~= 1 and UpdateOnscreenKeyboard() ~= 2 do Citizen.Wait(850) end
    if UpdateOnscreenKeyboard() ~= 2 then
        local result = GetOnscreenKeyboardResult()
        Citizen.Wait(500)
        return result
    else
        Citizen.Wait(850)
        return nil
    end
end

-- =====================================================================
--  Bulle « E Armurerie » au-dessus du PNJ (même style que la location)
-- =====================================================================
local promptVisible = false

local function HidePrompt()
    if promptVisible then
        SendNUIMessage({ action = "hidePrompt", id = "ammu" })
        promptVisible = false
    end
end

local function ShowPrompt(coords)
    HidePrompt()
    PRLF_Core.DrawPill(coords + vector3(0.0, 0.0, 1.15), 'E', Config.PromptLabel or 'Armurerie')
end

AddEventHandler("onResourceStop", function(res)
    if res == GetCurrentResourceName() then HidePrompt() end
end)

Citizen.CreateThread(function()
    while true do
        local sleep = 750
        local pCoords = GetEntityCoords(PlayerPedId())
        local closest, closestDist = nil, 9999.0

        for _, v in pairs(Config.Pos) do
            local d = #(v.Coords - pCoords)
            if d < closestDist then closest, closestDist = v, d end
        end

        if closest and closestDist <= (Config.PromptDistance or 15.0) and not IsAmmuMenuOpen() then
            sleep = 0
            ShowPrompt(closest.Coords)

            if closestDist <= Config.DrawDistance and IsControlJustReleased(1, 51) then
                HidePrompt()
                LoadMenuAmmu(closest.Coords)
            end
        else
            HidePrompt()
        end

        Wait(sleep)
    end
end)

if Config.ShowPed then
    Citizen.CreateThread(function()
        for k,v in pairs(Config.Pos) do 
            local hash = GetHashKey(v.Ped)
            while not HasModelLoaded(hash) do RequestModel(hash) Wait(25) end
            local ped = CreatePed("PED_TYPE_CIVFEMALE", hash, v.Coords.x, v.Coords.y, v.Coords.z-0.9, v.Heading, false, false)
            SetBlockingOfNonTemporaryEvents(ped, true)
            FreezeEntityPosition(ped, true)
            SetEntityInvincible(ped, true)
        end
    end)
end

if Config.Blips.Show then 
    Citizen.CreateThread(function()
        for k,v in pairs(Config.Pos) do 
            local blip = AddBlipForCoord(v.Coords.x, v.Coords.y, v.Coords.z)
            SetBlipSprite(blip, Config.Blips.Modele)
            SetBlipScale(blip, Config.Blips.Size)
            SetBlipColour(blip, Config.Blips.Color)
            SetBlipAsShortRange(blip, true)
            BeginTextCommandSetBlipName('STRING')
            AddTextComponentSubstringPlayerName(Config.Blips.Name)
            EndTextCommandSetBlipName(blip)
        end
    end)
end