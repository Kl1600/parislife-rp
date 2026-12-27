Core.RegisterAddon("GAV", "client")

-- =====================================================================
--  GARDE À VUE (client) — interface NUI web/apps/gav (design PMMS)
--  remplace l'ancien menu ox_lib + fenêtres de saisie + texte 3D
-- =====================================================================

local inGAV = false
local gavLeft = 0          -- secondes restantes
local gavSession = 0       -- évite les doubles threads de décompte
local menuOpen = false
local menuStation = nil
local promptVisible = false
local lastPromptX, lastPromptY = -1.0, -1.0

RegisterNetEvent('esx:playerLoaded')
AddEventHandler('esx:playerLoaded', function(xPlayer)
    ESX.PlayerData = xPlayer
    Wait(2000)
    TriggerServerEvent('GetGardeVue')
end)

RegisterNetEvent('esx:setJob')
AddEventHandler('esx:setJob', function(job)
    ESX.PlayerData.job = job
end)

local function HasAllowedJob()
    if not ESX.PlayerData or not ESX.PlayerData.job then return false end
    for _, jobName in pairs(GAV.JobAllowed) do
        if ESX.PlayerData.job.name == jobName then return true end
    end
    return false
end

local function NearbyServerIds()
    local players = ESX.Game.GetPlayersInArea(GetEntityCoords(PlayerPedId()), GAV.TargetDistance or 10.0)
    local ids = {}
    for i = 1, #players do
        if players[i] ~= PlayerId() then
            ids[#ids + 1] = GetPlayerServerId(players[i])
        end
    end
    return ids
end

-- ---------------------------------------------------------------------
--  Bulle « E »
-- ---------------------------------------------------------------------
local function HidePrompt()
    if promptVisible then
        SendNUIMessage({ action = 'gavPromptHide' })
        promptVisible = false
        lastPromptX, lastPromptY = -1.0, -1.0
    end
end

local function ShowPrompt(pos)
    local onScreen, x, y = GetScreenCoordFromWorldCoord(pos.x, pos.y, pos.z + 0.35)
    if not onScreen then return HidePrompt() end
    -- n'envoie un message que si la bulle a bougé (évite d'inonder la NUI)
    if promptVisible and math.abs(x - lastPromptX) < 0.0015 and math.abs(y - lastPromptY) < 0.0015 then return end
    lastPromptX, lastPromptY = x, y
    SendNUIMessage({ action = 'gavPromptShow', x = x, y = y, key = 'E', label = 'Garde à vue' })
    promptVisible = true
end

-- ---------------------------------------------------------------------
--  Menu policier
-- ---------------------------------------------------------------------
local function CloseMenu()
    menuOpen = false
    menuStation = nil
    SetNuiFocus(false, false)
end

local function OpenGardeVueMenu(stationKey)
    if menuOpen then return end
    menuOpen = true

    ESX.TriggerServerCallback('PRLF_GAV:getMenuData', function(data)
        if not data then
            menuOpen = false
            PRLF_Notify({ title = 'Garde à vue', description = 'Impossible d\'ouvrir le menu ici.', type = 'error' })
            return
        end
        menuStation = stationKey
        HidePrompt()
        SendNUIMessage({ action = 'gavOpen', data = data })
        SetNuiFocus(true, true)
    end, stationKey, NearbyServerIds())
end

RegisterNUICallback('gav_close', function(_, cb)
    CloseMenu()
    cb({})
end)

RegisterNUICallback('gav_refresh', function(_, cb)
    if not menuStation then return cb({}) end
    ESX.TriggerServerCallback('PRLF_GAV:getMenuData', function(data)
        cb({ data = data })
    end, menuStation, NearbyServerIds())
end)

RegisterNUICallback('gav_place', function(body, cb)
    if not menuStation then return cb({ error = 'Menu fermé.' }) end
    ESX.TriggerServerCallback('PRLF_GAV:place', function(res)
        res = res or { error = 'Erreur serveur.' }
        if res.ok then
            CloseMenu()
            PRLF_Notify({ title = 'Garde à vue', description = ('%s placé(e) en %s pour %d min.'):format(res.name, res.cell, res.time), type = 'success' })
        end
        cb(res)
    end, menuStation, body.target, body.cell, body.time, NearbyServerIds())
end)

