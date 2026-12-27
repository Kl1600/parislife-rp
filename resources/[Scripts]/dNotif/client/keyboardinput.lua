-- Variables globales
local isOpen = false
local resourceName = GetCurrentResourceName()
local callback = nil

-- Fonction pour ouvrir le clavier virtuel
function ShowKeyboardInput(data, cb)
    if isOpen then
        return
    end
    
    isOpen = true
    callback = cb
    
    SetNuiFocus(true, true)
    SendNUIMessage({
        type = "open",
        data = data
    })
end

-- Callback NUI pour la réponse du clavier
RegisterNUICallback("KeyboardInputResponse", function(data, cb)
    SetNuiFocus(false, false)
    isOpen = false
    
    if callback then
        callback(data.value)
        callback = nil
    end
    
    cb("ok")
end)

-- Fonction pour fermer le clavier
function CloseKeyboardInput()
    if not isOpen then
        return
    end
    
    SetNuiFocus(false, false)
    SendNUIMessage({
        type = "close"
    })
    isOpen = false
end

-- Exports des fonctions
exports("ShowKeyboardInput", ShowKeyboardInput)
exports("CloseKeyboardInput", CloseKeyboardInput)
