-- Variables globales
local isOpen = false
local resourceName = GetCurrentResourceName()
local callback = nil

-- Fonction pour ouvrir le menu de choix de paiement
function ShowChoicePaiement(data, cb)
    if isOpen then
        return
    end
    
    isOpen = true
    callback = cb
    
    SetNuiFocus(true, true)
    SendNUIMessage({
        type = "openPaiement",
        data = data
    })
end

-- Callback NUI pour la réponse du choix de paiement
RegisterNUICallback("ChoicePaiementResponse", function(data, cb)
    SetNuiFocus(false, false)
    isOpen = false
    
    if callback then
        callback(data.value)
        callback = nil
    end
    
    cb("ok")
end)

-- Export de la fonction
exports("ShowChoicePaiement", ShowChoicePaiement)
