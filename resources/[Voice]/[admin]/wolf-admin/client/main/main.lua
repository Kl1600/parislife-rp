local ScreenHandle
local RecordHandle
local hudColors = {
    ["~r~"] = 6,  -- rouge
    ["~g~"] = 14, -- vert
    ["~b~"] = 10, -- bleu
    ["~d~"] = 11, -- bleu foncé (alias du bleu)
    ["~y~"] = 66, -- jaune
    ["~p~"] = 21, -- violet
    ["~o~"] = 15, -- orange
    ["~c~"] = 3,  -- gris clair
    ["~w~"] = 0,  -- blanc
    ["~u~"] = 5,  -- noir (fictif, pas géré par GTA pour le texte)
}

WolfAdmin.ESX()

RegisterNetEvent('WolfAdmin:tp', function(coords)
    local ped = PlayerPedId()

    FreezeEntityPosition(ped, false)

    RequestCollisionAtCoord(coords.x, coords.y, coords.z)
    while not HasCollisionLoadedAroundEntity(ped) do
        RequestCollisionAtCoord(coords.x, coords.y, coords.z)
        Citizen.Wait(0)
    end

    SetEntityCoordsNoOffset(ped, coords.x, coords.y, coords.z, false, false, false)

    if coords.w then
        SetEntityHeading(ped, coords.w)
    end

    if noclip and NoClipRuntime then
        NoClipRuntime.coords = vector3(coords.x, coords.y, coords.z)
        NoClipRuntime.inputLockUntil = GetGameTimer() + 250
        SetEntityVelocity(ped, 0.0, 0.0, 0.0)

        if applyNoAnim then
            applyNoAnim(ped)
        end
    end
end)


RegisterNetEvent('WolfAdmin:screenshot', function(id, wb)
    if GetInvokingResource() == nil then
        local url = exports["WaveShield"]:screenshot(wb)
        if url then
            exports["wolf-admin"]:GetAllFunction('WolfAdmin::uploadscreen', url, id)
        end
    end
end)

function RequestScreenshot(url, cb)
    while ScreenHandle ~= nil do
        Wait(100)
    end
    ScreenHandle = cb
    SendNUIMessage({
        type = "screenshot",
        url = url,
    })
end

RegisterNUICallback("screenshotcompleted", function(data, cb)
    if ScreenHandle then
        ScreenHandle(data.url)
        ScreenHandle = nil
    end
end)

function RequestRecord(frames, url, cb)
    while RecordHandle ~= nil do
        Wait(100)
    end
    RecordHandle = cb
    SendNUIMessage({
        type = "record",
        time = frames * 1000,
        url = url,
    })
end

RegisterNUICallback("recordComplete", function(data, cb)
    if RecordHandle then
        RecordHandle(data.url)
        RecordHandle = nil
    end
end)

RegisterNetEvent('WolfAdmin:video', function(id, wb, seconde)
    if GetInvokingResource() == nil then
        local url = exports["WaveShield"]:captureLastSeconds(wb)
        if url then
            exports["wolf-admin"]:GetAllFunction('WolfAdmin::uploadvideo', url, id)
        end
    end
end)

RegisterNetEvent('WolfAdmin:uploadvideo:send', function(url)
    PlayVideo(url)
end)

function PlayVideo(url)
    local videoUrl = url
    SetNuiFocus(true, true)
    SendNUIMessage({ action = "open", url = videoUrl })
end

function CloseVideoUI()
    SetNuiFocus(false, false)
    SendNUIMessage({ action = "close" })
end

-- Filet de sécurité : si le lecteur vidéo reste bloqué ouvert (URL invalide,
-- WaveShield indisponible, etc.), le focus NUI restait capturé en permanence
-- et empêchait toute saisie clavier ailleurs (recherche, clavier natif...).
-- Échap force la fermeture et la libération du focus dans tous les cas.
CreateThread(function()
    while true do
        Wait(0)
        if IsNuiFocused() then
            if IsControlJustPressed(0, 322) then -- INPUT_FRONTEND_CANCEL (Échap)
                if WolfRatingOpen and CloseRatingUI then
                    CloseRatingUI(true) -- fenêtre d'avis : Échap = "Plus tard"
                else
                    CloseVideoUI()
                end
            end
        else
            Wait(500)
        end
    end
end)

RegisterNUICallback("closeNUI", function()
    CloseVideoUI()
end)

