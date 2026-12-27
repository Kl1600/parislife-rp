Core.RegisterAddon("coffrejob", "server")
local registeredStashes = {}
local coffresById = {}
local cachedCoffres

local function normalizeCoords(coords)
    if type(coords) == 'vector3' then
        return vector3(coords.x, coords.y, coords.z)
    elseif type(coords) == 'table' then
        return vector3(coords.x or coords[1], coords.y or coords[2], coords.z or coords[3])
    elseif type(coords) == 'number' then
        return vector3(coords, 0.0, 0.0)
    end
end

local function makeSerializable(list)
    local serialized = {}
    for _, coffre in ipairs(list) do
        serialized[#serialized + 1] = {
            id = coffre.id,
            label = coffre.label,
            job = coffre.job,
            grades = coffre.grades,
            requireDuty = coffre.requireDuty,
            coords = { x = coffre.coords.x, y = coffre.coords.y, z = coffre.coords.z },
            radius = coffre.radius,
            slots = coffre.slots,
            weight = coffre.weight,
        }
    end
    return serialized
end

local function buildCoffres()
    local coffres = {}

    for index, coffre in ipairs(CoffresJob or {}) do
        local normalized = {
            id = coffre.id or ('coffre_' .. tostring(index)),
            label = coffre.label or coffre.id or ('coffre_' .. tostring(index)),
            job = coffre.job,
            grades = coffre.grades,
            requireDuty = coffre.requireDuty,
            coords = normalizeCoords(coffre.coords),
            radius = coffre.radius,
            slots = coffre.slots,
            weight = coffre.weight,
        }

        if normalized.coords then
            normalized.radius = normalized.radius or 2.0
            normalized.slots = normalized.slots or 50
            normalized.weight = normalized.weight or 500000

            coffres[#coffres + 1] = normalized

            if not normalized.job then
                print(('[ryze_coffrejob] Coffre "%s" has no job configured; players will not be able to access it.'):format(normalized.id))
            end
        end
    end

    for index, coffre in ipairs(coffres) do
        if coffre.grades and #coffre.grades > 0 then
            local lookup = {}
            for _, grade in ipairs(coffre.grades) do
                if type(grade) == 'string' then
                    lookup[grade:lower()] = true
                else
                    lookup[grade] = true
                end
            end
            coffre._gradeLookup = lookup
        end

        if not coffre.coords then
            coffre.coords = vector3(0.0, 0.0, 0.0)
        end

        coffre.id = coffre.id or ('coffre_' .. tostring(index))
        coffre.label = coffre.label or coffre.id
        coffre.radius = coffre.radius or 2.0
        coffre.slots = coffre.slots or 50
        coffre.weight = coffre.weight or 500000
    end

    coffresById = {}
    for _, coffre in ipairs(coffres) do
        coffresById[coffre.id] = coffre
    end

    cachedCoffres = coffres
    TriggerClientEvent('ryze_coffrejob:client:updateCoffres', -1, makeSerializable(coffres))
end

local function getCoffres()
    if not cachedCoffres then
        buildCoffres()
    end
    return cachedCoffres
end

local function serializeCoffres()
    return makeSerializable(getCoffres())
end

local function coffreHasJob(coffre)
    if not coffre then return false end
    if type(coffre.job) == 'string' then
        return coffre.job ~= ''
    elseif type(coffre.job) == 'table' then
        return next(coffre.job) ~= nil
    end
    return false
end

local function minGradeFrom(grades)
    if grades == nil or grades == false then return nil end
    if type(grades) == 'number' then return grades end
    if type(grades) == 'table' then
        if grades.min ~= nil then return tonumber(grades.min) or 0 end
        local minv
        for _, v in pairs(grades) do
            if type(v) == 'number' then
                minv = (minv and math.min(minv, v)) or v
            end
        end
        return minv
    end
    return nil
end

local function registerCoffres()
    if Config.Inventory ~= 'ox_inventory' then return true end
    if GetResourceState('ox_inventory') ~= 'started' then return false end

    for _, coffre in ipairs(getCoffres()) do
        if coffreHasJob(coffre) and not registeredStashes[coffre.id] then
            local owner  = coffre.owner
            if owner == nil then owner = false end

            local groups
            if type(coffre.job) == 'string' then
                local minGrade = minGradeFrom(coffre.grades)
                if minGrade ~= nil then
                    groups = { [coffre.job] = minGrade }
                else
                end
            elseif type(coffre.job) == 'table' then
                local g = {}
                local hasAny = false
                for _, jobName in pairs(coffre.job) do
                    if type(jobName) == 'string' then
                        local minGrade = minGradeFrom(coffre.grades)
                        if minGrade ~= nil then
                            g[jobName] = minGrade
                            hasAny = true
                        end
                    end
                end
                if hasAny then groups = g end
            end

            local coords = coffre.coords

            -- ParislifeRP : ox_inventory peut être « started » sans avoir encore
            -- publié ses exports (chargement asynchrone) -> pcall + nouvel essai plus tard
            local ok, err = pcall(function()
                exports.ox_inventory:RegisterStash(
                    coffre.id,
                    coffre.label,
                    coffre.slots,
                    coffre.weight,
                    owner,
                    groups,
                    coords
                )
            end)

            if not ok then
                return false -- ox_inventory pas prêt : on réessaiera
            end
            registeredStashes[coffre.id] = true
        end
    end
    return true
end

-- enregistre les coffres en réessayant tant qu'ox_inventory n'est pas prêt (max ~30 s)
local registering = false
local function registerCoffresWhenReady()
    if registering then return end
    registering = true
    CreateThread(function()
        for _ = 1, 30 do
            if registerCoffres() then break end
            Wait(1000)
        end
        registering = false
    end)
end

AddEventHandler('onResourceStart', function(resource)
    if resource == GetCurrentResourceName() then
        cachedCoffres = nil
        coffresById = {}
        registeredStashes = {}
        registerCoffresWhenReady()
    elseif resource == 'ox_inventory' then
        -- ox_inventory redémarré : ses coffres ont été effacés, on les recrée
        registeredStashes = {}
        registerCoffresWhenReady()
    end
end)

local function getPlayerJob(source)
  local xPlayer = ESX.GetPlayerFromId(source)
  if not xPlayer then return end

  local job = xPlayer.getJob()
  return {
      name = job and job.name or nil,
      grade = job and job.grade or 0,
      grade_name = job and job.grade_name or nil,
      onDuty = true,
  }
end

local function isGradeAllowed(jobData, coffre)
    local lookup = coffre._gradeLookup
    if not lookup then
        return true
    end

    if lookup[jobData.grade] then
        return true
    end

    if jobData.grade_name and lookup[jobData.grade_name:lower()] then
        return true
    end

    return false
end

RegisterNetEvent('ryze_coffrejob:server:requestCoffres', function()
    local src = source
    TriggerClientEvent('ryze_coffrejob:client:updateCoffres', src, serializeCoffres())
end)


OpenStorage = function(source, coffre)
    if Config.Inventory == 'ox_inventory' then
        if GetResourceState('ox_inventory') ~= 'started' then
            return false, L('stash.inventory_missing')
        end

        TriggerClientEvent('ryze_coffrejob:client:openStash', source, {
            id = coffre.id,
            label = coffre.label,
            slots = coffre.slots,
            weight = coffre.weight,
        })
        return true
    end

    return false, L('stash.inventory_missing')
end

RegisterNetEvent('ryze_coffrejob:server:openCoffre', function(coffreId)
    local src = source
    getCoffres()
    local coffre = coffresById[coffreId]

    if not coffre then
        TriggerClientEvent('ryze_coffrejob:client:notify', src, L('stash.not_configured'), 'error')
        return
    end

    registerCoffres()

    local job = getPlayerJob(src)
    if not job or job.name ~= coffre.job then
        TriggerClientEvent('ryze_coffrejob:client:notify', src, L('stash.not_authorized'), 'error')
        return
    end

    if not isGradeAllowed(job, coffre) then
        TriggerClientEvent('ryze_coffrejob:client:notify', src, L('stash.not_authorized'), 'error')
        return
    end

    local ped = GetPlayerPed(src)
    if not ped or not DoesEntityExist(ped) then
        return
    end

    local coords = GetEntityCoords(ped)
    local distance = #(coords - coffre.coords)
    if distance > coffre.radius then
        TriggerClientEvent('ryze_coffrejob:client:notify', src, L('stash.too_far'), 'error')
        return
    end

    local ok, err = OpenStorage(src, coffre)
    if not ok and err then
        TriggerClientEvent('ryze_coffrejob:client:notify', src, err, 'error')
    end
end)

