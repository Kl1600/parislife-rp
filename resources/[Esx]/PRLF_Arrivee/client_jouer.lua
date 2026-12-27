-- =====================================================================
--  ParislifeRP : écran « Jouer » (client)
--  PRLF_creator envoie « prlf_jouer:show » au lieu d'ouvrir directement la ville.
--  On répond « prlf_jouer:ack » pour dire qu'on prend la main, puis
--  « prlf_jouer:done » quand le joueur a cliqué sur Jouer.
-- =====================================================================
local ESX = exports['es_extended']:getSharedObject()
local cam, open = nil, false

local function StartCamera()
    local c = ConfigJouer.Camera
    cam = CreateCamWithParams('DEFAULT_SCRIPTED_CAMERA', c.coords.x, c.coords.y, c.coords.z,
        c.pitch or 0.0, 0.0, c.heading or 0.0, c.fov or 60.0, false, 0)
    SetCamActive(cam, true)
    RenderScriptCams(true, false, 0, true, true)
    SetFocusPosAndVel(c.coords.x, c.coords.y, c.coords.z, 0.0, 0.0, 0.0)
    -- caméra fixe : on cache juste le HUD tant que le menu est ouvert
    CreateThread(function()
        while open and cam do
            HideHudAndRadarThisFrame()
            Wait(0)
        end
    end)
end

local function StopCamera()
    if cam then
        RenderScriptCams(false, false, 0, true, true)
        DestroyCam(cam, false)
        cam = nil
    end
    ClearFocus()
end

AddEventHandler('prlf_jouer:show', function()
    if not ConfigJouer.Enabled or open then return end
    open = true
    TriggerEvent('prlf_jouer:ack')
    ESX.TriggerServerCallback('prlf_jouer:getInfos', function(infos)
        if not infos then
            open = false
            TriggerEvent('prlf_jouer:done')
            return
        end
        StartCamera()
        Wait(400)
        DoScreenFadeIn(600)
        infos.action = 'jouer_show'
        infos.serverName = ConfigJouer.ServerName
        SendNUIMessage(infos)
        SetNuiFocus(true, true)
        -- d'autres scripts peuvent reprendre la souris au chargement : on la garde tant que l'écran est ouvert,
        -- et Entrée / E lancent aussi la partie (même si la souris ne répond pas)
        CreateThread(function()
            local t = 0
            while open do
                if t % 15 == 0 then
                    SetNuiFocus(true, true)
                    SetNuiFocusKeepInput(false)
                end
                if IsControlJustPressed(0, 191) or IsControlJustPressed(0, 38)
                    or IsDisabledControlJustPressed(0, 191) or IsDisabledControlJustPressed(0, 38) then
                    CreateThread(Play)
                    break
                end
                t = t + 1
                Wait(0)
            end
        end)
    end)
end)

local function Play()
    if not open then return end
    -- open passe à false AVANT tout : sinon la boucle qui garde la souris la redonne pendant le fondu
    open = false
    SetNuiFocus(false, false)
    SetNuiFocusKeepInput(false)
    SendNUIMessage({ action = 'jouer_hide' })
    DoScreenFadeOut(400)
    Wait(450)
    StopCamera()
    SetNuiFocus(false, false) -- sécurité : souris rendue au jeu
    TriggerEvent('prlf_jouer:done')
end

RegisterNUICallback('jouer', function(_, cb)
    cb('ok')
    Play()
end)

AddEventHandler('onResourceStop', function(r)
    if r ~= GetCurrentResourceName() or not open then return end
    SetNuiFocus(false, false)
    StopCamera()
    TriggerEvent('prlf_jouer:done')
end)