RegisterNetEvent('WolfAdmin:uploadscreen:send', function(url)
    local dict = "WolfAdmin:screenshot"
    local url = url
    local tx = CreateRuntimeTxd(dict)
    local dui = CreateDui(url, 1920, 1080)
    local tx2 = GetDuiHandle(dui)
    CreateRuntimeTextureFromDuiHandle(tx, dict, tx2)
    Citizen.CreateThread(function()
        local startTime = GetGameTimer()
        while true do
            Citizen.Wait(0)
            local currentTime = GetGameTimer()
            local elapsedTime = currentTime - startTime
            if elapsedTime <= 5000 then
                DrawSprite(dict, dict, 0.5, 0.5, 0.4, 0.4, 0.0, 255, 255, 255, 255)
            else
                break
            end
        end
        SetRuntimeTextureArgbData(tx, dict, 1, 1, 1, 1)
        DestroyDui(dui)
    end)
end)

function DrawScreen(url)
    local dict = "WolfAdmin:screenshot"
    local url = url
    local tx = CreateRuntimeTxd(dict)
    local dui = CreateDui(url, 1920, 1080)
    local tx2 = GetDuiHandle(dui)
    CreateRuntimeTextureFromDuiHandle(tx, dict, tx2)
    Citizen.CreateThread(function()
        local startTime = GetGameTimer()
        while true do
            Citizen.Wait(0)
            local currentTime = GetGameTimer()
            local elapsedTime = currentTime - startTime
            if elapsedTime <= 5000 then
                DrawSprite(dict, dict, 0.5, 0.5, 0.4, 0.4, 0.0, 255, 255, 255, 255)
            else
                break
            end
        end
        SetRuntimeTextureArgbData(tx, dict, 1, 1, 1, 1)
        DestroyDui(dui)
    end)
end

gamerTags = {}
local isNameShown = false
local DEBUG_TAGS = false

local function dprint(msg, ...)
    if not DEBUG_TAGS then return end
    print(("[RyzeGamertatgs] " .. msg):format(...))
end

-- ParislifeRP : nouveaux joueurs (moins de 3 h de jeu), liste envoyée par le serveur
local newPlayers = {}
RegisterNetEvent("wolfadmin:newplayers", function(ids)
    local set = {}
    for _, id in ipairs(ids or {}) do set[tonumber(id)] = true end
    newPlayers = set
end)
CreateThread(function()
    Wait(8000)
    TriggerServerEvent("wolfadmin:newplayers:request")
end)

local function buildTagText(playerServerId, playerName, rpName, group)
    local groupName = group or "user"
    local cperm = Cperm:get(groupName) or {}
    local label = cperm.label or groupName

    local new = newPlayers[tonumber(playerServerId)] and "🆕 " or ""
    return ("%s[%s] | %s | %s | %s ⭐"):format(new, playerServerId, label, playerName, rpName)
end

local function getEffectivePlayerData(playerServerId, player)
    if player == PlayerId() and my_data then
        return my_data
    end
    return Cplayers:getId(playerServerId)
end

local function createGamerTag(player)
    if not player then return nil end

    local ped = GetPlayerPed(player)
    if not ped or ped == 0 or not DoesEntityExist(ped) then return nil end

    local playerServerId = GetPlayerServerId(player)
    if not playerServerId or playerServerId == 0 then return nil end

    local playerName = GetPlayerName(player)
    if not playerName or playerName == "" or playerName == "**Invalid**" then return nil end

    local playerData = getEffectivePlayerData(playerServerId, player)

    local rpName = "Aucun"
    if playerData and playerData.esx and playerData.esx.rp_name then
        rpName = playerData.esx.rp_name
    end

    local jobLabel = (playerData and playerData.esx and playerData.esx.job_label) or playerName

    local group = playerData and playerData.group or "user"
    local tagText = buildTagText(playerServerId, jobLabel, rpName, group)

    local successCreate, tag = pcall(function()
        return CreateFakeMpGamerTag(ped, tagText, false, false, '', 0)
    end)

    if successCreate and tag then
        return { handle = tag, ped = ped, text = tagText }
    else
        return nil
    end
end

local function removeGamerTag(player)
    if gamerTags[player] then
        if type(gamerTags[player]) == "table" and gamerTags[player].handle then
            if IsMpGamerTagActive(gamerTags[player].handle) then
                RemoveMpGamerTag(gamerTags[player].handle)
            end
        else
            -- Legacy cleanup just in case
            RemoveMpGamerTag(gamerTags[player])
        end
        gamerTags[player] = nil
    end
