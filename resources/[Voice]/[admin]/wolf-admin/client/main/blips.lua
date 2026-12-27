local activeBlips = {}

local function clearBlips()
    for id, handle in pairs(activeBlips) do
        if DoesBlipExist(handle) then
            RemoveBlip(handle)
        end
        activeBlips[id] = nil
    end
end

local function createBlip(data)
    if not data or not data.coords then
        return
    end

    local blip = AddBlipForCoord(data.coords.x + 0.0, data.coords.y + 0.0, data.coords.z + 0.0)
    SetBlipSprite(blip, data.sprite or 1)
    SetBlipColour(blip, data.colour or 0)
    SetBlipScale(blip, data.scale or 1.0)
    SetBlipAsShortRange(blip, data.shortRange and true or false)
    BeginTextCommandSetBlipName('STRING')
    AddTextComponentString(data.name or ('Blip #' .. tostring(data.id or blip)))
    EndTextCommandSetBlipName(blip)

    activeBlips[data.id or blip] = blip
end

RegisterNetEvent('WolfAdmin:world:syncBlips', function(list)
    clearBlips()
    for _, data in ipairs(list or {}) do
        createBlip(data)
    end
end)

RegisterNetEvent('WolfAdmin:world:addBlip', function(data)
    createBlip(data)
end)

RegisterNetEvent('WolfAdmin:world:removeBlip', function(id)
    local blip = activeBlips[id]
    if blip and DoesBlipExist(blip) then
        RemoveBlip(blip)
    end
    activeBlips[id] = nil
end)

AddEventHandler('onResourceStop', function(resource)
    if resource ~= GetCurrentResourceName() then
        return
    end
    clearBlips()
end)
