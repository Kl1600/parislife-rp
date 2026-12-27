-- Variables globales
local isVisible = false
local defaultButtons = {
    E = "Utiliser",
    F = "Entrer", 
    G = "Ouvrir"
}

-- Fonction pour valider les boutons d'instruction
local function validateButtons(buttons)
    if buttons and type(buttons) == "table" then
        return buttons
    end
    return defaultButtons
end

-- Fonction pour basculer l'affichage des boutons d'instruction
local function toggleInstructionalDisplay(show, buttons)
    if buttons then
        SendNUIMessage({
            type = "SET_INSTRUCTIONAL_BUTTONS",
            buttons = buttons
        })
    end
    
    SendNUIMessage({
        type = "TOGGLE_DISPLAY",
        show = show
    })
    
    isVisible = show
    SetNuiFocus(false, false)
end

-- Fonction pour afficher les boutons d'instruction
function ShowInstructionalButtons(buttons)
    local validatedButtons = validateButtons(buttons)
    toggleInstructionalDisplay(true, validatedButtons)
    return true
end

-- Fonction pour masquer les boutons d'instruction
function HideInstructionalButtons()
    if isVisible then
        toggleInstructionalDisplay(false)
        return true
    end
    return false
end

-- Fonction pour vérifier si les boutons sont visibles
function IsInstructionalVisible()
    return isVisible
end

-- Fonction pour mettre à jour les boutons d'instruction
function UpdateInstructionalButtons(buttons)
    if isVisible then
        local validatedButtons = validateButtons(buttons)
        toggleInstructionalDisplay(true, validatedButtons)
        return true
    end
    return false
end

-- Exports des fonctions
exports("ShowInstructionalButtons", ShowInstructionalButtons)
exports("HideInstructionalButtons", HideInstructionalButtons)
exports("IsInstructionalVisible", IsInstructionalVisible)
exports("UpdateInstructionalButtons", UpdateInstructionalButtons)
