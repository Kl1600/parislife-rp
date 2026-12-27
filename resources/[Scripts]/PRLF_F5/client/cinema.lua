-- =====================================================================
--  MODE CINÉMATIQUE (menu F5 > Divers, ou /cinema)
--  Bandes noires en haut et en bas, HUD et mini-carte masqués.
-- =====================================================================
CinemaMode = false

local BAR_HEIGHT = 0.12 -- hauteur de chaque bande noire (part de l'écran)

function SetCinemaMode(active)
    active = active == true
    if CinemaMode == active then return end
    CinemaMode = active

    TriggerEvent('prlf_hud:cinema', active) -- cache le HUD Parislife (PRLF_HUDF)

    if active then
        CreateThread(function()
            while CinemaMode do
                HideHudAndRadarThisFrame()
                DrawRect(0.5, BAR_HEIGHT / 2, 1.0, BAR_HEIGHT, 0, 0, 0, 255)
                DrawRect(0.5, 1.0 - BAR_HEIGHT / 2, 1.0, BAR_HEIGHT, 0, 0, 0, 255)
                Wait(0)
            end
        end)
    end
end

RegisterCommand('cinema', function()
    SetCinemaMode(not CinemaMode)
end, false)

AddEventHandler('onResourceStop', function(res)
    if res == GetCurrentResourceName() and CinemaMode then
        TriggerEvent('prlf_hud:cinema', false)
    end
end)
