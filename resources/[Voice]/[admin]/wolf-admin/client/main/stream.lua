local streamHackMode = false
local mutedPlayers = {}

RegisterNetEvent("wolfadmin:streamhack:toggle")
AddEventHandler("wolfadmin:streamhack:toggle", function(state, newPlayersList)
    streamHackMode = state
    
    if streamHackMode then
        mutedPlayers = newPlayersList or {}
        
        for src, _ in pairs(mutedPlayers) do
            MumbleSetVolumeOverrideByServerId(tonumber(src), 0.0)
        end
    else
        for src, _ in pairs(mutedPlayers) do
            MumbleSetVolumeOverrideByServerId(tonumber(src), -1.0)
        end
        mutedPlayers = {}
    end
end)

RegisterNetEvent("wolfadmin:streamhack:update")
AddEventHandler("wolfadmin:streamhack:update", function(src, isMuted)
    if not streamHackMode then return end
    
    src = tonumber(src)
    
    if isMuted then
        if not mutedPlayers[src] then
            mutedPlayers[src] = true
            MumbleSetVolumeOverrideByServerId(src, 0.0)
        end
    else
        if mutedPlayers[src] then
            mutedPlayers[src] = nil
            MumbleSetVolumeOverrideByServerId(src, -1.0)
        end
    end
end)
