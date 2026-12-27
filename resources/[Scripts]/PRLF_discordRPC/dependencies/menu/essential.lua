Lib = {}

Lib.Menus = {}
Lib._callbacks = {}
Lib._lastSync = {}
Lib._registeredBuilders = {}

local state = {
    open = false,
    currentId = nil,
    stack = {},
    building = nil,
    buildItems = nil,
    buildCallbacks = nil,
}

function Lib.CreateMenu(id, title, subtitle, opts)
    opts = opts or {}
    local menu = {
        id = id,
        title = title,
        subtitle = subtitle,
        banner = opts.banner,
        items = {},
        parentId = nil,
        Closed = nil,
    }
    Lib.Menus[id] = menu
    return menu
end

function Lib.CreateSubMenu(parent, id, title, subtitle, opts)
    local menu = Lib.CreateMenu(id, title, subtitle, opts)
    menu.parentId = parent.id
    return menu
end

local function serializeMenus()
    local out = {}
    for id, m in pairs(Lib.Menus) do
        out[id] = {
            title = m.title,
            subtitle = m.subtitle,
            banner = m.banner,
            items = m.items,
        }
    end
    return out
end

local function syncIfNeeded(menuId)
    local m = Lib.Menus[menuId]
    if not m then return end
    local encoded = json.encode(m.items)
    if Lib._lastSync[menuId] == encoded then return end
    Lib._lastSync[menuId] = encoded
    SendNUIMessage({
        action = "setMenus",
        menus = { [menuId] = { title = m.title, subtitle = m.subtitle, banner = m.banner, items = m.items } }
    })
end

function Lib.Open(menu, keepStack)
    if not keepStack then state.stack = {} end
    state.open = true
    state.currentId = menu.id

    SetNuiFocus(true, false)
    SetNuiFocusKeepInput(true)

    SendNUIMessage({
        action = "openMenu",
        menu = menu.id,
        menus = serializeMenus(),
    })
end

function Lib.Close()
    if not state.open then return end

    local root = state.currentId and Lib.Menus[state.currentId]
    while root and root.parentId do
        root = Lib.Menus[root.parentId]
    end

    state.open = false
    state.currentId = nil
    state.stack = {}

    SetNuiFocus(false, false)
    SetNuiFocusKeepInput(false)

    SendNUIMessage({ action = "closeMenu" })
    if root and root.Closed then root.Closed() end
end

function Lib.Visible(menu, visible)
    if visible then
        Lib.Open(menu)
    else
        Lib.Close()
    end
end

function Lib.IsOpen()
    return state.open
end

function Lib.IsVisible(menu, buildFn)
    if not state.open then return end

    state.building = menu.id
    state.buildItems = {}
    state.buildCallbacks = {}

    buildFn()

    menu.items = state.buildItems
    Lib._callbacks[menu.id] = state.buildCallbacks

    state.building = nil
    state.buildItems = nil
    state.buildCallbacks = nil

    syncIfNeeded(menu.id)
end

function Lib.RegisterMenu(menu, buildFn)
    table.insert(Lib._registeredBuilders, { menu = menu, buildFn = buildFn })
end

CreateThread(function()
    while true do
        if state.open then
            for _, entry in ipairs(Lib._registeredBuilders) do
                Lib.IsVisible(entry.menu, entry.buildFn)
            end
            Wait(0)
        else
            Wait(200)
        end
    end
end)

local function pushItem(item, callbacks)
    if not state.building then
        print("[Lib] ERREUR: un item a été créé en dehors de Lib.IsVisible()")
        return
    end
    local index = #state.buildItems + 1
    item.id = tostring(index)
    state.buildItems[index] = item
    state.buildCallbacks[item.id] = callbacks or {}
end

function Lib.Button(label, desc, opts, enabled, callbacks, submenu)
    opts = opts or {}
    pushItem({
        type = submenu and "submenu" or "button",
        label = label,
        desc = desc,
        icon = opts.icon,
        badge = opts.badge,
        color = opts.color,
        emojiSize = opts.emojiSize,
        danger = opts.danger,
        disabled = enabled == false,
        target = submenu and submenu.id or nil,
        rightLabel = opts.rightLabel,
    }, callbacks)
end

function Lib.Checkbox(label, desc, value, opts, callbacks)
    opts = opts or {}
    pushItem({
        type = "checkbox",
        label = label,
        desc = desc,
        value = value and true or false,
        icon = opts.icon,
        badge = opts.badge,
        color = opts.color,
        emojiSize = opts.emojiSize,
        disabled = opts.disabled == true,
    }, callbacks)
end

function Lib.List(label, options, index, desc, opts, callbacks)
    opts = opts or {}
    pushItem({
        type = "list",
        label = label,
        desc = desc,
        options = options,
        value = (index or 1) - 1,
        icon = opts.icon,
        badge = opts.badge,
        color = opts.color,
        emojiSize = opts.emojiSize,
        disabled = opts.disabled == true,
    }, callbacks)
end

function Lib.Slider(label, desc, min, max, step, value, opts, callbacks)
    opts = opts or {}
    pushItem({
        type = "slider",
        label = label,
        desc = desc,
        min = min, max = max, step = step, value = value,
        suffix = opts.suffix,
        icon = opts.icon,
        badge = opts.badge,
        color = opts.color,
        emojiSize = opts.emojiSize,
        disabled = opts.disabled == true,
    }, callbacks)
end

function Lib.Separator(label)
    pushItem({ type = "separator", label = label })
end

local function getCallback(menuId, itemId, key)
    local cbs = Lib._callbacks[menuId]
    if not cbs then return nil end
    local item = cbs[itemId]
    if not item then return nil end
    return item[key]
end

RegisterNUICallback("closeMenu", function(data, cb)
    Lib.Close()
    cb({})
end)

RegisterNUICallback("itemSelect", function(data, cb)
    local fn = getCallback(data.menu, data.id, "onSelected")
    if fn then fn() end
    cb({})
end)

RegisterNUICallback("checkboxChange", function(data, cb)
    local key = data.value and "onChecked" or "onUnChecked"
    local fn = getCallback(data.menu, data.id, key)
    if fn then fn() end
    cb({})
end)

RegisterNUICallback("listChange", function(data, cb)
    local fn = getCallback(data.menu, data.id, "onListChange")
    if fn then fn(data.value + 1, data.label) end
    cb({})
end)

RegisterNUICallback("sliderChange", function(data, cb)
    local fn = getCallback(data.menu, data.id, "onSliderChange")
    if fn then fn(data.value) end
    cb({})
end)

RegisterNUICallback("submenuOpen", function(data, cb)
    table.insert(state.stack, state.currentId)
    state.currentId = data.target
    cb({})
end)

RegisterNUICallback("resetAll", function(data, cb)
    cb({})
end)

RegisterNUICallback("goBack", function(data, cb)
    if #state.stack > 0 then
        state.currentId = table.remove(state.stack)
    end
    cb({})
end)

AddEventHandler('onResourceStop', function(resourceName)
    if GetCurrentResourceName() == resourceName then
        if state.open then
            SetNuiFocus(false, false)
            SetNuiFocusKeepInput(false)
        end
    end
end)