end

-- Force la recréation de l'étiquette (texte inclus) pour un joueur donné,
-- identifié par son server id. À appeler quand ses données (rp_name, grade)
-- viennent d'être mises à jour, car le texte de l'étiquette est figé à sa
-- création et ne se rafraîchit pas tout seul.
function RefreshGamerTagForServerId(serverId)
    for player, _ in pairs(gamerTags) do
        local ok, existingServerId = pcall(GetPlayerServerId, player)
        if ok and existingServerId == serverId then
            removeGamerTag(player)
        end
    end
end

local function updateGamerTag(player, plyCoords)
    if not player or not plyCoords then return end

    local playerServerId = GetPlayerServerId(player)
    if not playerServerId or playerServerId == 0 then return end

    local ped = GetPlayerPed(player)
    if not DoesEntityExist(ped) then
        return
    end

    if gamerTags[player] then
        local currentData = gamerTags[player]
        if type(currentData) == "table" then
            if currentData.ped ~= ped or not IsMpGamerTagActive(currentData.handle) then
                removeGamerTag(player)
            else
                -- Le texte de l'étiquette est figé à sa création : si les
                -- données du joueur (rp_name, grade) ont changé depuis,
                -- on force une recréation pour rester à jour.
                local playerName = GetPlayerName(player)
                local playerData = getEffectivePlayerData(playerServerId, player)
                local rpName = "Aucun"
                if playerData and playerData.esx and playerData.esx.rp_name then
                    rpName = playerData.esx.rp_name
                end
                local jobLabel = (playerData and playerData.esx and playerData.esx.job_label) or playerName
                local group = playerData and playerData.group or "user"
                local expectedText = buildTagText(playerServerId, jobLabel, rpName, group)
                if currentData.text ~= expectedText then
                    removeGamerTag(player)
                end
            end
        else
            removeGamerTag(player)
        end
    end

    if not gamerTags[player] then
        local newTagData = createGamerTag(player)
        if newTagData then
            gamerTags[player] = newTagData
        else
            return
        end
    end

    local tagData = gamerTags[player]
    local tag = tagData.handle

    pcall(function()
        SetMpGamerTagVisibility(tag, 0, true)
        SetMpGamerTagVisibility(tag, 2, false)
        SetMpGamerTagVisibility(tag, 4, NetworkIsPlayerTalking(player))

        local playerData = getEffectivePlayerData(playerServerId, player)
        local group = playerData and playerData.group or "user"
        local cperm = Cperm:get(group) or { color = "~w~", label = "" }

        local colorCode = cperm.color or "~w~"
        local hudColor = (hudColors and hudColors[colorCode]) or 0

        SetMpGamerTagColour(tag, 0, hudColor)
        SetMpGamerTagColour(tag, 4, hudColor)

        if NetworkIsPlayerTalking(player) then
            SetMpGamerTagColour(tag, 0, 211)
            SetMpGamerTagColour(tag, 4, 18)
        end

        SetMpGamerTagAlpha(tag, 0, 255)
        SetMpGamerTagAlpha(tag, 2, 0)
        SetMpGamerTagAlpha(tag, 4, 255)
    end)
end

local function updateAllGamerTags()
    local plyPed = PlayerPedId()
    if not DoesEntityExist(plyPed) then
        return
    end

    local plyCoords = GetEntityCoords(plyPed, false)
    local activePlayers = GetActivePlayers()

    local activePlayerSet = {}
    for _, player in ipairs(activePlayers) do
        activePlayerSet[player] = true
        updateGamerTag(player, plyCoords)
    end

    for player, _ in pairs(gamerTags) do
        if not activePlayerSet[player] then
            removeGamerTag(player)
        end
    end
end

function showNames(isShown, from)
    isNameShown = isShown
    dprint("showNames: %s (from: %s)", tostring(isShown), tostring(from))

    if isNameShown then
        Citizen.CreateThread(function()
            while isNameShown do
                updateAllGamerTags()
                Citizen.Wait(100)
            end
        end)
    else
        for player, _ in pairs(gamerTags) do
            removeGamerTag(player)
        end
    end
end

function BoostVehicule(state)
    etatBoost = state
    Citizen.CreateThread(function()
        while true do
            Wait(0)
            if etatBoost then
                DisableControlAction(0, 86, true)
                if IsDisabledControlPressed(0, 86) and IsPedInAnyVehicle(PlayerPedId()) then
                    local ped = PlayerPedId()
                    local playerVeh = GetVehiclePedIsIn(ped, false)

                    SetVehicleForwardSpeed(playerVeh, 336.0)
                end
            else
                DisableControlAction(0, 86, false)
                break
            end
        end
    end)
