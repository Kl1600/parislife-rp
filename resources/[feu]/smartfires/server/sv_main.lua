Fires = {}
Smoke = {}
AutomaticFiresEnabled = Config.AutomaticFires.enabledOnStart

local MAX_FIRES = 50
local LATENT_BYTE_RATE = 128000

local clockedOnPlayers = {}
local streetNameRequests = {}
local areaOfPatrol = Config.AutomaticFires.areaOfPatrol.default or 'city'
local allAreasEnabled = false
local lastAdd = {}
local lighterCooldown = {}

local function getFireCount()
    local count = 0
    for _ in pairs(Fires) do count = count + 1 end
    return count
end

local function withinDistance(a, b, max)
    if not a or not b then return false end
    return #(vector3(a.x, a.y, a.z) - vector3(b.x, b.y, b.z)) <= max
end

local function clampSize(fireType, size)
    local cfg = FireTypes[fireType]
    if not cfg then return nil end
    if size > cfg.maxSizeManual then return nil, 'above' end
    if size < cfg.minSizeManual then return nil, 'below' end
    return size
end

function ScheduleFireRemoval(fireId, seconds)
    SetTimeout(seconds * 1000, function()
        if Fires[fireId] then RemoveFire(fireId) end
    end)
end

function ScheduleFireSpread(fireId)
    SetTimeout(Config.Spread.timer * 1000, function()
        if Fires[fireId] and not Fires[fireId].removing then SpreadFire(fireId) end
    end)
end

function SpreadFire(fireId)
    local origin = Fires[fireId]
    if not origin then return end
    if getFireCount() >= MAX_FIRES then
        print(('[smartfires] SpreadFire blocked: fire limit reached (%d/%d)'):format(getFireCount(), MAX_FIRES))
        return
    end
    local d = Config.Spread.distance
    local newId = CreateFireId()
    local coords = vector3(
        origin.coords.x + math.random(-d * 10, d * 10) / 10,
        origin.coords.y + math.random(-d * 10, d * 10) / 10,
        origin.coords.z
    )
    AddFire(newId, coords, origin.size, origin.type, true, false, false)
end

function AddFire(fireId, coords, size, fireType, spreadable, sendAlert, isAutomatic, automaticData)
    local currentCount = getFireCount()
    if currentCount >= MAX_FIRES then
        print(('[smartfires] AddFire blocked: fire limit reached (%d/%d)'):format(currentCount, MAX_FIRES))
        return nil
    end

    local data = {
        coords = coords,
        size = size,
        initialSize = size,
        type = fireType,
        spreadable = spreadable,
        active = false,
        removing = false,
        automatic = automaticData or { created = false },
    }

    Fires[fireId] = data
    currentCount = currentCount + 1
    TriggerClientEvent('smartfires:client:syncFire', -1, fireId, data, false, false)
    print(('[smartfires] [MONITOR] AddFire id=%s | fires=%d/%d smoke=%d'):format(fireId, currentCount, MAX_FIRES,
        TableLength(Smoke)))

    if sendAlert and ((isAutomatic and Config.Alerts.automaticFires) or (not isAutomatic and Config.Alerts.manualFires)) then
        TriggerClientEvent('smartfires:client:fireAlert', -1, fireId)
        local reqId = CreateFireId()
        streetNameRequests[reqId] = { fireId = fireId, coords = coords, createdAt = GetGameTimer() }
        TriggerClientEvent('smartfires:client:fetchStreetName', -1, reqId, coords)
    end

    if (isAutomatic and Config.AutoRemove.automaticFires) or (not isAutomatic and Config.AutoRemove.manualFires) then
        ScheduleFireRemoval(fireId, Config.AutoRemove.timer)
    end

    if spreadable then
        ScheduleFireSpread(fireId)
    end

    return fireId
end

