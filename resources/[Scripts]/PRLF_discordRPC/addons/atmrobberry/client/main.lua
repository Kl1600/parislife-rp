-- =====================================================================
--  Plus d'ox_target : en s'approchant d'un distributeur, la bulle « E Pirater l'ATM »
--  apparaît au-dessus, uniquement si le joueur a l'objet de piratage (telhack)
-- =====================================================================
local ATM_HASHES = {}
for _, m in ipairs(AtmRobbery.AtmModels) do ATM_HASHES[#ATM_HASHES + 1] = joaat(m) end
local PROMPT_DIST, hasHackItem, nearAtm, lockedUntil = 1.6, false, nil, 0

-- l'objet est vérifié dans l'inventaire ox_inventory (une fois par seconde)
CreateThread(function()
    while true do
        local ok, count = pcall(function() return exports.ox_inventory:Search('count', AtmRobbery.HackingItem) end)
        hasHackItem = ok and (tonumber(count) or 0) > 0
        Wait(1000)
    end
end)

-- recherche du distributeur le plus proche
CreateThread(function()
    while true do
        local found = nil
        if hasHackItem and not IsPedInAnyVehicle(PlayerPedId(), false) then
            local pos = GetEntityCoords(PlayerPedId())
            for _, hash in ipairs(ATM_HASHES) do
                local obj = GetClosestObjectOfType(pos.x, pos.y, pos.z, PROMPT_DIST, hash, false, false, false)
                if obj ~= 0 and DoesEntityExist(obj) then
                    local _, max = GetModelDimensions(hash)
                    found = { entity = obj, top = GetOffsetFromEntityInWorldCoords(obj, 0.0, 0.0, max.z + 0.15) }
                    break
                end
            end
        end
        nearAtm = found
        Wait(found and 250 or 700)
    end
end)

-- bulle + touche E
CreateThread(function()
    while true do
        local atm = nearAtm
        if atm and hasHackItem and GetGameTimer() > lockedUntil and not lib.progressActive() and not PRLF_SkillCheckActive() and not AtmHacking and DoesEntityExist(atm.entity) then
            PRLF_DrawPill(atm.top, 'E', "Pirater l'ATM")
            if IsControlJustReleased(0, 38) then
                lockedUntil = GetGameTimer() + 5000
                TriggerEvent('mns-atmrobbery_hack', { entity = atm.entity })
            end
            Wait(0)
        else
            Wait(250)
        end
    end
end)
 
local function showFleeWarning()
    -- bandeau Parislife (même design que la bulle « E … » de PRLF_Core)
    PRLF_ShowBanner(L('ltd.flee_warning'), 30000)
end
 
RegisterNetEvent('mns-atmrobbery_hack')
AddEventHandler('mns-atmrobbery_hack', function(data)
    local entity = data.entity
    local atmModel = GetEntityModel(entity)
 
    if entity and DoesEntityExist(entity) then
        local atmCoords = GetEntityCoords(entity)
        if not IsPedHeadingTowardsPosition(PlayerPedId(), atmCoords.x, atmCoords.y, atmCoords.z, 10.0) then
            TaskTurnPedToFaceCoord(PlayerPedId(), atmCoords.x, atmCoords.y, atmCoords.z, 1500)
        end
 
        local hasElectronicKit = lib.callback.await('mns-atmrobbery:server:hasItem', false, AtmRobbery.HackingItem)
        if not hasElectronicKit then
            ESX.ShowNotification("Vous avez besoin d'un kit électronique pour pirater ce DAB")
            return
        end
 
 
        local enoughpolice = lib.callback.await('mns-atmrobbery:checkforpolice', false)
        if enoughpolice then
            local checktime, remainingTime, reason = lib.callback.await('mns-atmrobbery:checktime', false, atmCoords,
                'hack')
            if checktime then
                Wait(1000)
                if AtmRobbery.Police.notify then
                    TriggerServerEvent('mns-atmrobbery:server:policeAlert')
                end
                -- piratage automatique : le joueur utilise le distributeur, il n'a rien à faire
                TriggerEvent('mns-atmrobbery:StartMinigame', entity, atmCoords, atmModel)
            else
                local minutes = math.floor(remainingTime / 60)
                local seconds = remainingTime % 60
                local timeString = string.format("%02d:%02d", minutes, seconds)
                local cooldownMsg = (reason == "playerCooldowns" and "Vous avez déjà braqué un DAB" or "Cette ATM a déjà été braquée")
 
                ESX.ShowNotification("Vous devez attendre " .. timeString .. " minutes avant de braquer un autre DAB (" .. cooldownMsg .. ")")
            end
        else
            ESX.ShowNotification("Pas assez de policiers en service")
        end
    end
end)
 
RegisterNetEvent('mns-atmrobbery:StartMinigame')
AddEventHandler('mns-atmrobbery:StartMinigame', function(entity, atmCoords)
    -- même déroulé que le script OffSey : animation d'utilisation du DAB (insertion de carte…)
    -- puis réussite automatique, sans mini-jeu à jouer
    AtmHacking = true
    local ped = PlayerPedId()
    -- le joueur se tourne face au distributeur
    local pos = GetEntityCoords(ped)
    SetEntityHeading(ped, GetHeadingFromVector_2d(atmCoords.x - pos.x, atmCoords.y - pos.y))

    local enterDict, baseDict = 'anim@amb@prop_human_atm@interior@male@enter', 'anim@amb@prop_human_atm@interior@male@base'
    LoadAnimDict(enterDict)
    LoadAnimDict(baseDict)
    TaskPlayAnim(ped, enterDict, 'enter', 8.0, 8.0, -1, 0, 0, false, false, false)

    local start = GetGameTimer()
    local duration = AtmRobbery.Hacking.AutoHackDuration or 10000
    local looping = false
    local cancelled = false

    -- pendant le jeu : joueur figé, plus de mini-map ni de HUD
    local radarWasOn = not IsRadarHidden()
    DisplayRadar(false)
    FreezeEntityPosition(ped, true)
    TriggerEvent('prlf:hudVisibility', false)   -- pour les HUD qui écoutent cet événement
    LocalPlayer.state:set('hideHud', true, false)

    -- jeu d'empreinte du casino (addons/fingerprint) qui se joue tout seul
    local done = false
    TriggerEvent('utk_fingerprint:StartAuto', AtmRobbery.Hacking.FingerprintLevels or 2, function()
        done = true
    end, AtmRobbery.Hacking.FingerprintSpeed or 180)

    while not done or GetGameTimer() - start < duration do
        DisableAllControlActions(0) -- ni bouger, ni tourner la caméra, ni sortir une arme
        DisableAllControlActions(1)
        DisableAllControlActions(2)
        EnableControlAction(0, 249, true) -- garder la touche push-to-talk
        HideHudAndRadarThisFrame()
        if not looping and not IsEntityPlayingAnim(ped, enterDict, 'enter', 3) then
            TaskPlayAnim(ped, baseDict, 'base', 8.0, 8.0, -1, 1, 0, false, false, false)
            looping = true
        end
        if IsEntityDead(ped) then
            cancelled = true
            break
        end
        Wait(0)
    end

    FreezeEntityPosition(ped, false)
    if radarWasOn then DisplayRadar(true) end
    TriggerEvent('prlf:hudVisibility', true)
    LocalPlayer.state:set('hideHud', false, false)
    ClearPedTasks(ped)
    AtmHacking = false

    if cancelled then
        TriggerServerEvent('mns-atmrobbery:MinigameResult', false)
        ESX.ShowNotification("Braquage du DAB interrompu")
        return
    end
    showFleeWarning()
    LootATM(atmCoords)
end)

function LootATM(atmCoords)
    -- plus de barre de progression : l'argent est récupéré directement
    TriggerServerEvent('mns-atmrobbery:GiveReward', atmCoords, 'hack')
end
 
AddEventHandler('progressBar:cancel', function(data)
    if data and data.label == 'Initialisation du piratage' then
        local playerPed = PlayerPedId()
        local tablets = GetGamePool('CObject')
 
        for i = 1, #tablets do
            if GetEntityModel(tablets[i]) == `prop_cs_tablet` and IsEntityAttachedToEntity(tablets[i], playerPed) then
                DeleteEntity(tablets[i])
            end
        end
 
        ClearPedTasks(playerPed)
    end
end)