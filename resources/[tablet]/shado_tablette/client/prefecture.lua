local open = false
local prop = nil
local DICT, ANIM, MODEL = 'amb@code_human_in_bus_passenger_idles@female@tablet@base', 'base', `prop_cs_tablet`

-- Même animation que la tablette secours : la tablette tenue en main.
local function hold()
    local ped = PlayerPedId()
    if prop or IsPedInAnyVehicle(ped, false) then return end
    lib.requestAnimDict(DICT)
    lib.requestModel(MODEL)
    if not open or prop then return end
    local c = GetEntityCoords(ped)
    prop = CreateObject(MODEL, c.x, c.y, c.z + 0.2, true, true, false)
    AttachEntityToEntity(prop, ped, GetPedBoneIndex(ped, 60309), 0.03, 0.002, 0.0, 10.0, 160.0, 0.0, true, false, false, false, 2, true)
    SetModelAsNoLongerNeeded(MODEL)
    TaskPlayAnim(ped, DICT, ANIM, 3.0, 3.0, -1, 49, 0, false, false, false)
end

local function drop()
    if prop then
        StopAnimTask(PlayerPedId(), DICT, ANIM, 1.0)
        if DoesEntityExist(prop) then DeleteEntity(prop) end
        prop = nil
    end
end

AddEventHandler('onResourceStop', function(name)
    if name == GetCurrentResourceName() then drop() end
end)

local function close()
    if not open then return end
    open = false
    drop()
    TabletExternal = nil
    SetNuiFocus(false, false)
    SendNUIMessage({ urssaf = 'close' })
    ESX.TriggerServerCallback('shado_urssaf:req', function() end, 'logout', {})
end

function UrssafTryOpen()
    local job = ESX.GetPlayerData().job
    if not job or job.name ~= ConfigUrssaf.Job then return false end
    open = true
    SetNuiFocus(true, true)
    SendNUIMessage({ urssaf = 'open' })
    TabletExternal = { hold = hold, drop = drop }
    CreateThread(hold)
    CreateThread(function()
        while open do
            if IsEntityDead(PlayerPedId()) then close() break end
            Wait(500)
        end
    end)
    return true
end

local function vehicleName(model)
    local code = model and GetDisplayNameFromVehicleModel(model) or ''
    local label = code ~= '' and GetLabelText(code) or 'NULL'
    if label ~= 'NULL' then return label end
    return code ~= '' and code or 'Véhicule'
end

RegisterNUICallback('urssaf', function(data, cb)
    if data.name == 'close' then close() return cb({}) end
    ESX.TriggerServerCallback('shado_urssaf:req', function(res)
        if res and type(res.vehicles) == 'table' and res.vehicles.rows then
            for _, v in ipairs(res.vehicles.rows) do v.name = vehicleName(v.model) end
        end
        if res then
            local d = data.name
            if d == 'citizen' or d == 'vehicleSearch' then
                for _, v in ipairs(res.vehicles or res.list or {}) do v.name = vehicleName(v.model) end
            elseif d == 'vehicle' then
                res.name = vehicleName(res.model)
            end
        end
        cb(res or { error = 'Pas de réponse.' })
    end, data.name, data.data)
end)

RegisterNetEvent('esx:setJob', function(job)
    if open and job.name ~= ConfigUrssaf.Job then close() end
end)