function RemoveFire(fireId)
    if not Fires[fireId] then return end
    Fires[fireId].removing = true
    TriggerClientEvent('smartfires:client:syncFire', -1, fireId, Fires[fireId], true, false)
    Fires[fireId] = nil
    print(('[smartfires] [MONITOR] RemoveFire id=%s | fires=%d/%d'):format(fireId, getFireCount(), MAX_FIRES))
end

function AddSmoke(smokeId, coords, size, smokeType)
    local data = { coords = coords, size = size, type = smokeType, active = false, removing = false }
    Smoke[smokeId] = data
    TriggerClientEvent('smartfires:client:syncSmoke', -1, smokeId, data, false, false)
    return smokeId
end

function RemoveSmoke(smokeId)
    if not Smoke[smokeId] then return end
    Smoke[smokeId].removing = true
    TriggerClientEvent('smartfires:client:syncSmoke', -1, smokeId, Smoke[smokeId], true, false)
    Smoke[smokeId] = nil
end

local function notify(src, msg)
    TriggerClientEvent('smartfires:client:notify', src, msg)
end

local function clockPlayerOn(src)
    clockedOnPlayers[src] = true
    notify(src, Locale.clockedOn)
end

local function clockPlayerOff(src)
    clockedOnPlayers[src] = nil
    notify(src, Locale.clockedOff)
end

local function getQualifyingPlayerCount()
    local cfg = Config.AutomaticFires
    if cfg.clockOnSystem.enabled then
        local count = 0
        for _ in pairs(clockedOnPlayers) do count = count + 1 end
        return count
    end

    local count = 0
    for _, playerId in ipairs(GetPlayers()) do
        local job = Framework.GetJob(tonumber(playerId))
        if job and TableHas(cfg.qualifyingJobs, job) then
            count = count + 1
        end
    end
    return count
end

