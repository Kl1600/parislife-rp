if ESX.RegisterSafeEvent then return end

local MAX_HASH_ID, currentHashId = 65535, 0
local currentResourceName = GetCurrentResourceName()
local registeredEvents = {}
local sessionTokens = {}

local function generateHash()
    currentHashId = currentHashId < MAX_HASH_ID and currentHashId + 1 or 0
    return currentHashId
end

local function generateSessionToken()
    return ("%x%x%x"):format(math.random(0, 0xFFFF), math.random(0, 0xFFFF), GetGameTimer())
end

local function initPlayerToken(playerId)
    sessionTokens[playerId] = generateSessionToken()
    TriggerClientEvent("__esx:safeEvent:init", playerId, sessionTokens[playerId])
end

local function removePlayerToken(playerId)
    sessionTokens[playerId] = nil
end

RegisterNetEvent("__esx:safeEvent:toServer", function(eventName, eventData, token)
    local source = source

    if not sessionTokens[source] or sessionTokens[source] ~= token then
        return ESX.Trace(("Invalid safe event token from player ^3%s^7 for event ^4%s^7!"):format(source, eventName), "error", true)
    end

    if type(eventName) ~= "string" then
        return ESX.Trace(("The event (^3%s^7) received in ^4__esx:safeEvent:toServer^7 is not a valid string!"):format(eventName), "error", true)
    end

    if not registeredEvents[eventName] then
        return ESX.Trace(("The event (^3%s^7) passed in ^4ESX.TriggerSafeEvent^7 is not registered on server!"):format(eventName), "error", true)
    end

    eventData = eventData or {}
    eventData.source = source

    registeredEvents[eventName].callback(eventData)
end)

---@param eventName string
---@param cb function
function ESX.RegisterSafeEvent(eventName, cb) ---@diagnostic disable-line: duplicate-set-field
    if type(eventName) ~= "string" then
        return ESX.Trace(("The event (^3%s^7) passed in ^4ESX.RegisterEvent^7 is not a valid string!"):format(eventName), "error", true)
    end

    local invokingResource = GetInvokingResource() or GetCurrentResourceName()
    local cbType = type(cb)
    local isCbValid = (cbType == "function" or (cbType == "table" and cb?.__cfx_functionReference and true)) or false

    if not cb then
        return ESX.Trace(("No callback function has passed in ^4ESX.RegisterEvent^7 for (^3%s^7) within ^3%s^7"):format(eventName, invokingResource), "error", true)
    end

    if not isCbValid then
        return ESX.Trace(("The callback function passed in ^4ESX.RegisterEvent^7 for (^3%s^7) within ^3%s^7 is not a valid function!"):format(eventName, invokingResource), "error", true)
    end

    local originalCb = invokingResource == currentResourceName and cb

    if registeredEvents[eventName] then
        originalCb = registeredEvents[eventName].originalCallback
        ESX.Trace(("The event (^3%s^7) passed in ^4ESX.RegisterEvent^7 is being re-registered from ^2%s^7 to ^2%s^7!"):format(eventName, registeredEvents[eventName].resource, invokingResource), "info", true)
    end

    registeredEvents[eventName] = {
        originalCallback = originalCb,
        callback = cb,
        resource = invokingResource
    }
end

---@class CEventOptions
---@field client? boolean whether should call the client event (defaults to false)
---@field server? boolean whether should call the server event (defaults to false)

---@param eventName string
---@param source integer
---@param eventData? table<string, any>
---@param eventOptions? CEventOptions
function ESX.TriggerSafeEvent(eventName, source, eventData, eventOptions)
    if not eventName or not source then return end

    if type(eventName) ~= "string" then
        return ESX.Trace(("The event (^3%s^7) passed in ^4ESX.TriggerSafeEvent^7 is not a valid string!"):format(eventName), "error", true)
    end

    source = tonumber(source) --[[@as number]]
    source = source and math.floor(source)

    if not source or (source <= 0 and source ~= -1) then return ESX.Trace("The source passed in ^4ESX.TriggerSafeEvent^7 must be a valid player id or -1!", "error", true) end

    if eventData and type(eventData) ~= "table" then
        return ESX.Trace(("The data (^3%s^7) passed in ^4ESX.TriggerSafeEvent^7 is not a table type!"):format(eventName), "error", true)
    end

    eventData                     = eventData or {}
    eventData.source              = source
    eventData.__esx_triggerServer = eventOptions?.server == nil and false or eventOptions?.server
    eventData.__esx_triggerClient = eventOptions?.client == nil and false or eventOptions?.client
    eventData.__esx_hash          = generateHash()

    if eventOptions?.server and registeredEvents[eventName] then
        registeredEvents[eventName].callback(eventData)
    end

    if eventOptions?.client then
        if source == -1 then
            TriggerClientEvent("__esx:safeEvent:toClient", -1, eventName, eventData)
        else
            local token = sessionTokens[source]
            if token then
                TriggerClientEvent("__esx:safeEvent:toClient", source, eventName, eventData, token)
            end
        end
    end
end

local function onResourceStop(resource)
    if resource == currentResourceName then return end

    for eventName, data in pairs(registeredEvents) do
        if data.resource == resource then
            if data.originalCallback then
                ESX.RegisterSafeEvent(eventName, data.originalCallback)
            else
                registeredEvents[eventName] = nil
            end
        end
    end
end

AddEventHandler("onResourceStop", onResourceStop)

AddEventHandler("playerJoining", function()
    initPlayerToken(source)
end)

AddEventHandler("playerDropped", function()
    removePlayerToken(source)
end)

do
    for _, playerId in ipairs(GetPlayers()) do
        initPlayerToken(tonumber(playerId))
    end
end

do
    ESX.RegisterPlayerMethodOverrides({
        ---Triggers a safe event for the player.
        ---@param self xPlayer
        triggerSafeEvent = function(self)
            ---@param eventName string -- name of the safe event
            ---@param eventData? table -- data to send through the safe event
            ---@param eventOptions? CEventOptions data to define whether server, client, or both should be triggered (defaults to {server = false, client = true})
            return function(eventName, eventData, eventOptions)
                ESX.TriggerSafeEvent(eventName, self.source, eventData, eventOptions or { server = false, client = true })
            end
        end
    })
end

---@class xPlayer
---@field triggerSafeEvent fun(eventName: string, eventData: table, eventOptions?: CEventOptions)
