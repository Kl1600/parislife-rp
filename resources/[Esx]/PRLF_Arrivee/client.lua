-- ============================================================
--  Guide d'arrivée : bulle NUI au-dessus de la destination
-- ============================================================

local guideActive = false
local promptVisible = false

-- Notifications dNotif style « Parislife RP » (logo, titre, sous-titre),
-- identiques à PRLF_Core et esx_shop. Repli ESX si dNotif est absent.
function SotekNotify(msg)
    local n = GuideConfig.Notif or {}
    msg = tostring(msg or '')
    if GetResourceState('dNotif') == 'started' then
        exports['dNotif']:SendBrandNotif(msg, n.time or 5000, n.subtitle or 'Bienvenue')
    elseif GetResourceState('es_extended') == 'started' then
        TriggerEvent('esx:showNotification', msg)
    else
        BeginTextCommandThefeedPost('STRING')
        AddTextComponentSubstringPlayerName(msg)
        EndTextCommandThefeedPostTicker(false, true)
    end
end
local Notify = SotekNotify

-- Bulle NUI (même rendu que le prompt de PRLF_Loc)
local function ShowGuidePrompt(x, y, dist)
    SendNUIMessage({
        action   = 'showGuide',
        x        = x,
        y        = y,
        distance = math.floor(dist + 0.5),
        title    = GuideConfig.Prompt.title,
        subtitle = GuideConfig.Prompt.subtitle,
    })
    promptVisible = true
end

local function HideGuidePrompt()
    if promptVisible then
        SendNUIMessage({ action = 'hideGuide' })
        promptVisible = false
    end
end

AddEventHandler('onResourceStop', function(res)
    if res == GetCurrentResourceName() then HideGuidePrompt() end
end)

-- Le joueur a-t-il vraiment repris la main après le spawn ?
local function IsPlayerFree(ped)
    return IsScreenFadedIn()
        and not IsPlayerSwitchInProgress()
        and GetRenderingCam() == -1
        and IsPlayerControlOn(PlayerId())
        and not IsPedInAnyVehicle(ped, false)
        and not IsEntityDead(ped)
        and IsEntityVisible(ped)
end

local function WaitForSpawn()
    local start = GetGameTimer()
    while GetGameTimer() - start < 5 * 60 * 1000 do
        local ped = PlayerPedId()
        if IsPlayerFree(ped) and #(GetEntityCoords(ped) - GuideConfig.Destination) < GuideConfig.StartRadius then
            Wait(1500)
            return true
        end
        Wait(500)
    end
    return false
end

local function StartGuide()
    if guideActive or not GuideConfig.Enabled then return end
    guideActive = true

    local dest = GuideConfig.Destination
    local cfg = GuideConfig.Prompt
    local promptPos = dest + vector3(0.0, 0.0, cfg.height)
    local started = GetGameTimer()
    local arrived = false

    -- Itinéraire GPS sur la mini-map (optionnel)
    local blip
    if GuideConfig.ShowGpsRoute then
        blip = AddBlipForCoord(dest.x, dest.y, dest.z)
        SetBlipSprite(blip, 280)
        SetBlipColour(blip, 3)
        SetBlipScale(blip, 0.9)
        SetBlipRoute(blip, true)
        SetBlipRouteColour(blip, 3)
        BeginTextCommandSetBlipName('STRING')
        AddTextComponentSubstringPlayerName(cfg.title)
        EndTextCommandSetBlipName(blip)
    end

    CreateThread(function()
        while guideActive do
            local ped = PlayerPedId()
            local dist = #(GetEntityCoords(ped) - dest)

            if dist < GuideConfig.ReachRadius then
                arrived = true
                break
            end

            if IsEntityDead(ped) or (GetGameTimer() - started) > GuideConfig.Timeout * 1000 then
                break
            end

            if dist > cfg.hideUnder then
                local onScreen, x, y = GetScreenCoordFromWorldCoord(promptPos.x, promptPos.y, promptPos.z)
                if onScreen then
                    ShowGuidePrompt(x, y, dist)
                else
                    HideGuidePrompt()
                end
                Wait(0)
            else
                HideGuidePrompt()
                Wait(200)
            end
        end

        guideActive = false
        HideGuidePrompt()
        if blip and DoesBlipExist(blip) then
            SetBlipRoute(blip, false)
            RemoveBlip(blip)
        end

        if arrived then
            PlaySoundFrontend(-1, 'CHECKPOINT_PERFECT', 'HUD_MINI_GAME_SOUNDSET', true)
            Notify(GuideConfig.Messages.arrived)
        end
    end)
end

