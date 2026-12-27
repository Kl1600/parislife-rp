local _ENV = PRLF_Core.Env("ltd") -- environnement isolé du module (évite les conflits de variables)
if not PRLF_Core.IsEnabled("ltd") then return end

-- =====================================================================
--  Interface NUI du LTD (même design que la tablette mécano)
--  LtdUI.Open(payload, handlers) : ouvre la fenêtre
--    handlers.select(id, cat, text, amount) : bouton d'action
--    handlers.hover(id, cat)                : carte sélectionnée (facultatif)
--    handlers.category(cat)                 : changement d'onglet (facultatif)
--    handlers.close()                       : fermeture (facultatif)
-- =====================================================================
LtdUI = { isOpen = false, handlers = nil, cat = nil, selected = nil, typing = false }

function LtdUI.Open(payload, handlers)
    if LtdUI.isOpen then LtdUI.Close() end
    LtdUI.isOpen   = true
    LtdUI.handlers = handlers or {}
    LtdUI.cat      = payload.cat or (payload.cats and payload.cats[1] and payload.cats[1].id)
    LtdUI.selected = nil
    LtdUI.typing   = false
    payload.action = 'ltdOpen'
    SendNUIMessage(payload)
    SetNuiFocus(true, true)
    -- on peut continuer à marcher pendant que la fenêtre est ouverte
    SetNuiFocusKeepInput(true)
    CreateThread(function()
        while LtdUI.isOpen do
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
            if LtdUI.typing then
                -- pendant qu'on écrit, les touches ne font pas bouger le perso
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

function LtdUI.Update(payload)
    if not LtdUI.isOpen then return end
    payload.action = 'ltdUpdate'
    SendNUIMessage(payload)
end

local function finish()
    local h = LtdUI.handlers
    LtdUI.isOpen, LtdUI.handlers, LtdUI.selected, LtdUI.typing = false, nil, nil, false
    SetNuiFocus(false, false)
    SetNuiFocusKeepInput(false)
    SendNUIMessage({ action = 'ltdClose' }) -- ferme aussi le cadre de l'interface
    if h and h.close then h.close() end
end

function LtdUI.Close()
    if not LtdUI.isOpen then return end
    finish()
end

RegisterNUICallback('ltd_close', function(_, cb)
    cb('ok')
    if LtdUI.isOpen then finish() end
end)

RegisterNUICallback('ltd_typing', function(data, cb)
    LtdUI.typing = data and data.state and true or false
    cb('ok')
end)

RegisterNUICallback('ltd_category', function(data, cb)
    cb('ok')
    LtdUI.cat, LtdUI.selected = data and data.id, nil
    if LtdUI.handlers and LtdUI.handlers.category then LtdUI.handlers.category(LtdUI.cat) end
end)

RegisterNUICallback('ltd_hover', function(data, cb)
    cb('ok')
    LtdUI.selected = data and data.id
    if LtdUI.handlers and LtdUI.handlers.hover then LtdUI.handlers.hover(LtdUI.selected, LtdUI.cat) end
end)

RegisterNUICallback('ltd_select', function(data, cb)
    cb('ok')
    if not data or type(data.id) ~= 'string' then return end
    if LtdUI.handlers and LtdUI.handlers.select then
        LtdUI.handlers.select(data.id, data.cat, data.text, tonumber(data.amount))
    end
end)

AddEventHandler('onResourceStop', function(res)
    if res == GetCurrentResourceName() and LtdUI.isOpen then SetNuiFocus(false, false) end
end)

-- ---------------------------------------------------------------- outils communs
function LtdMoney(n)
    local s = tostring(math.floor(tonumber(n) or 0)):reverse():gsub('(%d%d%d)', '%1 '):reverse():gsub('^ ', '')
    return s .. ' €'
end

-- nom affiché sans l'étoile du menu d'origine (« ⭐ Cola » -> « Cola »)
function LtdClean(label)
    return (tostring(label or ''):gsub('^[^%w%(]+', ''))
end

-- photo du visage (personnages chargés autour de toi uniquement)
local headshots = {}
function LtdHeadshot(ped)
    if not ped or ped == 0 or not DoesEntityExist(ped) then return nil end
    local h = RegisterPedheadshotTransparent(ped)
    local t = GetGameTimer() + 2000
    while not IsPedheadshotReady(h) or not IsPedheadshotValid(h) do
        if GetGameTimer() > t then UnregisterPedheadshot(h) return nil end
        Wait(0)
    end
    headshots[#headshots + 1] = h
    local txd = GetPedheadshotTxdString(h)
    return ('https://nui-img/%s/%s'):format(txd, txd)
end

function LtdFreeHeadshots()
    for _, h in ipairs(headshots) do UnregisterPedheadshot(h) end
    headshots = {}
end

-- métier LTD du joueur (ltd, ltdsud, ltdnord) ou nil
function LtdMyShop()
    local pd = ESX and ESX.GetPlayerData() or {}
    if pd.job and Config.rLTD[pd.job.name] then return pd.job.name, pd.job end
    return nil
end
