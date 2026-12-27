WorldTools = {
    menus = {},
    helpers = {},
    blips = {},
    teleports = {},
    selectedBlip = nil,
    selectedTeleport = nil,
}

local function copyVector(vec)
    if type(vec) == 'vector3' then
        return vector3(vec.x, vec.y, vec.z)
    elseif type(vec) == 'table' then
        return vector3(vec.x or 0.0, vec.y or 0.0, vec.z or 0.0)
    end
    return vector3(0.0, 0.0, 0.0)
end

local function syncTeleports()
    if WorldTools.helpers and WorldTools.helpers.syncTeleports then
        WorldTools.helpers.syncTeleports(WorldTools.teleports)
    end
end

function WorldTools.setup(menus, helpers)
    WorldTools.menus = menus or {}
    WorldTools.helpers = helpers or {}
end

local function requestBlips()
    TriggerServerCallback('WolfAdmin:world:getBlips', function(list)
        WorldTools.blips = list or {}
    end)
end

function requestTeleports()
    TriggerServerCallback('WolfAdmin:world:getTeleports', function(list)
        WorldTools.teleports = list or {}
        syncTeleports()
    end)
end

local function createBlip()
    local name = KeyboardInput(Lang['world_blip_name_input'], '', 40)
    if not name or name == '' then
        return
    end

    local sprite = tonumber(KeyboardInput(Lang['world_blip_sprite_input'], '1', 4))
    if not sprite then
        ShowNotification(Lang['world_blip_invalid_sprite'])
        return
    end

    local colour = tonumber(KeyboardInput(Lang['world_blip_colour_input'], '0', 4)) or 0
    local scale = tonumber(KeyboardInput(Lang['world_blip_scale_input'], '1.0', 6)) or 1.0
    local shortRange = KeyboardInput(Lang['world_blip_short_input'], 'oui', 3)
    local isShortRange = shortRange and shortRange:lower() ~= 'non'

    local coords = GetEntityCoords(PlayerPedId())
    TriggerServerEvent('WolfAdmin:world:createBlip', {
        name = name,
        sprite = sprite,
        colour = colour,
        scale = scale,
        shortRange = isShortRange,
        coords = { x = coords.x, y = coords.y, z = coords.z },
    })
end

local function removeBlip(blip)
    if not blip or not blip.id then
        return
    end
    TriggerServerEvent('WolfAdmin:world:removeBlip', blip.id)
end

local function createTeleport()
    local name = KeyboardInput(Lang['world_tp_name_input'], '', 40)
    if not name or name == '' then
        return
    end

    local coords = GetEntityCoords(PlayerPedId())
    TriggerServerEvent('WolfAdmin:world:createTeleport', {
        name = name,
        coords = { x = coords.x, y = coords.y, z = coords.z },
    })
end

local function removeTeleport(tp)
    if not tp or not tp.id then
        return
    end
    TriggerServerEvent('WolfAdmin:world:removeTeleport', tp.id)
end

local function teleportTo(tp)
    if not tp or not tp.coords then
        return
    end
    local ped = PlayerPedId()
    SetEntityCoords(ped, tp.coords.x + 0.0, tp.coords.y + 0.0, tp.coords.z + 0.0)
end

RegisterNetEvent('WolfAdmin:world:syncBlips', function(list)
    WorldTools.blips = list or {}
end)

RegisterNetEvent('WolfAdmin:world:syncTeleports', function(list)
    WorldTools.teleports = list or {}
    syncTeleports()
end)


WorldTools.menus.tools = menu_world_tools
WorldTools.menus.blips = menu_world_blips
WorldTools.menus.blipDetail = menu_world_blip_detail
WorldTools.menus.teleport = menu_world_teleport
WorldTools.menus.teleportDetail = menu_world_teleport_detail

Citizen.CreateThread(function()
    Citizen.Wait(1000)
    requestBlips()
    requestTeleports()
end)

