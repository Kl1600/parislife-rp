function count_table(t)
    local count = 0
    for k, v in pairs(t) do
        count = count + 1
    end
    return count
end

local cachedTokenRequests = {}
local cachedPlayerTokens = {}

RegisterNetEvent("wolf:tonculrose", function()
    local source = source
    local token = math.random(999999999)

    if (cachedTokenRequests[source]) then
        return
    else
        cachedTokenRequests[source] = true
    end

    cachedPlayerTokens[source] = token
    TriggerClientEvent("wolf:tonculrose", source, token)
end)

exports("GetAllPlayer", function(event, callback)
    RegisterNetEvent(event, function(token, ...)
        local source = source

        if (token ~= cachedPlayerTokens[source]) then
            return
        end

        local token = math.random(999999999)
        cachedPlayerTokens[source] = token
        TriggerClientEvent("wolf:tonculrose", source, token)

        callback(source, ...)
    end)
end)
