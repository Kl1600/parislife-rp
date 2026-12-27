-- Variables globales
local isOpen = false
local resourceName = GetCurrentResourceName()
local callback = nil

-- Fonction pour ouvrir le menu de choix
function ShowChoiceInput(data, cb)
    if isOpen then
        return
    end
    
    isOpen = true
    callback = cb
    
    SetNuiFocus(true, true)
    SendNUIMessage({
        type = "openChoice",
        data = data
    })
end

-- Callback NUI pour la réponse du choix
RegisterNUICallback("ChoiceInputResponse", function(data, cb)
    SetNuiFocus(false, false)
    isOpen = false
    
    if callback then
        callback(data.value)
        callback = nil
    end
    
    cb("ok")
end)

-- Export de la fonction
exports("ShowChoiceInput", ShowChoiceInput)
