-- =====================================================================
--  ParislifeRP : moteur du menu F5 (repris de « lib », intégré à PRLF_F5)
--  Même fonctionnement que RageUI : CreateMenu / CreateSubMenu / IsVisible,
--  Button, List, Checkbox, Slide, Separator. L'affichage est en HTML (html/).
--  Ajouts : Lib.Refresh(), Lib.IsOpen(), Lib.OnClosed(), onUnactive sur les boutons.
-- =====================================================================
Lib = {}

local currentMenu = nil
local currentIndex = 1
local menus = {}
local menuCallbacks = {}
local menuClosed = {}
local menuIndexes = {}
local isMenuOpen = false
local imageSetThisFrame = false

local function soundsOn()
    local v = GetResourceKvpString("PRLF_F5_Sounds")
    return v == nil or v == "true"
end

-- icônes -> émojis (affichés devant le titre, comme dans la lib d'origine)
local EMOJI = {
    ["fa-arrow-down"]="⬇️", ["fa-arrow-up"]="⬆️", ["fa-briefcase"]="💼", ["fa-building-columns"]="🏦",
    ["fa-camera"]="📸", ["fa-car"]="🚗", ["fa-car-side"]="🚘", ["fa-circle-dot"]="⏺️", ["fa-clapperboard"]="🎬",
    ["fa-clone"]="🔑", ["fa-crown"]="👑", ["fa-cube"]="📦", ["fa-cubes"]="🧱", ["fa-door-open"]="🚪",
    ["fa-file-invoice"]="🧾", ["fa-film"]="🎞️", ["fa-folder"]="📁", ["fa-gas-pump"]="⛽", ["fa-gear"]="⚙️",
    ["fa-gem"]="💎", ["fa-gift"]="🎁", ["fa-glasses"]="🕶️", ["fa-gun"]="🔫", ["fa-hand-fist"]="✊",
    ["fa-id-badge"]="🆔", ["fa-id-card"]="🪪", ["fa-key"]="🔑", ["fa-list"]="📋", ["fa-location-dot"]="📍",
    ["fa-magnifying-glass"]="🔎", ["fa-map"]="🗺️", ["fa-money-bill-wave"]="💵", ["fa-music"]="🎵",
    ["fa-oil-can"]="🛢️", ["fa-person-walking"]="🚶", ["fa-power-off"]="🔌", ["fa-receipt"]="📜",
    ["fa-sack-dollar"]="💰", ["fa-sack-xmark"]="💸", ["fa-shirt"]="👕", ["fa-skull"]="💀", ["fa-star"]="⭐",
    ["fa-stop"]="⏹️", ["fa-store"]="🛒", ["fa-trash"]="🗑️", ["fa-user"]="👤", ["fa-user-minus"]="➖",
    ["fa-user-plus"]="➕", ["fa-users"]="👪", ["fa-video"]="🎥", ["fa-volume-high"]="🔊", ["fa-wallet"]="💸",
    ["fa-window-maximize"]="🪟", ["fa-xmark"]="❌", ["fa-palette"]="🎨", ["fa-sliders"]="🎚️",
}

local function selectableOf(menu)
    local t = {}
    for _, el in ipairs(menu.elements or {}) do
        if not el.separator then t[#t + 1] = el end
    end
    return t
end

function Lib.CreateMenu(title, subtitle)
    local id = #menus + 1
    local menu = { id = id, title = title, subtitle = subtitle, elements = {}, parent = nil }
    menus[id] = menu
    return menu
end

function Lib.CreateSubMenu(parent, title, subtitle)
    local submenu = Lib.CreateMenu(title or parent.title, subtitle or parent.subtitle)
    submenu.parent = parent
    return submenu
end

function Lib.IsVisible(menu, callback)
    if not menu then return print("[PRLF_F5] menu inconnu dans Lib.IsVisible") end
    menuCallbacks[menu.id] = callback
end

-- fonction appelée quand on quitte ce menu (retour ou fermeture)
function Lib.OnClosed(menu, fn)
    menuClosed[menu.id] = fn
end

function Lib.IsOpen() return isMenuOpen end
function Lib.Current() return currentMenu end

-- ParislifeRP : un seul rendu à la fois. Avant, si un menu attendait quelque chose
-- (chargement d'un modèle…) et qu'un Lib.Refresh arrivait pendant ce temps, les deux
-- rendus remplissaient la même liste : boutons en double (factures x2) et code du menu
-- exécuté deux fois (terminal créé deux fois, dont un qui restait dans la main).
local buildTarget = nil
local rendering, renderPending = false, false

local function render(menu)
    if rendering then renderPending = true; return end
    rendering = true
    local list = {}
    buildTarget = list
    local cb = menuCallbacks[menu.id]
    if cb then
        local ok, err = pcall(cb)
        if not ok then print("[PRLF_F5] erreur menu : " .. tostring(err)) end
    end
    buildTarget = nil
    menu.elements = list
    rendering = false
    if renderPending then
        renderPending = false
        if isMenuOpen and currentMenu then return render(currentMenu) end
    end

    local safe, selectable = {}, {}
    for _, el in ipairs(menu.elements) do
        if el.separator then
            safe[#safe + 1] = { separator = true, text = el.text, align = el.align }
        else
            selectable[#selectable + 1] = el
            local o = {}
            for k, v in pairs(el.options or {}) do o[k] = v end
            local title = el.title
            if o.Icon then
                if EMOJI[o.Icon] then title = EMOJI[o.Icon] .. " " .. title end
                o.Icon = nil
            end
            if o.List ~= nil then o.RightLabel = "< " .. tostring(o.List) .. " >"; o.List = nil end
            if el.subMenu and not o.RightLabel then o.RightLabel = ">>>" end
            safe[#safe + 1] = { title = title, description = el.description, options = o, enabled = el.enabled }
        end
    end

    if currentIndex > #selectable then currentIndex = math.max(1, #selectable) end

    SendNUIMessage({ action = "showMenu", menu = { title = menu.title, subtitle = menu.subtitle, elements = safe } })

    if #selectable > 0 then
        SendNUIMessage({ action = "updateSelection", index = currentIndex,
            description = selectable[currentIndex].description or "" })
        imageSetThisFrame = false
        if selectable[currentIndex].onActive then selectable[currentIndex].onActive() end
        if not imageSetThisFrame then SendNUIMessage({ action = "clearImage" }) end
    else
        SendNUIMessage({ action = "updateSelection", index = 0, description = "" })
    end
end

function Lib.Visible(menu, bool)
    if bool then
        if not menu then return end
        currentMenu = menu
        currentIndex = menuIndexes[menu.id] or 1
        isMenuOpen = true
        SendNUIMessage({ action = "updateColor", color = GetResourceKvpString("PRLF_F5_Color") or "Parislife" })
        SendNUIMessage({ action = "updateOpacity", value = tonumber(GetResourceKvpString("PRLF_F5_Opacity")) or 100 })
        render(menu)
    else
        if currentMenu then
            local cur = selectableOf(currentMenu)[currentIndex]
            if cur and cur.onUnactive then cur.onUnactive() end
            menuIndexes[currentMenu.id] = currentIndex
        end
        isMenuOpen = false
        SendNUIMessage({ action = "hideMenu" })
        SendNUIMessage({ action = "clearImage" })
    end
end

-- redessine le menu ouvert (après une info reçue du serveur, par exemple)
function Lib.Refresh(onlyMenu)
    if not isMenuOpen or not currentMenu then return end
    if onlyMenu and onlyMenu ~= currentMenu then return end
    render(currentMenu)
end

-- ferme tout le menu (et prévient chaque menu ouvert de la chaîne)
function Lib.CloseMenu()
    if not currentMenu then return end
    local m = currentMenu
    Lib.Visible(m, false)
    while m do
        if menuClosed[m.id] then pcall(menuClosed[m.id]) end
        m = m.parent
    end
    currentMenu = nil
    currentIndex = 1
end

function Lib.Image(url)
    if not currentMenu then return end
    imageSetThisFrame = true
    SendNUIMessage({ action = "setImage", url = url })
end

function Lib.OpenLink(url)
    SendNUIMessage({ action = "openLink", url = url })
end

function Lib.Sound(state)
    if state ~= nil then SetResourceKvp("PRLF_F5_Sounds", tostring(state)) end
    return soundsOn()
end

function Lib.Color(color)
    if color ~= nil then
        SetResourceKvp("PRLF_F5_Color", color)
        SendNUIMessage({ action = "updateColor", color = color })
    end
    return GetResourceKvpString("PRLF_F5_Color") or "Parislife"
end

function Lib.Opacity(value)
    if value ~= nil then
        SetResourceKvp("PRLF_F5_Opacity", tostring(value))
        SendNUIMessage({ action = "updateOpacity", value = value })
    end
    return tonumber(GetResourceKvpString("PRLF_F5_Opacity")) or 100
end

-- l'interface prévient quand la sélection change (pas utilisé, mais évite une erreur)
RegisterNUICallback('onActive', function(_, cb) cb('ok') end)

-- ---------------------------------------------------------------- éléments
function Lib.Button(title, desc, options, enabled, actions, subMenu)
    actions = actions or {}
    table.insert(buildTarget or currentMenu.elements, {
        title = title, description = desc, options = options or {}, enabled = enabled ~= false,
        onSelected = actions.onSelected, onActive = actions.onActive, onUnactive = actions.onUnactive,
        subMenu = subMenu,
    })
end

function Lib.Separator(text, align)
    table.insert(buildTarget or currentMenu.elements, { separator = true, text = text or "", align = align or "center" })
end

function Lib.List(title, desc, list, enabled, config)
    config = config or {}
    local index = config.startIndex or 1
    if index > #list then index = 1 end
    local element = {
        title = title, description = desc, enabled = enabled ~= false,
        options = { List = list[index], Icon = config.Icon },
        onActive = config.onActive, onUnactive = config.onUnactive,
    }
    element.onSelected = function()
        if config.onSelected then config.onSelected(index, list[index]) end
    end
    local function changed()
        element.options.List = list[index]
        if config.onListChange then config.onListChange(index, list[index]) end
        SendNUIMessage({ action = "updateRightLabel", index = currentIndex, label = "< " .. tostring(list[index]) .. " >" })
    end
    element.onLeft = function() index = index - 1; if index < 1 then index = #list end; changed() end
    element.onRight = function() index = index + 1; if index > #list then index = 1 end; changed() end
    table.insert(buildTarget or currentMenu.elements, element)
end

function Lib.Checkbox(title, desc, checked, enabled, config)
    config = config or {}
    local state = checked == true
    local element = { title = title, description = desc, enabled = enabled ~= false,
        options = { Checkbox = state, Icon = config.Icon } }
    element.onSelected = function()
        state = not state
        element.options.Checkbox = state
        SendNUIMessage({ action = "updateCheckbox", index = currentIndex, checked = state })
        if config.onChange then config.onChange(state) end
    end
    element.keepOpen = true
    table.insert(buildTarget or currentMenu.elements, element)
end

function Lib.Slide(title, desc, step, config)
    config = config or {}
    local value = config.start or 0
    local element = { title = title, description = desc, enabled = true, options = { SlideValue = value, Icon = config.Icon } }
    local function changed()
        element.options.SlideValue = value
        SendNUIMessage({ action = "updateSlide", index = currentIndex, value = value })
        if config.onChange then config.onChange(value) end
    end
    element.onLeft = function() value = math.max(0, value - step); changed() end
    element.onRight = function() value = math.min(100, value + step); changed() end
    table.insert(buildTarget or currentMenu.elements, element)
end

-- ---------------------------------------------------------------- navigation
function Lib.Navigate(direction)
    if not currentMenu then return end
    local sel = selectableOf(currentMenu)
    if #sel == 0 and direction ~= "back" then return end
    local sound = soundsOn()
    local previousIndex = currentIndex

    if direction == "up" then
        currentIndex = currentIndex - 1
        if sound then PlaySoundFrontend(-1, "NAV_UP_DOWN", "HUD_FRONTEND_DEFAULT_SOUNDSET", true) end
    elseif direction == "down" then
        currentIndex = currentIndex + 1
        if sound then PlaySoundFrontend(-1, "NAV_UP_DOWN", "HUD_FRONTEND_DEFAULT_SOUNDSET", true) end
    elseif direction == "enter" then
        local el = sel[currentIndex]
        if not el or el.enabled == false then return end
        if sound then PlaySoundFrontend(-1, "SELECT", "HUD_FRONTEND_DEFAULT_SOUNDSET", true) end
        menuIndexes[currentMenu.id] = currentIndex
        local menuBefore = currentMenu
        if el.onSelected then el.onSelected() end
        if el.subMenu and isMenuOpen and currentMenu == menuBefore then
            if el.onUnactive then el.onUnactive() end
            Lib.Visible(el.subMenu, true)
        elseif isMenuOpen and currentMenu == menuBefore and not el.keepOpen then
            render(currentMenu)        -- met à jour les infos après l'action
        end
        return
    elseif direction == "back" then
        local el = sel[currentIndex]
        if el and el.onUnactive then el.onUnactive() end
        if sound then PlaySoundFrontend(-1, "BACK", "HUD_FRONTEND_DEFAULT_SOUNDSET", true) end
        menuIndexes[currentMenu.id] = currentIndex
        local leaving = currentMenu
        if menuClosed[leaving.id] then pcall(menuClosed[leaving.id]) end
        if leaving.parent then
            Lib.Visible(leaving.parent, true)
        else
            Lib.Visible(leaving, false)
            currentMenu = nil
        end
        return
    elseif direction == "left" or direction == "right" then
        local el = sel[currentIndex]
        local fn = el and (direction == "left" and el.onLeft or el.onRight)
        if fn and el.enabled ~= false then
            fn()
            if sound then PlaySoundFrontend(-1, "NAV_LEFT_RIGHT", "HUD_FRONTEND_DEFAULT_SOUNDSET", true) end
        end
        return
    end

    if currentIndex < 1 then currentIndex = #sel end
    if currentIndex > #sel then currentIndex = 1 end

    if previousIndex ~= currentIndex then
        local prev = sel[previousIndex]
        if prev and prev.onUnactive then prev.onUnactive() end
        imageSetThisFrame = false
        local cur = sel[currentIndex]
        if cur and cur.onActive then cur.onActive() end
        if not imageSetThisFrame then SendNUIMessage({ action = "clearImage" }) end
    end

    SendNUIMessage({ action = "updateSelection", index = currentIndex, description = sel[currentIndex].description or "" })
end

-- ---------------------------------------------------------------- touches (flèches, Entrée, Retour)
CreateThread(function()
    local holdDelay, repeatRate = 220, 80
    local lastMove, heldDir, holdStart = 0, nil, nil
    while true do
        if isMenuOpen then
            Wait(0)
            -- les flèches servent au menu, pas au téléphone / à l'arme
            DisableControlAction(0, 172, true); DisableControlAction(0, 173, true)
            DisableControlAction(0, 174, true); DisableControlAction(0, 175, true)
            DisableControlAction(0, 177, true); DisableControlAction(0, 199, true); DisableControlAction(0, 200, true)

            if IsDisabledControlJustPressed(0, 172) then
                Lib.Navigate("up"); heldDir, holdStart, lastMove = "up", GetGameTimer(), GetGameTimer()
            elseif IsDisabledControlJustPressed(0, 173) then
                Lib.Navigate("down"); heldDir, holdStart, lastMove = "down", GetGameTimer(), GetGameTimer()
            elseif IsDisabledControlJustReleased(0, 172) or IsDisabledControlJustReleased(0, 173) then
                heldDir, holdStart = nil, nil
            end
            if heldDir and holdStart and GetGameTimer() - holdStart > holdDelay and GetGameTimer() - lastMove >= repeatRate then
                Lib.Navigate(heldDir); lastMove = GetGameTimer()
            end

            if IsControlJustPressed(0, 191) then
                Lib.Navigate("enter")
            elseif IsDisabledControlJustPressed(0, 177) then
                Lib.Navigate("back")
            elseif IsDisabledControlJustPressed(0, 174) then
                Lib.Navigate("left")
            elseif IsDisabledControlJustPressed(0, 175) then
                Lib.Navigate("right")
            end
        else
            heldDir, holdStart = nil, nil
            Wait(150)
        end
    end
end)
