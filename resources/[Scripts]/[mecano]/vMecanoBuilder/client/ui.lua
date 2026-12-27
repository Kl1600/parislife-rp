-- =====================================================================
--  Interface NUI du mécano (même design que la location Parislife)
--  MecaUI.Open(payload, handlers) : ouvre la fenêtre
--    handlers.select(id, cat, text)  : bouton d'action
--    handlers.hover(id, cat)          : carte sélectionnée (facultatif)
--    handlers.category(cat)           : changement d'onglet (facultatif)
--    handlers.close()                 : fermeture (facultatif)
-- =====================================================================
MecaUI = { isOpen = false, handlers = nil, cat = nil, selected = nil }

function MecaUI.Open(payload, handlers)
    MecaUI.isOpen   = true
    MecaUI.handlers = handlers or {}
    MecaUI.cat      = payload.cat or (payload.cats and payload.cats[1] and payload.cats[1].id)
    MecaUI.selected = nil
    payload.action  = 'open'
    SendNUIMessage(payload)
    SetNuiFocus(true, true)
    -- on peut continuer à marcher pendant que la fenêtre est ouverte
    SetNuiFocusKeepInput(true)
    MecaUI.typing = false
    CreateThread(function()
        while MecaUI.isOpen do
            Wait(0)
            DisableControlAction(0, 1, true)    -- regarder gauche/droite (la souris sert au menu)
            DisableControlAction(0, 2, true)    -- regarder haut/bas
            DisableControlAction(0, 24, true)   -- tirer
            DisableControlAction(0, 25, true)   -- viser
            DisableControlAction(0, 37, true)   -- roue des armes
            DisableControlAction(0, 140, true)  -- coup de poing
            DisableControlAction(0, 141, true)
            DisableControlAction(0, 142, true)
            DisableControlAction(0, 199, true)  -- pause (P)
            DisableControlAction(0, 200, true)  -- pause (Échap) : Échap ferme le menu
            DisableControlAction(0, 322, true)  -- Échap
            DisableControlAction(0, 245, true)  -- chat
            if MecaUI.typing then
                -- pendant qu'on écrit une annonce, les touches ne font pas bouger le perso
                DisableAllControlActions(0)
            end
        end
        SetNuiFocusKeepInput(false)
        -- Échap a fermé le menu : on bloque la pause un court instant pour que la carte ne s'ouvre pas
        local untilT = GetGameTimer() + 600
        while GetGameTimer() < untilT do
            Wait(0)
            DisableControlAction(0, 199, true)
            DisableControlAction(0, 200, true)
            DisableControlAction(0, 322, true)
        end
    end)
end

RegisterNUICallback('typing', function(data, cb)
    MecaUI.typing = data.state and true or false
    cb('ok')
end)

function MecaUI.Update(payload)
    if not MecaUI.isOpen then return end
    payload.action = 'update'
    SendNUIMessage(payload)
end

function MecaUI.Close()
    if not MecaUI.isOpen then return end
    local h = MecaUI.handlers
    MecaUI.isOpen, MecaUI.handlers, MecaUI.selected = false, nil, nil
    SetNuiFocus(false, false)
    SetNuiFocusKeepInput(false)
    SendNUIMessage({ action = 'close' })
    if h and h.close then h.close() end
end

RegisterNUICallback('close', function(_, cb)
    cb('ok')
    local h = MecaUI.handlers
    MecaUI.isOpen, MecaUI.handlers, MecaUI.selected = false, nil, nil
    SetNuiFocus(false, false)
    SetNuiFocusKeepInput(false)
    if h and h.close then h.close() end
end)

RegisterNUICallback('category', function(data, cb)
    cb('ok')
    MecaUI.cat, MecaUI.selected = data.id, nil
    if MecaUI.handlers and MecaUI.handlers.category then MecaUI.handlers.category(data.id) end
end)

RegisterNUICallback('hover', function(data, cb)
    cb('ok')
    MecaUI.selected = data.id
    if MecaUI.handlers and MecaUI.handlers.hover then MecaUI.handlers.hover(data.id, MecaUI.cat) end
end)

RegisterNUICallback('select', function(data, cb)
    cb('ok')
    if MecaUI.handlers and MecaUI.handlers.select then MecaUI.handlers.select(data.id, data.cat, data.text) end
end)

AddEventHandler('onResourceStop', function(res)
    if res == GetCurrentResourceName() and MecaUI.isOpen then SetNuiFocus(false, false) end
end)