-- =====================================================================
--  ÉCRAN D'ACCUEIL
-- =====================================================================

local welcomeOpen = false
local afterWelcome = nil

local function GetFirstName(data)
    if type(data) == 'table' and data.firstname and data.firstname ~= '' then
        return data.firstname
    end
    local ok, name = pcall(function()
        local ESX = exports['es_extended']:getSharedObject()
        local pd = ESX and ESX.GetPlayerData and ESX.GetPlayerData() or {}
        return pd.firstName or pd.firstname
    end)
    return ok and name or ''
end

local function OpenWelcome(data, onClose)
    local w = GuideConfig.Welcome
    if not w or not w.Enabled then
        if onClose then onClose() end
        return
    end

    welcomeOpen = true
    afterWelcome = onClose

    -- ParislifeRP : vidéo d'intro (impossible à passer) à la place des étapes
    if w.Video and w.Video.file and w.Video.file ~= '' then
        SendNUIMessage({
            action    = 'openIntro',
            file      = w.Video.file,
            fallback  = w.Video.fallback,
            volume    = w.Video.volume,
            subtitles = w.Video.subtitles,
        })
        SetNuiFocus(true, false) -- clavier capté (pas de souris), le jeu ne reçoit plus les touches
        local ped = PlayerPedId()
        FreezeEntityPosition(ped, true)
        SetEntityInvincible(ped, true)
        CreateThread(function()
            while welcomeOpen do
                DisableAllControlActions(0)
                DisableControlAction(0, 199, true) -- pause (P)
                DisableControlAction(0, 200, true) -- pause (Échap)
                HideHudAndRadarThisFrame()
                if IsPauseMenuActive() then SetFrontendActive(false) end
                Wait(0)
            end
            local p = PlayerPedId()
            FreezeEntityPosition(p, false)
            SetEntityInvincible(p, false)
        end)
        return
    end

    SendNUIMessage({
        action  = 'openWelcome',
        name    = GetFirstName(data),
        steps   = w.steps,
        discord = w.discord,
        button  = w.button,
        voiceVolume = w.voiceVolume,
        gift    = GuideConfig.Gift and GuideConfig.Gift.Enabled and GuideConfig.Gift or nil,
    })
    SetNuiFocus(true, true)
end

RegisterNUICallback('closeWelcome', function(_, cb)
    cb('ok')
    if not welcomeOpen then return end
    welcomeOpen = false
    SetNuiFocus(false, false)
    PlaySoundFrontend(-1, 'SELECT', 'HUD_FRONTEND_DEFAULT_SOUNDSET', true)

    -- cadeau de bienvenue (le serveur vérifie qu'il n'a jamais été donné)
    if GuideConfig.Gift and GuideConfig.Gift.Enabled then
        TriggerServerEvent('prlf_arrivee:claimGift')
    end

    local fn = afterWelcome
    afterWelcome = nil
    if fn then CreateThread(fn) end
end)

AddEventHandler('onResourceStop', function(res)
    if res == GetCurrentResourceName() and welcomeOpen then
        SetNuiFocus(false, false)
    end
end)

-- =====================================================================
--  DÉCLENCHEMENT
--  Modules.SaveSkin (client/function/skin.lua) envoie cet événement
--  à la fin de la création : accueil au spawn, puis guide.
-- =====================================================================

-- ParislifeRP : après la vidéo, la quête de bienvenue (config_quete.lua) prend le relais.
-- Sa 1re étape est déjà la location de véhicules. Quête désactivée : on garde l'ancien guide.
local function AfterWelcome()
    if QueteConfig and QueteConfig.Enabled ~= false then
        TriggerEvent('prlf_quete:begin')
    else
        StartGuide()
    end
end

AddEventHandler('sotekCharCreator:creationFinished', function(data)
    CreateThread(function()
        if WaitForSpawn() then
            OpenWelcome(data, AfterWelcome)
        end
    end)
end)

exports('StartArrivalGuide', StartGuide)
exports('OpenWelcome', function() OpenWelcome(nil) end)

if GuideConfig.DevCommands then
    RegisterCommand('guidetest', function()
        guideActive = false
        Wait(300)
        StartGuide()
    end, false)

    RegisterCommand('welcometest', function()
        guideActive = false
        Wait(300)
        OpenWelcome(nil, StartGuide)
    end, false)
end


RegisterNetEvent('prlf_arrivee:giftReceived', function(summary)
    PlaySoundFrontend(-1, 'PROPERTY_PURCHASE', 'HUD_AWARDS', true)
    local g = GuideConfig.Gift or {}
    Notify((g.message or "Cadeau de bienvenue : %s"):format(summary or ''))
end)
