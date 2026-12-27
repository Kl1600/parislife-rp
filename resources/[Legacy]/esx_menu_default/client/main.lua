ESX = exports['es_extended']:getSharedObject()

local soundOn = true
local MenuType = 'default'
local menuOpen = false

-- ==========================
-- Ouverture / Fermeture menu
-- ==========================
local function openMenu(namespace, name, data)
    menuOpen = true
    SendNUIMessage({
        action    = 'openMenu',
        namespace = namespace,
        name      = name,
        data      = data,
    })
end

local function closeMenu(namespace, name)
    menuOpen = false
    SendNUIMessage({
        action    = 'closeMenu',
        namespace = namespace,
        name      = name,
    })
end

ESX.UI.Menu.RegisterType(MenuType, openMenu, closeMenu)

-- ==========================
-- Callbacks NUI
-- ==========================
RegisterNUICallback('menu_submit', function(data, cb)
    local menu = ESX.UI.Menu.GetOpened(MenuType, data._namespace, data._name)
    if menu and menu.submit then menu.submit(data, menu) end
    cb('OK')
end)

RegisterNUICallback('menu_cancel', function(data, cb)
    local menu = ESX.UI.Menu.GetOpened(MenuType, data._namespace, data._name)
    if menu and menu.cancel then menu.cancel(data, menu) end
    cb('OK')
end)

RegisterNUICallback('menu_change', function(data, cb)
    local menu = ESX.UI.Menu.GetOpened(MenuType, data._namespace, data._name)
    if menu then
        local currentIndex
        for i = 1, #data.elements do
            menu.setElement(i, 'value', data.elements[i].value)
            local sel = data.elements[i].selected == true
            menu.setElement(i, 'selected', sel)
            if sel then currentIndex = i end
        end

        if soundOn and currentIndex then
            PlaySoundFrontend(-1, "NAV_UP_DOWN", "HUD_FRONTEND_DEFAULT_SOUNDSET", true)
        end

        if menu.change then menu.change(data, menu) end
    end
    cb('OK')
end)

-- ==========================
-- Gestion des touches via commandes
-- ==========================
local function triggerControl(control)
    if not menuOpen then return end
    SendNUIMessage({
        action  = 'controlPressed',
        control = control
    })
end

-- Commandes (utilisées par RegisterKeyMapping)
RegisterCommand('esx_menu_enter',     function() triggerControl('ENTER') end,     false)
RegisterCommand('esx_menu_backspace', function() triggerControl('BACKSPACE') end, false)
RegisterCommand('esx_menu_up',        function() triggerControl('TOP') end,       false)
RegisterCommand('esx_menu_down',      function() triggerControl('DOWN') end,      false)
RegisterCommand('esx_menu_left',      function() triggerControl('LEFT') end,      false)
RegisterCommand('esx_menu_right',     function() triggerControl('RIGHT') end,     false)

-- KeyMapping (définir les touches par défaut)
RegisterKeyMapping('esx_menu_enter',     'ESX Menu - Valider',  'keyboard', 'RETURN')
RegisterKeyMapping('esx_menu_backspace', 'ESX Menu - Retour',   'keyboard', 'BACK')
RegisterKeyMapping('esx_menu_up',        'ESX Menu - Haut',     'keyboard', 'UP')
RegisterKeyMapping('esx_menu_down',      'ESX Menu - Bas',      'keyboard', 'DOWN')
RegisterKeyMapping('esx_menu_left',      'ESX Menu - Gauche',   'keyboard', 'LEFT')
RegisterKeyMapping('esx_menu_right',     'ESX Menu - Droite',   'keyboard', 'RIGHT')
