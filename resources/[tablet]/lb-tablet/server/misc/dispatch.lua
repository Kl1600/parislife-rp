local dispatches = {}
local dispatchIds = {}

function GetJobDispatches(job)
    local jobDispatches = dispatches[job]
    if not jobDispatches then
        jobDispatches = {}
    end
    return jobDispatches
end

local function generateId()
    local id = math.random(999999999)
    while dispatchIds[id] do
        id = math.random(999999999)
        Wait(0)
    end
    return id
end

local function validateOptions(options)
    options.time = math.floor(options.time or 300)
    options.job = options.job or "police"
    
    assert(type(options) == "table", "AddDispatch: options must be a table")
    assert(options.priority == "high" or options.priority == "medium" or options.priority == "low", "AddDispatch: options.priority must be 'high', 'medium' or 'low'")
    assert(type(options.code) == "string", "AddDispatch: options.code must be a string")
    assert(type(options.title) == "string", "AddDispatch: options.title must be a string")
    assert(type(options.description) == "string", "AddDispatch: options.description must be a string")
    assert(type(options.location) == "table", "AddDispatch: options.location must be a table")
    assert(type(options.location.label) == "string", "AddDispatch: options.location.label must be a string")
    
    local coordsValid = false
    if type(options.location.coords) == "vector2" or type(options.location.coords) == "vector3" or type(options.location.coords) == "vector4" then
        coordsValid = true
    elseif type(options.location.coords) == "table" and options.location.coords.x and options.location.coords.y then
        coordsValid = true
    end
    assert(coordsValid, "AddDispatch: options.location.coords must be a vector2 or have x and y keys")
    
    assert(type(options.time) == "number", "AddDispatch: options.time must be a number and greater than 0")
    
    return options
end

function RemoveAllDispatches(job)
    if not job then
        debugprint("RemoveAllDispatches: job is nil")
        return false
    end
    if not dispatches[job] then
        debugprint("RemoveAllDispatches: no dispatches for job", job)
        return true
    end
    debugprint("Removing all dispatches for job", job)
    for id, _ in pairs(dispatches[job]) do
        dispatches[job][id] = nil
        dispatchIds[id] = nil
    end
    TriggerClientEvent("tablet:removeAllDispatches", -1, job)
    return true
end

function RemoveDispatch(id)
    TriggerClientEvent("tablet:removeDispatch", -1, id)
    local job = dispatchIds[id]
    if not job then
        debugprint("RemoveDispatch: no dispatchJob", id)
        return false
    end
    if not dispatches[job] or not dispatches[job][id] then
        debugprint("RemoveDispatch: no currentDispatch", id)
        return false
    end
    debugprint("Removed dispatch", id, job)
    dispatches[job][id] = nil
    dispatchIds[id] = nil
    return true
end

local function QueueDispatchForRemoval(id, time, endTime)
    debugprint("Queued dispatch", id, "for removal in", time, "seconds")
    SetTimeout(time * 1000, function()
        local job = dispatchIds[id]
        if not job then
            debugprint("QueueDispatchForRemoval: dispatch", id, "does not exit (not in dispatchIds)")
            return
        end
        local currentDispatch = dispatches[job] and dispatches[job][id]
        if not currentDispatch then
            debugprint("QueueDispatchForRemoval: dispatch", id, "does not exit (not in dispatches)")
            return
        end
        if currentDispatch.endTime == endTime then
            RemoveDispatch(id)
        else
            debugprint("QueueDispatchForRemoval: dispatch", id, "has been updated, not removing. Current end time:", currentDispatch.endTime, "Original end time:", endTime)
        end
    end)
end

function AddDispatch(options)
    if Config.DispatchEnabled == false then
        debugprint("AddDispatch: Config.DispatchEnabled is set to false")
        return false
    end
    
    options = validateOptions(options)
    