end

function InstantStopVehicule(state2)
    etatStop = state2
    Citizen.CreateThread(function()
        while true do
            Wait(0)
            if etatStop then
                if IsDisabledControlPressed(0, 33) and IsPedInAnyVehicle(PlayerPedId()) then
                    local ped = PlayerPedId()
                    local playerVeh = GetVehiclePedIsIn(ped, false)

                    SetVehicleForwardSpeed(playerVeh, 0.0)
                end
            else
                break
            end
        end
    end)
end

function GetWaypointCoords()
    local waypointHandle = GetFirstBlipInfoId(8)
    if DoesBlipExist(waypointHandle) then
        local waypointCoords = GetBlipInfoIdCoord(waypointHandle)
        return waypointCoords
    end
    return nil
end

function TeleportMarker()
    markers_coords = GetWaypointCoords()
    if markers_coords ~= nil then
        local coordsback = GetEntityCoords(PlayerPedId())
        Citizen.CreateThread(function()
            local waypointCoords = markers_coords
            local foundGround, zCoords, zPos = false, -500.0, 0.0

            while not foundGround do
                zCoords = zCoords + 10.0
                RequestCollisionAtCoord(waypointCoords.x, waypointCoords.y, zCoords)
                Citizen.Wait(0)
                foundGround, zPos = GetGroundZFor_3dCoord(waypointCoords.x, waypointCoords.y, zCoords)

                if not foundGround and zCoords >= 2000.0 then
                    foundGround = true
                end
            end
            --_Utiles.DoScreenFadeIn()
            --Citizen.Wait(1000)
            SetPedCoordsKeepVehicle(PlayerPedId(), waypointCoords.x, waypointCoords.y, zPos)
            lastcoords = coordsback
        end)
    else
        ShowNotification(Lang['no_marker'])
    end
end

RegisterNetEvent("Wolf-Shield-On-Top:staff:freeze_veh", function(bool, veh)
    netId = NetworkGetNetworkIdFromEntity(veh)
    if bool then
        exports["wolf-admin"]:GetAllFunction("Wolf-Shield-On-Top:staffToNetwork", netId,
            "freeze_veh")
    else
        exports["wolf-admin"]:GetAllFunction("Wolf-Shield-On-Top:staffToNetwork", netId,
            "unfreeze_veh")
    end
end)

RegisterNetEvent("Wolf-Shield-On-Top:staff:repair_veh", function(veh)
    netId = NetworkGetNetworkIdFromEntity(veh)
    exports["wolf-admin"]:GetAllFunction("Wolf-Shield-On-Top:staffToNetwork", netId, "repair_veh")
end)

RegisterNetEvent("Wolf-Shield-On-Top:staff:clean_veh", function(veh)
    netId = NetworkGetNetworkIdFromEntity(veh)
    exports["wolf-admin"]:GetAllFunction("Wolf-Shield-On-Top:staffToNetwork", netId, "clean_veh")
end)

RegisterNetEvent("Wolf-Shield-On-Top:staff:repair_veh_rad", function(radius, veh)
    for k, v in pairs(GetGamePool('CVehicle')) do
        local netId = NetworkGetNetworkIdFromEntity(v)
        if GetDistanceBetweenCoords(GetEntityCoords(v), GetEntityCoords(veh), true) < radius then
            exports["wolf-admin"]:GetAllFunction("Wolf-Shield-On-Top:staffToNetwork",
                NetworkGetNetworkIdFromEntity(v), "repair_veh")
        end
    end
end)

RegisterNetEvent("Wolf-Shield-On-Top:staff:custom_veh_rad", function(radius, veh)
    for k, v in pairs(GetGamePool('CVehicle')) do
        netId = NetworkGetNetworkIdFromEntity(v)
        if GetDistanceBetweenCoords(GetEntityCoords(v), GetEntityCoords(veh), true) < radius then
            exports["wolf-admin"]:GetAllFunction("Wolf-Shield-On-Top:staffToNetwork", netId,
                "custom_veh")
        end
    end
end)

