-- =====================================================================
--  ParislifeRP : fermeture fiable de l'écran de chargement
--  Avant : fermé uniquement sur « playerSpawned ». Si cet événement arrivait
--  trop tôt ou pas du tout (multipersonnage, reconnexion…), la page de
--  chargement restait ouverte en arrière-plan : son curseur maison restait
--  figé à l'écran et la souris pouvait rester « bloquée ».
-- =====================================================================
local closed = false

local function closeLoading(reason)
    if closed then return end
    closed = true
    ShutdownLoadingScreen()
    ShutdownLoadingScreenNui()
    print(('[esx_loading] écran de chargement fermé (%s)'):format(reason))
end

AddEventHandler('playerSpawned', function() closeLoading('playerSpawned') end)
RegisterNetEvent('esx:playerLoaded', function() closeLoading('esx:playerLoaded') end)

-- filet de sécurité : si rien n'a fermé l'écran, on le ferme quand le joueur est en jeu
CreateThread(function()
    while not NetworkIsSessionStarted() do Wait(500) end
    local start = GetGameTimer()
    while not closed do
        Wait(1000)
        local ped = PlayerPedId()
        -- personnage visible et contrôlable depuis 5 s, ou 3 min écoulées : on ferme
        if (DoesEntityExist(ped) and IsEntityVisible(ped) and not IsPlayerSwitchInProgress()
            and IsScreenFadedIn() and GetGameTimer() - start > 5000) or GetGameTimer() - start > 180000 then
            closeLoading('sécurité')
        end
    end
end)

-- /souris : débloque la souris si un menu l'a gardée (touche à tout le monde, sans risque)
RegisterCommand('souris', function()
    closed = false
    closeLoading('commande /souris')
    SetNuiFocus(false, false)
    SetNuiFocusKeepInput(false)
end, false)
