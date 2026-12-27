-- Variables globales
local isOpen = false
local resourceName = GetCurrentResourceName()
local callback = nil

-- Fonction pour afficher la barre de progression
function ShowProgressBar(data, cb)
    if isOpen then
        return
    end
    
    isOpen = true
    callback = cb
    
    SetNuiFocus(false, false)
    SendNUIMessage({
        type = "showProgressBar",
        data = data
    })
end

-- Callback NUI pour la fin de la barre de progression
RegisterNUICallback("ProgressBarComplete", function(data, cb)
    isOpen = false
    
    if callback then
        callback(data.success)
        callback = nil
    end
    
    cb("ok")
end)

-- Export de la fonction
exports("ShowProgressBar", ShowProgressBar)