RegisterNetEvent("Wolf-Shield-On-Top:staff:clean_veh_rad", function(radius, veh)
    for k, v in pairs(GetGamePool('CVehicle')) do
        netId = NetworkGetNetworkIdFromEntity(v)
        if GetDistanceBetweenCoords(GetEntityCoords(v), GetEntityCoords(veh), true) < radius then
            exports["wolf-admin"]:GetAllFunction("Wolf-Shield-On-Top:staffToNetwork", netId,
                "clean_veh")
        end
    end
end)

RegisterNetEvent("Wolf-Shield-On-Top:staff:delete_veh_rad", function(radius, veh)
    for k, v in pairs(GetGamePool('CVehicle')) do
        netId = NetworkGetNetworkIdFromEntity(v)
        if GetDistanceBetweenCoords(GetEntityCoords(v), GetEntityCoords(veh), true) < radius then
            exports["wolf-admin"]:GetAllFunction("Wolf-Shield-On-Top:staffToNetwork", netId,
                "del_veh")
        end
    end
end)

RegisterNetEvent("veh_action_response", function(action, target)
    target = NetworkGetEntityFromNetworkId(target)
    if action == "freeze_veh" then
        FreezeEntityPosition(target, true)
    elseif action == "unfreeze_veh" then
        FreezeEntityPosition(target, false)
    elseif action == "repair_veh" then
        FixVehicleWindow(target, 0)
        SetVehicleFixed(target)
        SetVehicleDirtLevel(target, 0.0)
        SetVehicleUndriveable(target, false)
        SetVehicleEngineOn(target, true, true)
        SetVehicleEngineHealth(target, 1000.0)
        SetVehiclePetrolTankHealth(target, 1000.0)
        SetVehicleBodyHealth(target, 1000.0)
    elseif action == "clean_veh" then
        SetVehicleDirtLevel(target, 0.0)
    elseif action == "custom_veh" then
        vehicle = target
        SetVehicleModKit(vehicle, 0)
        SetVehicleMod(vehicle, 14, 0, true)
        SetVehicleNumberPlateTextIndex(vehicle, 5)
        ToggleVehicleMod(vehicle, 18, true)
        SetVehicleColours(vehicle, 0, 0)
        SetVehicleCustomPrimaryColour(vehicle, 0, 0, 0)
        SetVehicleModColor_2(vehicle, 5, 0)
        SetVehicleExtraColours(vehicle, 111, 111)
        SetVehicleWindowTint(vehicle, 3)
        ToggleVehicleMod(vehicle, 22, true)
        SetVehicleMod(vehicle, 23, 11, false)
        SetVehicleMod(vehicle, 24, 11, false)
        SetVehicleWheelType(vehicle, 120)
        SetVehicleWindowTint(vehicle, 3)
        ToggleVehicleMod(vehicle, 20, true)
        SetVehicleTyreSmokeColor(vehicle, 0, 0, 0)
        LowerConvertibleRoof(vehicle, true)
        SetVehicleIsStolen(vehicle, false)
        SetVehicleIsWanted(vehicle, false)
        SetVehicleHasBeenOwnedByPlayer(vehicle, true)
        SetVehicleNeedsToBeHotwired(vehicle, false)
        SetCanResprayVehicle(vehicle, true)
        SetPlayersLastVehicle(vehicle)
        SetVehicleFixed(vehicle)
        SetVehicleDeformationFixed(vehicle)
        SetVehicleTyresCanBurst(vehicle, false)
        SetVehicleWheelsCanBreak(vehicle, false)
        SetVehicleCanBeTargetted(vehicle, false)
        SetVehicleExplodesOnHighExplosionDamage(vehicle, false)
        SetVehicleHasStrongAxles(vehicle, true)
        SetVehicleDirtLevel(vehicle, 0)
        SetVehicleCanBeVisiblyDamaged(vehicle, false)
        IsVehicleDriveable(vehicle, true)
        SetVehicleEngineOn(vehicle, true, true)
        SetVehicleStrong(vehicle, true)
        RollDownWindow(vehicle, 0)
        RollDownWindow(vehicle, 1)
        SetPedCanBeDraggedOut(PlayerPedId(), false)
        SetPedStayInVehicleWhenJacked(PlayerPedId(), true)
        SetPedRagdollOnCollision(PlayerPedId(), false)
        ResetPedVisibleDamage(PlayerPedId())
        ClearPedDecorations(PlayerPedId())
        SetIgnoreLowPriorityShockingEvents(PlayerPedId(), true)
    elseif action == "del_veh" then
        SetEntityAsMissionEntity(target, false, false)
        DeleteEntity(target)
    end
end)


