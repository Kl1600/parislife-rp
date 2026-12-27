local _ENV = PRLF2_Env('props') -- PRLF_Core2 : environnement isolé (PRLF_Props)
ESX = exports["es_extended"]:getSharedObject()


local props = {}

local debugActive = false

RegisterCommand("debugstate", function(source, args, rawCommand)
    debugActive = not debugActive

    local status = debugActive and "^2ACTIVÉ^7" or "^1DÉSACTIVÉ^7"
    print("^3[SYSTEM]^7 Le debug des StateBags est désormais " .. status)
end, true)

AddStateBagChangeHandler(nil, nil, function(bagName, key, value, reserved, replicated)
    if debugActive then
        print(string.format("^3[DEBUG-STATEBAG]^7 Bag: ^5%s^7 | Key: ^2%s^7 | Value: ^1%s^7", bagName, key,
            json.encode(value)))
    end
end)

local function clearAllProps()
    if #props == 0 then return end

    -- reset table serveur
    props = {}

    -- dit à tout le monde de supprimer tous les props côté client
    TriggerClientEvent("trashprops:clearAll", -1)
end

CreateThread(function()
    while true do
        local minutes = tonumber(Config.AutoCleanupMinutes) or 60
        Wait(minutes * 60 * 1000)

        if Config.AutoCleanup then
            clearAllProps()
        end
    end
end)

-- Optionnel : quand la ressource s'arrête, on nettoie aussi
AddEventHandler("onResourceStop", function(res)
    if res ~= GetCurrentResourceName() then return end
    clearAllProps()
end)


local function nextId()
    local maxId = 0
    for _, p in ipairs(props) do
        if type(p.id) == "number" and p.id > maxId then maxId = p.id end
    end
    return maxId + 1
end

local function findIndex(id)
    for i, p in ipairs(props) do
        if p.id == id then return i end
    end
end

local function canPlace(src)
    if not Config.RequireAce then return true end
    return IsPlayerAceAllowed(src, Config.AcePermission)
end

RegisterNetEvent("trashprops:requestAll", function()
    TriggerClientEvent("trashprops:spawnAll", source, props)
end)

local function countPlayerProps(ownerId)
    local c = 0
    for _, p in ipairs(props) do
        if p.owner == ownerId then
            c = c + 1
        end
    end
    return c
end

RegisterNetEvent("trashprops:add", function(model, coords, heading)
    local src = source

    if not canPlace(src) then return end
    if type(model) ~= "string" or not Config.AllowedModels[model] then return end
    if type(coords) ~= "table" or coords.x == nil or coords.y == nil or coords.z == nil then return end

    -- ✅ Limite par joueur
    local max = tonumber(Config.MaxPropsPerPlayer) or 2
    local current = countPlayerProps(src)

    if current >= max then
        TriggerClientEvent('trashprops:limitReached', src, max)
        return
    end

    local entry = {
        id = nextId(),
        model = model,
        coords = { x = coords.x + 0.0, y = coords.y + 0.0, z = coords.z + 0.0 },
        heading = (heading or 0.0) + 0.0,
        owner = src
    }

    table.insert(props, entry)

    TriggerClientEvent("trashprops:spawnOne", -1, entry)
end)


RegisterNetEvent("trashprops:remove", function(id)
    local src = source
    if type(id) ~= "number" then return end

    local idx = findIndex(id)
    if not idx then return end

    local entry = props[idx]

    -- owner ?
    local isOwner = (Config.PickupPolicy ~= 'owner') or (entry.owner == src)

    -- job autorisé ?
    local isAllowedJob = false
    local xPlayer = ESX.GetPlayerFromId(src)
    if xPlayer then
        local jobName = xPlayer.getJob().name
        if Config.RemoveJobs and Config.RemoveJobs[jobName] then
            isAllowedJob = true
        end
    end

    -- Si pas owner et pas job autorisé -> refuse
    if not isOwner and not isAllowedJob then
        return
    end

    table.remove(props, idx)
    
    TriggerClientEvent("trashprops:removeOne", -1, id)
end)


PRLF2_Done('props') -- PRLF_Core2 : fichier chargé jusqu'au bout
