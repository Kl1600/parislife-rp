Core.RegisterAddon("coffrejob", "client")

local cachedCoffres = {}
local coffresByJob = {}
local playerJobName

local function refreshPlayerJob()
    local playerData = ESX.GetPlayerData()
    playerJobName = playerData and playerData.job and playerData.job.name or nil
end

local function addCoffreToJobIndex(coffre)
    if type(coffre.job) == 'string' and coffre.job ~= '' then
        coffresByJob[coffre.job] = coffresByJob[coffre.job] or {}
        coffresByJob[coffre.job][#coffresByJob[coffre.job] + 1] = coffre
    elseif type(coffre.job) == 'table' then
        for _, jobName in pairs(coffre.job) do
            if type(jobName) == 'string' and jobName ~= '' then
                coffresByJob[jobName] = coffresByJob[jobName] or {}
                coffresByJob[jobName][#coffresByJob[jobName] + 1] = coffre
            end
        end
    end
end

local function normalizeClientCoffres(list)
    cachedCoffres = {}
    coffresByJob = {}

    for index, coffre in ipairs(list or {}) do
        local coords = coffre.coords
        if type(coords) ~= 'vector3' then
            if type(coords) == 'table' then
                coords = vector3(coords.x or coords[1], coords.y or coords[2], coords.z or coords[3])
            elseif type(coords) == 'number' then
                coords = vector3(coords, 0.0, 0.0)
            end
        end

        if coords then
            local radius = coffre.radius or 2.0
            local normalized = {
                id = coffre.id or ('coffre_' .. tostring(index)),
                label = coffre.label or coffre.id or ('coffre_' .. tostring(index)),
                job = coffre.job,
                grades = coffre.grades,
                requireDuty = coffre.requireDuty,
                coords = coords,
                radius = radius,
                radiusSq = radius * radius,
                drawDistSq = (coffre.drawDistance or 15.0) * (coffre.drawDistance or 15.0),
            }

            cachedCoffres[#cachedCoffres + 1] = normalized
            addCoffreToJobIndex(normalized)
        end
    end
end

normalizeClientCoffres(CoffresJob)

RegisterNetEvent('ryze_coffrejob:client:updateCoffres', function(list)
    normalizeClientCoffres(list)
end)

RegisterNetEvent('esx:playerLoaded', function(playerData)
    playerJobName = playerData and playerData.job and playerData.job.name or nil
end)

RegisterNetEvent('esx:setJob', function(job)
    playerJobName = job and job.name or nil
end)

CreateThread(function()
    Wait(1000)
    refreshPlayerJob()
    TriggerServerEvent('ryze_coffrejob:server:requestCoffres')
end)

RegisterNetEvent('ryze_coffrejob:client:notify', function(message)
    ESX.ShowNotification(message)
end)

RegisterNetEvent('ryze_coffrejob:client:openStash', function(data)
    if Config.Inventory == 'ox_inventory' then
        exports.ox_inventory:openInventory('stash', data)
    end
end)

CreateThread(function()
    while true do
        local sleep = 1500
        local jobCoffres = playerJobName and coffresByJob[playerJobName]

        if jobCoffres and #jobCoffres > 0 then
            local ped = PlayerPedId()
            local coords = GetEntityCoords(ped)
            local nearestCoffre
            local nearestDistanceSq
            local hasNearbyCoffre = false

            for i = 1, #jobCoffres do
                local coffre = jobCoffres[i]
                local distance = #(coords - coffre.coords)
                local distanceSq = distance * distance

                if distanceSq <= coffre.drawDistSq then
                    hasNearbyCoffre = true

                    -- rond bleu foncé au sol (même design que le reste de Parislife)
                    DrawMarker(
                        25,
                        coffre.coords.x, coffre.coords.y, coffre.coords.z - 0.98,
                        0.0, 0.0, 0.0,
                        0.0, 0.0, 0.0,
                        1.0, 1.0, 1.0,
                        15, 36, 99, 200,
                        false, false, 2, false, nil, nil, false
                    )
                end

                if distanceSq <= coffre.radiusSq and (not nearestDistanceSq or distanceSq < nearestDistanceSq) then
                    nearestCoffre = coffre
                    nearestDistanceSq = distanceSq
                end
            end

            if nearestCoffre then
                sleep = 0
                -- bulle « E Coffre … » bleu foncé (PRLF_DrawPill)
                PRLF_DrawPill(vector3(nearestCoffre.coords.x, nearestCoffre.coords.y, nearestCoffre.coords.z + 0.3), 'E', nearestCoffre.label)

                if IsControlJustReleased(0, 38) then
                    TriggerServerEvent('ryze_coffrejob:server:openCoffre', nearestCoffre.id)
                end
            elseif hasNearbyCoffre then
                sleep = 0
            else
                sleep = 750
            end
        end

        Wait(sleep)
    end
end)
