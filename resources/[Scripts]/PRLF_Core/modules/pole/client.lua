local _ENV = PRLF_Core.Env("pole") -- environnement isolé du module
if not PRLF_Core.IsEnabled("pole") then return end

-- =====================================================================
--  PÔLE EMPLOI — menu NUI en verre fumé (html/, partie « PÔLE EMPLOI »)
-- =====================================================================

ESX = exports["es_extended"]:getSharedObject()

local menuOpen = false

local function Notify(msg)
    PRLF_Core.Notify(msg)
end

local function CloseMenu(fromNui)
    if not menuOpen then return end
    menuOpen = false
    SetNuiFocus(false, false)
    if not fromNui then SendNUIMessage({ action = "poleClose" }) end
end

local function OpenMenu()
    if menuOpen then return end
    menuOpen = true

    local pd = ESX.GetPlayerData() or {}
    local jobName = pd.job and pd.job.name
    local list = {}
    for i, j in ipairs(Config.Jobs) do
        list[i] = { index = i, label = j.label, description = j.description, icon = j.icon, current = (jobName == j.id) }
    end

    SendNUIMessage({
        action = "poleOpen",
        jobs = list,
        job = pd.job and (pd.job.label or pd.job.name) or "Inconnu",
        job2 = pd.job2 and (pd.job2.label or pd.job2.name) or nil,
    })
    SetNuiFocus(true, true)

    CreateThread(function()
        while menuOpen do
            if #(GetEntityCoords(PlayerPedId()) - Config.Position) > 5.0 then
                CloseMenu(false)
            end
            Wait(500)
        end
    end)
end

RegisterNUICallback("pole_close", function(_, cb)
    CloseMenu(true)
    cb("ok")
end)

RegisterNUICallback("pole_choose", function(data, cb)
    cb("ok")
    CloseMenu(true)
    local index = tonumber(data and data.index)
    local j = index and Config.Jobs[index]
    if not j then return end

    TriggerServerEvent("prlf_core:pole:choose", index)
    PlaySoundFrontend(-1, "Hit_In", "PLAYER_SWITCH_CUSTOM_SOUNDSET", true)
    Wait(1000)
    Notify(("Vous êtes maintenant %s."):format(j.label))
    if j.gps then
        SetNewWaypoint(j.gps.x, j.gps.y)
        Notify(("Un point GPS a été ajouté vers %s."):format(j.gpsLabel or "votre lieu de travail"))
    end
end)

RegisterNUICallback("pole_quit", function(data, cb)
    cb("ok")
    CloseMenu(true)
    local which = tonumber(data and data.which)
    if which ~= 1 and which ~= 2 then return end

    TriggerServerEvent("prlf_core:pole:quit", which)
    PlaySoundFrontend(-1, "Hit_In", "PLAYER_SWITCH_CUSTOM_SOUNDSET", true)
    Wait(1000)
    Notify(which == 1 and "Vous avez quitté votre métier : vous êtes au chômage."
        or "Vous avez quitté votre cité / votre groupe.")
end)

-- ---------------------------------------------------------------------
--  Bulle « E Pôle Emploi » au-dessus de la conseillère
-- ---------------------------------------------------------------------
local promptVisible = false

local function HidePrompt()
    if promptVisible then
        SendNUIMessage({ action = "hidePrompt", id = "pole" })
        promptVisible = false
    end
end

local function ShowPrompt()
    HidePrompt() -- ancienne bulle (interface) retirée
    PRLF_Core.DrawPill(Config.Position + vector3(0.0, 0.0, 1.15), 'E', 'Pôle Emploi')
end

CreateThread(function()
    while true do
        local sleep = 1000
        local dist = #(GetEntityCoords(PlayerPedId()) - Config.Position)

        if dist <= Config.PromptDistance and not menuOpen then
            sleep = 0
            ShowPrompt()
            if dist <= Config.OpenDistance and IsControlJustReleased(1, 51) then
                HidePrompt()
                OpenMenu()
            end
        else
            HidePrompt()
        end

        Wait(sleep)
    end
end)

AddEventHandler("onResourceStop", function(res)
    if res == GetCurrentResourceName() then
        HidePrompt()
        if menuOpen then SetNuiFocus(false, false) end
    end
end)

-- ---------------------------------------------------------------------
--  PNJ et blip
-- ---------------------------------------------------------------------
CreateThread(function()
    local hash = GetHashKey(Config.PedModel)
    RequestModel(hash)
    while not HasModelLoaded(hash) do Wait(100) end
    local p = Config.Position
    local ped = CreatePed(4, hash, p.x, p.y, p.z - 0.9, Config.Heading, false, true)
    SetBlockingOfNonTemporaryEvents(ped, true)
    FreezeEntityPosition(ped, true)
    SetEntityInvincible(ped, true)
    SetModelAsNoLongerNeeded(hash)
end)

CreateThread(function()
    local b = Config.Blip
    local blip = AddBlipForCoord(b.coords.x, b.coords.y, b.coords.z)
    SetBlipSprite(blip, b.sprite)
    SetBlipDisplay(blip, 4)
    SetBlipScale(blip, b.scale)
    SetBlipColour(blip, b.color)
    SetBlipAsShortRange(blip, true)
    BeginTextCommandSetBlipName("STRING")
    AddTextComponentString(b.label)
    EndTextCommandSetBlipName(blip)
end)