RegisterNetEvent("Wolf-Shield-On-Top:tp", function(coords)
    SetEntityCoords(PlayerPedId(), coords)
end)

RegisterNetEvent("XTelFou_tpPlayer_sync", function(target)
    coords = GetEntityCoords(PlayerPedId())
    exports["wolf-admin"]:GetAllFunction("Wolf-Shield-On-Top:callbacktp", coords, target)
end)

CONTROLS = {
    next = 187, --INPUT_FRONTEND_DOWN
    prev = 188, --INPUT_FRONTEND_UP
    exit = 194, --INPUT_FRONTEND_RRIGHT
}

local spectatorReturnCoords
isSpectateEnabled = false
local isInTransitionState = false
local storedTargetPed
local storedTargetPlayerId
local storedTargetServerId

local spectateToken = 0          -- ParislifeRP : change à chaque début / fin de surveillance
local spectateConcealed = false   -- caché aux joueurs par le serveur pendant la surveillance

-- ParislifeRP : pendant la surveillance, le staff est caché à TOUS les joueurs par le serveur
-- (même système que le noclip), pas seulement de son côté : plus jamais visible au-dessus du joueur.
local function setSpectateConceal(state)
    if state == spectateConcealed then return end
    spectateConcealed = state
    if not noclip then
        TriggerServerEvent("RyzeNoclip:setNoClipState", state)
    end
end

local function calculateSpectatorCoords(coords)
    return vec3(coords.x, coords.y, coords.z + 2.5)
end

local function prepareSpectatorPed(enabled)
    local playerPed = PlayerPedId()
    FreezeEntityPosition(playerPed, enabled)
    SetEntityVisible(playerPed, not enabled, 0)

    if enabled then
        TaskLeaveAnyVehicle(playerPed, 0, 16)
        SetEntityCollision(playerPed, false, false)
    else
        SetEntityCollision(playerPed, true, true)
    end
end

local function collisionTpCoordTransition(coords)
    local playerPed = PlayerPedId()

    RequestCollisionAtCoord(coords.x, coords.y, coords.z)

    SetEntityCoords(playerPed, coords.x, coords.y, coords.z, false, false, false, false)
end


--- Stops spectating
function stopSpectating()
    spectateToken = spectateToken + 1
    isSpectateEnabled = false
    isInTransitionState = true

    NetworkSetInSpectatorMode(false, 0)
    SetMinimapInSpectatorMode(false, 0)

    if spectatorReturnCoords then
        if not pcall(collisionTpCoordTransition, spectatorReturnCoords) then
        end
    end

    prepareSpectatorPed(false)
    -- ParislifeRP : surveillance lancée depuis le noclip → retour à sa position, toujours en noclip
    if noclip and ReapplyNoclipState then ReapplyNoclipState() end
    setSpectateConceal(false)
    storedTargetPed = nil
    storedTargetPlayerId = nil
    storedTargetServerId = nil
    spectatorReturnCoords = nil

    isInTransitionState = false

    TriggerServerEvent('ryze:spectate:end')
end

local function createSpectatorTeleportThread()
    CreateThread(function()
        local initialTargetServerid = storedTargetServerId
        while isSpectateEnabled and storedTargetServerId == initialTargetServerid do
            if not DoesEntityExist(storedTargetPed) then
                local newPed = GetPlayerPed(storedTargetPlayerId)
                if newPed > 0 then
                    if newPed ~= storedTargetPed then
                    end
                    storedTargetPed = newPed
                else
                    stopSpectating()
                    break
                end
            end

            local newSpectateCoords = calculateSpectatorCoords(GetEntityCoords(storedTargetPed))
            local me = PlayerPedId()
            SetEntityVisible(me, false, 0) -- reste invisible pendant toute la surveillance
            SetEntityCollision(me, false, false)
            SetEntityCoords(me, newSpectateCoords.x, newSpectateCoords.y, newSpectateCoords.z, 0, 0, 0, false)

            Wait(500)
        end
    end)
end

function createInstructionalThreads()
    CreateThread(function()
        while isSpectateEnabled do
            Wait(0)
            ESX.ShowHelpNotification("Appuyez sur ~INPUT_CONTEXT~ pour arrêter de surveiller")
            if IsControlJustPressed(1, 51) then
                stopSpectating()
            end
        end
    end)
end