RegisterNUICallback('gav_release', function(body, cb)
    if not menuStation then return cb({ error = 'Menu fermé.' }) end
    ESX.TriggerServerCallback('PRLF_GAV:release', function(res)
        res = res or { error = 'Erreur serveur.' }
        if res.ok then
            PRLF_Notify({ title = 'Garde à vue', description = 'La personne a été libérée.', type = 'success' })
        end
        cb(res)
    end, menuStation, body.key, NearbyServerIds())
end)

-- Marqueur + bulle « E » devant le bureau de chaque poste
Citizen.CreateThread(function()
    while true do
        local wait = 1000
        local shown = false

        if HasAllowedJob() and not menuOpen and not inGAV then
            local playerCoords = GetEntityCoords(PlayerPedId())

            for key, v in pairs(GAV.GardeVuePosition) do
                local pos = vec3(v.position.x, v.position.y, v.position.z)
                local dist = #(playerCoords - pos)

                if dist <= (GAV.PromptDistance or 8.0) then
                    wait = 0
                    shown = true
                    DrawMarker(6, pos.x, pos.y, pos.z - 0.95, 0.0, 0.0, 0.0, 90.0, 0.0, 0.0, 0.5, 1.0, 0.5, 59, 130, 246, 110, false, false, 2, false, false, false, false)
                    ShowPrompt(pos)

                    if dist <= (GAV.MenuDistance or 1.5) and IsControlJustPressed(0, 51) then
                        OpenGardeVueMenu(key)
                    end
                    break
                end
            end
        end

        if not shown then HidePrompt() end
        Citizen.Wait(wait)
    end
end)

-- ---------------------------------------------------------------------
--  Côté gardé à vue
-- ---------------------------------------------------------------------
local function ReleasePlayerFromGAV()
    if not inGAV then return end
    inGAV = false
    gavLeft = 0
    gavSession = gavSession + 1
    SendNUIMessage({ action = 'gavHudHide' })

    local playerPed = PlayerPedId()
    FreezeEntityPosition(playerPed, false)

    if type(GAV.GardeFini) == "vector3" then
        SetEntityCoordsNoOffset(playerPed, GAV.GardeFini.x, GAV.GardeFini.y, GAV.GardeFini.z, false, false, false, true)
    else
        SetEntityCoordsNoOffset(playerPed, GAV.GardeFini[1], GAV.GardeFini[2], GAV.GardeFini[3], false, false, false, true)
    end

    PRLF_Notify({ title = 'Libération', description = 'Vous avez été libéré de la garde à vue.', type = 'success' })
end

RegisterNetEvent('SetGardeVue')
AddEventHandler('SetGardeVue', function(posx, posy, posz, time, cellLabel)
    if not posx or not posy or not posz or not time then return end

    if menuOpen then
        SendNUIMessage({ action = 'gavClose' })
        CloseMenu()
    end
    HidePrompt()

    local playerPed = PlayerPedId()
    inGAV = true
    gavLeft = math.floor(time) * 60
    gavSession = gavSession + 1
    local session = gavSession

    SetEntityCoordsNoOffset(playerPed, posx, posy, posz, false, false, false, true)
    FreezeEntityPosition(playerPed, true)

    SendNUIMessage({ action = 'gavHudShow', left = gavLeft, total = gavLeft, cell = cellLabel or '' })
    PRLF_Notify({ title = 'Garde à vue', description = ('Vous êtes en garde à vue pour %d minute(s).'):format(math.floor(time)), type = 'warning' })

    Citizen.CreateThread(function()
        local elapsed = 0
        while inGAV and session == gavSession do
            Wait(1000)
            if not inGAV or session ~= gavSession then break end

            gavLeft = gavLeft - 1
            elapsed = elapsed + 1

            -- le serveur décompte toujours minute par minute
            if elapsed % 60 == 0 then
                TriggerServerEvent('SetGardeVueTime')
                SendNUIMessage({ action = 'gavHudSync', left = gavLeft })
            end

            if gavLeft <= 0 then
                ReleasePlayerFromGAV()
                break
            end
        end
    end)
end)

RegisterNetEvent('StopGardeVueClient')
AddEventHandler('StopGardeVueClient', function()
    ReleasePlayerFromGAV()
end)

AddEventHandler('onResourceStop', function(resourceName)
    if GetCurrentResourceName() ~= resourceName then return end
    if inGAV then FreezeEntityPosition(PlayerPedId(), false) end
    if menuOpen then SetNuiFocus(false, false) end
end)