function WorldTools.render()
    if not WorldTools.menus.tools then
        return
    end

    RageUI.IsVisible(WorldTools.menus.tools, function()
        RageUI.Button(Lang['world_blips_manage'], nil, { RightLabel = '→→' }, Cperm:can('open.gestion.vehicle'), {
            onSelected = function()
                requestBlips()
            end
        }, WorldTools.menus.blips)

        RageUI.Button(Lang['world_tp_manage'], nil, { RightLabel = '→→' }, Cperm:can('open.gestion.vehicle'), {
            onSelected = function()
                requestTeleports()
            end
        }, WorldTools.menus.teleport)
    end)

    if WorldTools.menus.blips then
        RageUI.IsVisible(WorldTools.menus.blips, function()
            RageUI.Button(Lang['world_blip_create'], nil, {}, Cperm:can('open.gestion.vehicle'), {
                onSelected = function()
                    createBlip()
                end
            })

            if #WorldTools.blips == 0 then
                RageUI.Separator(Lang['world_blip_empty'])
            else
                for index, blip in ipairs(WorldTools.blips) do
                    RageUI.Button(blip.name or ('Blip #' .. blip.id), ('Sprite: %s | Couleur: %s'):format(blip.sprite or '?', blip.colour or '?'), { RightLabel = '→→' }, true, {
                        onSelected = function()
                            WorldTools.selectedBlip = index
                        end
                    }, WorldTools.menus.blipDetail)
                end
            end
        end)
    end

    if WorldTools.menus.blipDetail then
        RageUI.IsVisible(WorldTools.menus.blipDetail, function()
            local blip = WorldTools.selectedBlip and WorldTools.blips[WorldTools.selectedBlip]
            if not blip then
                RageUI.Separator(Lang['world_blip_none'])
                return
            end

            RageUI.Separator(blip.name or ('Blip #' .. blip.id))
            RageUI.Separator((Lang['world_blip_summary']):format(blip.sprite or '?', blip.colour or '?', blip.scale or 1.0))

            RageUI.Button(Lang['world_blip_delete'], nil, {}, Cperm:can('open.gestion.vehicle'), {
                onSelected = function()
                    removeBlip(blip)
                end
            })
        end)
    end

    if WorldTools.menus.teleport then
        RageUI.IsVisible(WorldTools.menus.teleport, function()
            RageUI.Button(Lang['world_tp_create'], nil, {}, Cperm:can('open.gestion.vehicle'), {
                onSelected = function()
                    createTeleport()
                end
            })

            if #WorldTools.teleports == 0 then
                RageUI.Separator(Lang['world_tp_empty'])
            else
                for index, tp in ipairs(WorldTools.teleports) do
                    RageUI.Button(tp.name or ('TP #' .. tp.id), ('x: %.2f / y: %.2f / z: %.2f'):format(tp.coords.x, tp.coords.y, tp.coords.z), { RightLabel = '→→' }, true, {
                        onSelected = function()
                            WorldTools.selectedTeleport = index
                        end
                    }, WorldTools.menus.teleportDetail)
                end
            end
        end)
    end

    if WorldTools.menus.teleportDetail then
        RageUI.IsVisible(WorldTools.menus.teleportDetail, function()
            local tp = WorldTools.selectedTeleport and WorldTools.teleports[WorldTools.selectedTeleport]
            if not tp then
                RageUI.Separator(Lang['world_tp_none'])
                return
            end

            RageUI.Separator(tp.name or ('TP #' .. tp.id))
            RageUI.Separator(('x: %.2f / y: %.2f / z: %.2f'):format(tp.coords.x, tp.coords.y, tp.coords.z))

            RageUI.Button(Lang['world_tp_use'], nil, {}, Cperm:can('open.gestion.vehicle'), {
                onSelected = function()
                    teleportTo(tp)
                end
            })

            RageUI.Button(Lang['world_tp_delete'], nil, {}, Cperm:can('open.gestion.vehicle'), {
                onSelected = function()
                    removeTeleport(tp)
                end
            })
        end)
    end
end