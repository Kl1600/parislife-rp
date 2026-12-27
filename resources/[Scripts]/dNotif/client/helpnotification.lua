-- Variables globales
local isVisible = false

-- Fonction pour afficher une notification d'aide
function ShowHelpNotification(message, duration)
    SendNUIMessage({
        type = "showHelpNotification",
        data = {
            message = message,
            duration = duration
        }
    })
    isVisible = true
end

-- Fonction pour masquer la notification d'aide
function HideHelpNotification()
    SendNUIMessage({
        type = "hideHelpNotification"
    })
    isVisible = false
end

-- Exports des fonctions
exports("ShowHelpNotification", ShowHelpNotification)
exports("HideHelpNotification", HideHelpNotification)
