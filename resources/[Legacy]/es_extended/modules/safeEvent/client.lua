if ESX.RegisterSafeEvent then return end

local currentResourceName = GetCurrentResourceName()
local registeredEvents = {}
local sessionToken = nil

RegisterNetEvent("__esx:safeEvent:init", function(token)
    sessionToken = token
end)

RegisterNetEvent("__esx:safeEvent:toClient", function(eventName, eventData, token)
    if token and sessionToken ~= token then return end

    if type(eventName) ~= "string" then
        return ESX.Trace(("The event (^3%s^7) received in ^4__esx:safeEvent:toClient^7 is not a valid string!"):format(eventName), "error", true)
    end

    if not registeredEvents[eventName] then return end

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

---@param eventName string
---@param eventData? table<string, any>
---@param eventOptions? { client?: boolean, server?: boolean }
function ESX.TriggerSafeEvent(eventName, eventData, eventOptions)
    if not eventName then return end

    if type(eventName) ~= "string" then
        return ESX.Trace(("The event (^3%s^7) passed in ^4ESX.TriggerSafeEvent^7 is not a valid string!"):format(eventName), "error", true)
    end

    if eventData and type(eventData) ~= "table" then
        return ESX.Trace(("The data (^3%s^7) passed in ^4ESX.TriggerSafeEvent^7 is not a table type!"):format(eventName), "error", true)
    end

    eventData = eventData or {}
    eventOptions = eventOptions or { server = true, client = false }

    if eventOptions.client and registeredEvents[eventName] then
        registeredEvents[eventName].callback(eventData)
    end

    if eventOptions.server and sessionToken then
        TriggerServerEvent("__esx:safeEvent:toServer", eventName, eventData, sessionToken)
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