local function pickRandomLocation()
    local cfg = Config.AutomaticFires
    if cfg.areaOfPatrol.enabled and not allAreasEnabled then
        local area = Locations[areaOfPatrol]
        if not area or #area == 0 then return nil end
        return area[math.random(1, #area)]
    end

    local all = {}
    for _, locs in pairs(Locations) do
        for _, loc in ipairs(locs) do all[#all + 1] = loc end
    end
    if #all == 0 then return nil end
    return all[math.random(1, #all)]
end

local function pickRandomFireType()
    local types = Config.AutomaticFires.fireTypesToSpawn
    local eligible = {}
    for _, entry in ipairs(types) do
        if math.random() <= entry.chance then eligible[#eligible + 1] = entry.type end
    end
    if #eligible == 0 then return types[1].type end
    return eligible[math.random(1, #eligible)]
end

function SpawnAutomaticFire()
    local location = pickRandomLocation()
    if not location then return end

    local fireType = location.type or pickRandomFireType()
    local cfg = FireTypes[fireType]
    if not cfg then return end

    local size = location.size or math.random(cfg.minSizeAutomatic * 10, cfg.maxSizeAutomatic * 10) / 10
    local numFlames = location.numberOfFlames or 1
    local spreadable = location.spreadable
    if spreadable == nil then spreadable = Config.Spread.automaticFires end

    local automaticData = { created = true, type = location.description or fireType }

    for i = 1, numFlames do
        local fireId = CreateFireId()
        local coords = location.coords
        if i > 1 then
            coords = vector3(
                location.coords.x + math.random(-3, 3) + 0.0,
                location.coords.y + math.random(-3, 3) + 0.0,
                location.coords.z
            )
        end
        AddFire(fireId, coords, size, fireType, spreadable, i == 1, true, automaticData)
    end

    Framework.SendLog('Automatic Fire Created',
        ('Type: %s, Size: %s, Location: %s'):format(fireType, size, location.description or 'unknown'))
end

if Config.AutomaticFires.enabled then
    CreateThread(function()
        while true do
            local freq = Config.AutomaticFires.frequency
            Wait(math.random(freq.min, freq.max) * 1000)

            if AutomaticFiresEnabled then
                local players = getQualifyingPlayerCount()
                if players >= Config.AutomaticFires.minimumPlayers then
                    SpawnAutomaticFire()
                end
            end
        end
    end)
end

local function registerCommand(cmdCfg, handler)
    if not cmdCfg.enabled then return end
    RegisterCommand(cmdCfg.name, function(source, args)
        if not Framework.CheckPermission(source, cmdCfg.permission) then
            notify(source, Locale.noPermission)
            return
        end
        handler(source, args)
    end, false)
end

registerCommand(Config.Commands.megaFeu, function(src)
    if not Framework.CheckPermission(src, Config.Commands.megaFeu.permission) then return end
    TriggerClientEvent('smartfires:client:doStartFire', src, { 'normal', '4', '25', 'true' })
end)

registerCommand(Config.Commands.startFire, function(src, args)
    TriggerClientEvent('smartfires:client:doStartFire', src, args)
end)

registerCommand(Config.Commands.startSmoke, function(src, args)
    local smokeType = string.lower(tostring(args[1]))
    local cfg = SmokeTypes[smokeType]

    if not args[1] or not cfg then
        notify(src, args[2] == nil and Locale.invalidSmokeTypeAndSize or Locale.invalidSmokeType)
        return
    end
    if not args[2] then
        notify(src, Locale.invalidSmokeSize)
        return
    end

    local size = tonumber(args[2])
    if not size then
        notify(src, Locale.invalidSmokeSize)
        return
    end
    if size > cfg.maxSize then
        notify(src, Locale.smokeSizeAboveMaximum)
        return
    end
    if size < cfg.minSize then
        notify(src, Locale.smokeSizeBelowMinimum)
        return
    end

    local coords = Framework.GetPlayerCoords(src)
    if not coords then return end

    AddSmoke(CreateFireId(), coords, size + 0.0, smokeType)
    Framework.SendLog('Smoke Started Manually', ('Type: %s, Size: %s'):format(smokeType, size))
end)

registerCommand(Config.Commands.stopFire, function(src, args)
    local coords = Framework.GetPlayerCoords(src)
    if not coords then return end

    if args[1] then
        local radius = tonumber(args[1])
        if not radius then
            notify(src, Locale.radiusTooLarge)
            return
        end
        if radius > Config.Commands.stopFire.maxRadius then
            notify(src, Locale.radiusTooLarge)
            return
        end

        local stopped = 0
        for fireId, fireData in pairs(Fires) do
            if #(coords - fireData.coords) < radius then
                Framework.SendLog('Fire Stopped Manually',
                    ('Type: %s, ID: %s, Radius: %s'):format(fireData.type, fireId, radius))
                RemoveFire(fireId)
                stopped = stopped + 1
            end
        end

        if stopped == 0 then
            notify(src, Locale.noNearbyFiresInRadius)
        else
            notify(src, ('%s %s %s'):format(Locale.stopped, stopped, stopped > 1 and Locale.fires or Locale.fire))
        end
    else
        local nearestId, nearestDist = nil, Config.Commands.stopFire.maxNearestDistance
        for fireId, fireData in pairs(Fires) do
            local dist = #(coords - fireData.coords)
            if dist < nearestDist then
                nearestId = fireId
                nearestDist = dist
            end
        end

        if not nearestId then
            notify(src, Locale.noNearbyFire)
        else
            Framework.SendLog('Fire Stopped Manually', ('Type: %s, ID: %s'):format(Fires[nearestId].type, nearestId))
            RemoveFire(nearestId)
            notify(src, Locale.nearbyFireStopped)
        end
    end
end)

registerCommand(Config.Commands.stopAllFires, function(src)
    local count = TableLength(Fires)
    if count > 0 then
        Fires = {}
        TriggerClientEvent('smartfires:client:clearAll', -1, false)
        notify(src, Locale.allFiresStopped)
        Framework.SendLog('All Fires Stopped Manually', ('Fires Stopped: %s'):format(count))
    else
        notify(src, Locale.noFiresFound)
    end
end)

registerCommand(Config.Commands.stopSmoke, function(src, args)
    local coords = Framework.GetPlayerCoords(src)
    if not coords then return end

    if args[1] then
        local radius = tonumber(args[1])
        if not radius then
            notify(src, Locale.radiusTooLarge)
            return
        end
        if radius > Config.Commands.stopSmoke.maxRadius then
            notify(src, Locale.radiusTooLarge)
            return
        end

        local stopped = 0
        for smokeId, smokeData in pairs(Smoke) do
            if #(coords - smokeData.coords) < radius then
                Framework.SendLog('Smoke Stopped Manually',
                    ('Type: %s, ID: %s, Radius: %s'):format(smokeData.type, smokeId, radius))
                RemoveSmoke(smokeId)
                stopped = stopped + 1
            end
        end

        if stopped == 0 then
            notify(src, Locale.noNearbySmokeInRadius)
        else
            notify(src, ('%s %s %s'):format(Locale.stopped, stopped, stopped > 1 and Locale.smokes or Locale.smoke))
        end
    else
        local nearestId, nearestDist = nil, Config.Commands.stopSmoke.maxNearestDistance
        for smokeId, smokeData in pairs(Smoke) do
            local dist = #(coords - smokeData.coords)
            if dist < nearestDist then
                nearestId = smokeId
                nearestDist = dist
            end
        end

        if not nearestId then
            notify(src, Locale.noNearbySmoke)
        else
            Framework.SendLog('Smoke Stopped Manually', ('Type: %s, ID: %s'):format(Smoke[nearestId].type, nearestId))
            RemoveSmoke(nearestId)
            notify(src, Locale.nearbySmokeStopped)
        end
    end
end)

registerCommand(Config.Commands.stopAllSmoke, function(src)
    local count = TableLength(Smoke)
    if count > 0 then
        Smoke = {}
        TriggerClientEvent('smartfires:client:clearAll', -1, true)
        notify(src, Locale.allSmokeStopped)
        Framework.SendLog('All Smoke Stopped Manually', ('Smoke Stopped: %s'):format(count))
    else
        notify(src, Locale.noSmokeFound)
    end
end)

registerCommand(Config.AutomaticFires.toggleCommand, function(src)
    AutomaticFiresEnabled = not AutomaticFiresEnabled
    TriggerClientEvent('smartfires:client:toggleAuto', -1, AutomaticFiresEnabled)
    if AutomaticFiresEnabled then
        notify(src, Locale.automaticFiresEnabled)
        Framework.SendLog('Toggled Automatic Fires On', GetPlayerName(src))
    else
        notify(src, Locale.automaticFiresDisabled)
        Framework.SendLog('Toggled Automatic Fires Off', GetPlayerName(src))
    end
end)

registerCommand(Config.AutomaticFires.triggerCommand, function(src)
    SpawnAutomaticFire()
    notify(src, Locale.triggeredAutomaticFire)
end)

if Config.AutomaticFires.areaOfPatrol.enabled then
    registerCommand(Config.AutomaticFires.areaOfPatrol.setCommand, function(src, args)
        if not args[1] then
            notify(src, Locale.areaOfPatrolNotFound)
            return
        end
        local area = string.lower(args[1])
        if not Locations[area] then
            notify(src, Locale.areaOfPatrolNotFound)
            return
        end
        areaOfPatrol = area
        notify(src, Locale.areaOfPatrolSet .. area)
    end)

    registerCommand(Config.AutomaticFires.areaOfPatrol.toggleAllCommand, function(src)
        allAreasEnabled = not allAreasEnabled
        notify(src, allAreasEnabled and Locale.allAreasEnabled or Locale.allAreasDisabled)
        Framework.SendLog(allAreasEnabled and 'All Areas Enabled' or 'All Areas Disabled', GetPlayerName(src))
    end)
end

if Config.AutomaticFires.clockOnSystem.enabled then
    local cs = Config.AutomaticFires.clockOnSystem
    if cs.clockOnCommand.enabled then
        RegisterCommand(cs.clockOnCommand.name, function(source) clockPlayerOn(source) end, false)
    end
    if cs.clockOffCommand.enabled then
        RegisterCommand(cs.clockOffCommand.name, function(source) clockPlayerOff(source) end, false)
    end
end

RegisterNetEvent('smartfires:server:requestState', function()
    local src = source
    local fireCount = getFireCount()
    local smokeCount = TableLength(Smoke)
    print(('[smartfires] [MONITOR] setState -> player %s | fires=%d smoke=%d'):format(src, fireCount, smokeCount))
    TriggerLatentClientEvent('smartfires:client:setState', src, LATENT_BYTE_RATE, Fires, Smoke, AutomaticFiresEnabled)
end)

RegisterNetEvent('smartfires:server:addFire', function(payload)
    local src = source
    if type(payload) ~= 'table' then return end

    local now = GetGameTimer()
    if lastAdd[src] and now - lastAdd[src] < 100 then return end
    lastAdd[src] = now

    local action = payload.action
    if action == 'command' then
        if not Framework.CheckPermission(src, Config.Commands.startFire.permission) then return end
    else
        return
    end

    if type(payload.type) ~= 'string' or not FireTypes[payload.type] then return end

    local size = tonumber(payload.size)
    if not size then return end
    local clamped = clampSize(payload.type, size)
    if not clamped then return end

    if type(payload.coords) ~= 'vector3' and type(payload.coords) ~= 'table' then return end
    local coords = vector3(payload.coords.x, payload.coords.y, payload.coords.z)

    local playerCoords = Framework.GetPlayerCoords(src)
    if not withinDistance(playerCoords, coords, Config.Distances.fireSpawn) then return end

    local spreadable = payload.spreadable == true
    local fireId = payload.fireId
    if type(fireId) ~= 'string' then fireId = CreateFireId() end

    AddFire(fireId, coords, clamped, payload.type, spreadable, payload.isFirst == true, false, false)

    if payload.isFirst then
        Framework.SendLog('Fire Started Manually', ('Type: %s, Size: %s'):format(payload.type, clamped))
    end
end)

RegisterNetEvent('smartfires:server:updateFire', function(fireId, size, removing)
    local src = source
    if not Fires[fireId] then return end

    local job = Framework.GetJob(src)
    if job ~= 'pompier' then return end

    local playerCoords = Framework.GetPlayerCoords(src)
    if not withinDistance(playerCoords, Fires[fireId].coords, Config.Distances.extinguish + 5.0) then return end

    if removing then
        local fireType = Fires[fireId].type
        local initialSize = Fires[fireId].initialSize
        RemoveFire(fireId)
        Framework.PaySociety()
        Framework.SendLog('Fire Extinguished', ('Type: %s, Initial Size: %s'):format(fireType, initialSize))
    else
        local s = tonumber(size)
        if s and Fires[fireId] then
            Fires[fireId].size = s
            TriggerClientEvent('smartfires:client:syncFire', -1, fireId, { size = s }, false, true)
        end
    end
end)

RegisterNetEvent('smartfires:server:returnStreetName', function(reqId, streetName)
    local req = streetNameRequests[reqId]
    if not req then return end
    streetNameRequests[reqId] = nil

    local fireId = req.fireId
    if not Fires[fireId] then return end

    local fireData = Fires[fireId]
    local fireType = fireData.type
    if fireData.automatic and fireData.automatic.created then
        fireType = fireData.automatic.type or fireType
    end

    local locationLabel = (streetName and streetName ~= '') and tostring(streetName) or "Localisation inconnue"

    local dispatchTitle = "Départ d'incendie"
    local dispatchCode = "10-70"
    local dispatchPriority = "high"
    local dispatchDesc = "Signalement d'un départ d'incendie en cours."

    if fireType == 'chemical' then
        dispatchTitle = "Incendie Chimique / HazMat"
        dispatchCode = "10-71"
        dispatchPriority = "high"
        dispatchDesc = ("Incendie chimique détecté sur %s. Risque toxique élevé, équipement spécialisé recommandé.")
            :format(locationLabel)
    elseif fireType == 'electrical' then
        dispatchTitle = "Incendie Électrique"
        dispatchCode = "10-70"
        dispatchPriority = "medium"
        dispatchDesc = ("Incident électrique signalé sur %s. Prudence face aux risques d'électrocution."):format(
            locationLabel)
    elseif fireType == 'bonfire' or fireType == 'wildfire' then
        dispatchTitle = "Feu de Végétation / Forêt"
        dispatchCode = "10-72"
        dispatchPriority = "medium"
        dispatchDesc = ("Départ de feu de végétation signalé sur %s. Risque rapide de propagation."):format(
            locationLabel)
    else
        dispatchTitle = "Incendie de Structure / Bâtiment"
        dispatchCode = "10-70"
        dispatchPriority = "high"
        dispatchDesc = ("Incendie majeur signalé sur %s. Intervention immédiate des pompiers requise."):format(
            locationLabel)
    end

    pcall(function()
        exports["PRLF_discordRPC"]:AddDispatch({ -- ParislifeRP : appels vers la tablette shado (via le dispatch ParisLife)
            job = "pompier",
            priority = dispatchPriority,
            title = dispatchTitle,
            description = dispatchDesc,
            code = dispatchCode,
            location = {
                label = locationLabel,
                coords = req.coords
            },
            time = 600
        })
    end)

    local label = Locale.fireAlert .. ' ' .. fireType .. ' ' .. Locale.fireDescription
    if streetName and streetName ~= '' then
        label = label .. ' - ' .. tostring(streetName)
    end

    -- TriggerClientEvent('smartfires:client:triggerDispatch', -1, req.coords, label)
end)

if Config.ExplosionFires.enabled then
    AddEventHandler('explosionEvent', function(sender, ev)
        for _, t in ipairs(Config.ExplosionFires.ignoreTypes) do
            if t == ev.explosionType then return end
        end

        local custom = Config.ExplosionFires.customTypes[ev.explosionType]
        local size = custom and custom.size or Config.ExplosionFires.defaultSize
        local fireType = custom and custom.type or Config.ExplosionFires.defaultType
        local offset = Config.ExplosionFires.offset

        local coords = vector3(ev.posX + offset.x, ev.posY + offset.y, ev.posZ + offset.z)
        AddFire(CreateFireId(), coords, size, fireType, Config.Spread.explosionFires, Config.Alerts.explosionFires, false,
            false)
    end)
end

AddEventHandler('playerDropped', function()
    local src = source
    clockedOnPlayers[src] = nil
    lastAdd[src] = nil
    lighterCooldown[src] = nil
end)

CreateThread(function()
    local CLEANUP_INTERVAL = 5 * 60 * 1000 -- 5 minutes
    local REQUEST_TTL      = 60 * 1000     -- 60 seconds max lifetime
    while true do
        Wait(CLEANUP_INTERVAL)
        local now = GetGameTimer()
        local purged = 0
        for reqId, req in pairs(streetNameRequests) do
            if req.createdAt and (now - req.createdAt) > REQUEST_TTL then
                streetNameRequests[reqId] = nil
                purged = purged + 1
            end
        end
        if purged > 0 then
            print(('[smartfires] [MONITOR] Purged %d orphaned streetNameRequests'):format(purged))
        end
    end
end)