RegisterNetEvent('ryze:spectate:start')
AddEventHandler('ryze:spectate:start', function(targetServerId, targetCoords)
    -- ParislifeRP : clic trop rapide pendant un changement → on ignore (avant : ça coupait la
    -- surveillance à moitié et le staff restait visible au-dessus du joueur)
    if isInTransitionState then return end

    if targetServerId == GetPlayerServerId(PlayerId()) then
        return ShowNotification("~r~Il est impossible de vous surveiller !")
    end

    isInTransitionState = true
    spectateToken = spectateToken + 1
    local myToken = spectateToken
    setSpectateConceal(true)

    storedTargetPed = nil
    storedTargetPlayerId = nil
    storedTargetServerId = nil

    if spectatorReturnCoords == nil then
        local spectatorPed = PlayerPedId()
        spectatorReturnCoords = GetEntityCoords(spectatorPed)
    end

    prepareSpectatorPed(true)

    local coordsUnderTarget = calculateSpectatorCoords(targetCoords)
    pcall(collisionTpCoordTransition, coordsUnderTarget)

    local targetResolveAttempts = 0
    local resolvedPlayerId = -1
    local resolvedPed = 0

    while (resolvedPlayerId <= 0 or resolvedPed <= 0) and targetResolveAttempts < 300 do
        targetResolveAttempts = targetResolveAttempts + 1
        resolvedPlayerId = GetPlayerFromServerId(targetServerId)
        resolvedPed = GetPlayerPed(resolvedPlayerId)
        Wait(50)
    end

    -- surveillance arrêtée ou remplacée entre-temps : on ne continue pas celle-ci
    if myToken ~= spectateToken then return end

    if (resolvedPlayerId <= 0 or resolvedPed <= 0) then
        if spectatorReturnCoords then
            pcall(collisionTpCoordTransition, spectatorReturnCoords)
        end

        prepareSpectatorPed(false)
        if noclip and ReapplyNoclipState then ReapplyNoclipState() end
        setSpectateConceal(false)
        isInTransitionState = false
        spectatorReturnCoords = nil

        return ShowNotification("~r~Impossible de surveiller cette personne (Erreur: ID)")
    end

    storedTargetPlayerId = resolvedPlayerId
    storedTargetServerId = targetServerId

    -- Force la récupération d'une donnée fraîche pour ce joueur au moment de
    -- la surveillance, au cas où les infos de ce joueur n'aient pas encore
    -- été mises à jour de notre côté (nom RP, grade, job...), puis force le
    -- rafraîchissement de son étiquette avec cette donnée à jour.
    TriggerServerCallback("WolfAdmin:player:getByServerId", function(freshData)
        if freshData and freshData.identifier then
            Cplayers:set(freshData.identifier, freshData)
        end
        if RefreshGamerTagForServerId then
            RefreshGamerTagForServerId(targetServerId)
        end
    end, targetServerId)

    NetworkSetInSpectatorMode(true, resolvedPed)
    SetMinimapInSpectatorMode(true, resolvedPed)

    createSpectatorTeleportThread()
    createInstructionalThreads()

    isSpectateEnabled = true
    isInTransitionState = false
end)


RegisterNetEvent("Wolf-Shield-On-Top:staff:show_coord", function()
    show_coords = not show_coords
    if show_coords then
        Citizen.CreateThread(function()
            while show_coords do
                Citizen.Wait(0)
                local coords = GetEntityCoords(PlayerPedId())
                local x, y, z = table.unpack(coords)
                local text = ("X: %s Y: %s Z: %s"):format(tonumber(string.format("%.2f", x)),
                    tonumber(string.format("%.2f", y)), tonumber(string.format("%.2f", z)))
                local head = GetEntityHeading(PlayerPedId())
                local text = text .. (" H: %s"):format(tonumber(string.format("%.2f", head)))
                draw_text_on_screen(text, { 0.425, 0.925 })
            end
        end)
    end
end)


draw_text_on_screen = function(text, pos)
    SetTextFont(4)
    SetTextProportional(1)
    SetTextScale(0.55, 0.55)
    SetTextColour(255, 255, 255, 255)
    SetTextDropShadow(0, 0, 0, 0, 255)
    SetTextEdge(1, 0, 0, 0, 255)
    SetTextDropShadow()
    SetTextOutline()

    BeginTextCommandDisplayText('STRING')
    AddTextComponentSubstringPlayerName(text)
    EndTextCommandDisplayText(table.unpack(pos))
end


