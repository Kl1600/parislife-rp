-- TODO: Ajouter un système de vérification si le véhicule en question est déjà entrain de se faire lockpick ou non (Statebag)

local sessions = {}
local cooldowns = {}

-- pas de cooldown pour le crochetage (un seul crochetage à la fois par joueur)
local TIMEOUT = 60


ESX.RegisterUsableItem(Lockpick.Item, function(source)
    local xPlayer = ESX.GetPlayerFromId(source)
    if not xPlayer then return end
    if sessions[source] then return end
    if xPlayer.getInventoryItem(Lockpick.Item).count < 1 then return end

    sessions[source] = {
        itemRemoved = false,
        dispatched  = false,
        startedAt   = os.time(),
    }

    TriggerClientEvent('ryze_lockpick:useLockpick', source)
end)


RegisterNetEvent('ryze_lockpick:removeItem', function()
    local source = source
    local s = sessions[source]
    if not s or s.itemRemoved then return end
    if (os.time() - s.startedAt) > TIMEOUT then sessions[source] = nil return end

    local xPlayer = ESX.GetPlayerFromId(source)
    if not xPlayer then sessions[source] = nil return end
    if xPlayer.getInventoryItem(Lockpick.Item).count < 1 then sessions[source] = nil return end

    s.itemRemoved = true
    xPlayer.removeInventoryItem(Lockpick.Item, 1)
end)


RegisterNetEvent('ryze_lockpick:dispatch', function(vehCoords)
    local source = source
    local s = sessions[source]
    if not s or s.dispatched then return end
    if (os.time() - s.startedAt) > TIMEOUT then sessions[source] = nil return end
    if not Lockpick.Dispatch.enabled then return end
    if type(vehCoords) ~= "vector3" then sessions[source] = nil return end

    local ped = GetPlayerPed(source)
    if ped == 0 then return end

    local playerCoords = GetEntityCoords(ped)
    if #(playerCoords - vehCoords) > Lockpick.Radius + 5.0 then sessions[source] = nil return end

    s.dispatched = true

    for _, jobName in ipairs(Lockpick.Dispatch.jobs) do
        PRLF_AddDispatch({
            job = jobName,
            priority = "medium",
            title = "Crochetage de véhicule",
            description = "Un véhicule est en cours de crochetage.",
            code = "10-35",
            location = {
                label = "Véhicule suspect",
                coords = vehCoords
            },
            time = 300
        })
    end
end)


RegisterNetEvent('ryze_lockpick:finished', function()
    sessions[source] = nil
end)

AddEventHandler('playerDropped', function()
    sessions[source] = nil
end)