--[[     if options.time > 3600 then
        if Config.LongDispatchWarning ~= false then
            infoprint("warning", FormatString("A dispatch with the name {name} was added with a time of {time} seconds. This is over an hour. Note that dispatch time is in seconds, not milliseconds. To disable this warning, set Config.LongDispatchWarning to false.", {
                name = options.title,
                time = options.time
            }))
        end
    end
     ]]
    local id = generateId()
    local endTime = os.time() + options.time
    
    local newDispatch = {
        id = id,
        job = options.job,
        priority = options.priority,
        code = options.code,
        title = options.title,
        description = options.description,
        image = options.image,
        timestamp = os.time() * 1000,
        fields = options.fields,
        sound = options.sound,
        location = options.location,
        blip = options.blip,
        endTime = endTime
    }
    
    if not dispatches[options.job] then
        dispatches[options.job] = {}
    end
    
    dispatches[options.job][id] = newDispatch
    dispatchIds[id] = options.job
    
    TriggerClientEvent("tablet:addDispatch", -1, newDispatch)
    QueueDispatchForRemoval(id, options.time, endTime)
    
    Log(nil, "Dispatch", "info", L("BACKEND.LOGS.NEW_DISPATCH", { title = options.title }), options, options.image)
    
    return id
end
exports("AddDispatch", AddDispatch)

function UpdateDispatch(id, options)
    local job = dispatchIds[id]
    local currentDispatch = nil
    if job and dispatches[job] then
        currentDispatch = dispatches[job][id]
    end
    
    if not currentDispatch then
        return false
    end
    
    options = validateOptions(options)
    options.job = job
    
    local endTime = os.time() + options.time
    
    for k, v in pairs(options) do
        currentDispatch[k] = v
    end
    currentDispatch.endTime = endTime
    
    dispatches[job][id] = currentDispatch
    
    TriggerClientEvent("tablet:updateDispatch", -1, currentDispatch)
    QueueDispatchForRemoval(id, options.time, endTime)
    
    return true
end
exports("UpdateDispatch", UpdateDispatch)

RegisterNetEvent("tablet:dispatch:respond", function(id)
    local src = source
    local job = dispatchIds[id]
    local currentDispatch = nil
    if job and dispatches[job] then
        currentDispatch = dispatches[job][id]
    end
    
    if not currentDispatch then
        return
    end
    
    local unit = GetPlayerUnit(src)
    if not unit then
        local firstName, lastName = GetCharacterName(src)
        unit = firstName .. " " .. lastName
    end
    
    if job == "police" then
        if not HasPermission(src, "Police", "dispatch", "view") then
            return debugprint("Player does not have permission to view dispatches (police)", src)
        end
    elseif job == "ambulance" then
        if not HasPermission(src, "Ambulance", "dispatch", "view") then
            return debugprint("Player does not have permission to view dispatches (ambulance)", src)
        end
    end
    
    if not currentDispatch.responders then
        currentDispatch.responders = {}
    end
    
    if table.contains(currentDispatch.responders, unit) then
        return debugprint("Player/unit has already responded to this dispatch", src)
    end
    
    table.insert(currentDispatch.responders, unit)
    
    dispatches[job][id] = currentDispatch
    TriggerClientEvent("tablet:updateDispatch", -1, currentDispatch)
end)

function GetDispatch(id)
    local job = dispatchIds[id]
    if not job then return nil end
    if dispatches[job] then
        return dispatches[job][id]
    end
    return nil
end
exports("GetDispatch", GetDispatch)

RegisterNetEvent("lb-tablet:addDispatch", function(options)
    local src = source
    if not Config.AllowClientDispatch then
        infoprint("error", GetPlayerName(src) .. " | " .. src .. " tried to add a dispatch from the client, but Config.AllowClientDispatch is set to false")
        return
    end
    AddDispatch(options)
end)

BaseCallback("deleteDispatch", function(src, cb, id)
    local job = dispatchIds[id]
    if not job then
        debugprint("deleteDispatch: no dispatchJob (invalid dispatch?)", id)
        return false
    end
    
    local capitalizedJob = job:gsub("^%l", string.upper)
    if not HasPermission(src, capitalizedJob, "dispatch", "delete") then
        debugprint(src, "does not have permission to delete dispatches")
        return false
    end
    
    return RemoveDispatch(id)
end)

BaseCallback("clearDispatches", function(src, cb)
    local job = nil
    if HasPermission(src, "Police", "dispatch", "delete") then
        job = "police"
    elseif HasPermission(src, "Ambulance", "dispatch", "delete") then
        job = "ambulance"
    else
        debugprint(src, "does not have permission to clear dispatches")
        return false
    end
    
    RemoveAllDispatches(job)
    return true
end)            