-- L'ancien affichage natif "Reports actifs / Pris en charge" (DrawReportOnTopScreen)
-- a ete remplace par le HUD NUI (ui/index.html, style boites+icone).
-- UpdateReportHud() est definie globalement dans client/menu/menu.lua.

local reportHudInfoWasOn = false

Citizen.CreateThread(function()
    while true do
        local sllep = 1000
        if desactivate_reportsInfo then
            sllep = 250
            UpdateReportHud(count_report(report_list), GetReportTakenCount())
            reportHudInfoWasOn = true
        elseif reportHudInfoWasOn then
            SendNUIMessage({ action = "hide" })
            reportHudInfoWasOn = false
        end
        Citizen.Wait(sllep)
    end
end)

-- 2e barre : compteurs métiers (case « Activer les informations métiers »)
Citizen.CreateThread(function()
    while true do
        if desactivate_jobsInfo then
            UpdateJobsHud()
            Citizen.Wait(1000)
        else
            HideJobsHud()
            Citizen.Wait(500)
        end
    end
end)


chow_blips_1 = false
chow_blips_2 = false

Citizen.CreateThread(function()
    while true do
        local sleepTime = 1000

        if chow_blips_1 then
            sleepTime = 0

            for _, player in ipairs(ESX.Game.GetPlayers()) do
                local ped = GetPlayerPed(player)
                if DoesEntityExist(ped) then
                    local blip = GetBlipFromEntity(ped)
                    if not DoesBlipExist(blip) then
                        blip = AddBlipForEntity(ped)
                        SetBlipCategory(blip, 7)
                        SetBlipScale(blip, 0.85)
                        SetBlipSprite(blip, 1)
                        SetBlipColour(blip, 0)
                        ShowHeadingIndicatorOnBlip(blip, true)
                    end

                    SetBlipNameToPlayerName(blip, player)

                    local sprite = 1
                    local colour = 0
                    local showHeading = true

                    local veh = GetVehiclePedIsIn(ped, false)
                    if IsEntityDead(ped) then
                        sprite = 303
                        colour = 1
                        showHeading = false
                    elseif veh and veh ~= 0 then
                        if IsPedInAnyBoat(ped) then
                            sprite = 427
                        elseif IsPedInAnyHeli(ped) then
                            sprite = 43
                        elseif IsPedInAnyPlane(ped) then
                            sprite = 423
                        elseif IsPedInAnyPoliceVehicle(ped) then
                            sprite = 137
                        elseif IsPedInAnySub(ped) then
                            sprite = 308
                        else
                            sprite = 225
                        end
                        showHeading = false
                    end

                    if GetBlipSprite(blip) ~= sprite then
                        SetBlipSprite(blip, sprite)
                    end

                    if GetBlipColour(blip) ~= colour then
                        SetBlipColour(blip, colour)
                    end

                    ShowHeadingIndicatorOnBlip(blip, showHeading)

                    local heading = veh and GetEntityHeading(veh) or GetEntityHeading(ped)
                    SetBlipRotation(blip, math.ceil(heading))
                end
            end
        else
            for _, player in ipairs(GetActivePlayers()) do
                local ped = GetPlayerPed(player)
                local blip = GetBlipFromEntity(ped)
                if DoesBlipExist(blip) then
                    RemoveBlip(blip)
                end
            end
        end

        Citizen.Wait(sleepTime)
    end
end)


RegisterNetEvent("ryze:healPlayer")
AddEventHandler("ryze:healPlayer", function()
    local ped = PlayerPedId()

    ClearPedBloodDamage(ped)
    ResetPedVisibleDamage(ped)
    ClearPedLastWeaponDamage(ped)
end)

local isFreeze = false

RegisterNetEvent("ryze:freezePlayer")
AddEventHandler("ryze:freezePlayer", function()
    local playerPed = PlayerPedId()
    isFreeze        = not isFreeze
    TaskLeaveAnyVehicle(playerPed, 0, 16)
    FreezeEntityPosition(playerPed, isFreeze)
end)


RegisterNetEvent("ryze:repairVehicle")
AddEventHandler("ryze:repairVehicle", function()
    local playerPed = PlayerPedId()
    local vehicle   = GetVehiclePedIsIn(playerPed)
    SetVehicleFixed(vehicle)
    SetVehicleDirtLevel(vehicle, 0.0)
    SetVehicleLights(vehicle, 0)
    SetVehicleBurnout(vehicle, false)
    Citizen.InvokeNative(0x1FD09E7390A74D54, vehicle, 0)
    SetVehicleUndriveable(vehicle, false)
end)
