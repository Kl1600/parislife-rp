local noClipStaff = {}

local function isInNoClip(src)
    return noClipStaff[src] == true
end

local function sendVisibilityToViewer(viewerSrc, targetSrc)
    if viewerSrc == targetSrc then return end

    if isInNoClip(targetSrc) then
        TriggerClientEvent("RyzeNoclip:syncConceal", viewerSrc, targetSrc, 1)
    else
        TriggerClientEvent("RyzeNoclip:syncConceal", viewerSrc, targetSrc, 0)
    end
end

RegisterNetEvent("RyzeNoclip:setNoClipState")
AddEventHandler("RyzeNoclip:setNoClipState", function(state)
    local src = source
    noClipStaff[src] = state and true or nil

    for _, viewer in ipairs(GetPlayers()) do
        local v = tonumber(viewer)
        sendVisibilityToViewer(v, src)
    end

    for _, target in ipairs(GetPlayers()) do
        local t = tonumber(target)
        sendVisibilityToViewer(src, t)
    end
end)

AddEventHandler("playerDropped", function()
    local src = source

    if noClipStaff[src] then
        local ped = GetPlayerPed(src)
        if ped and DoesEntityExist(ped) then
            SetEntityCollision(ped, true, true)
            SetEntityVisible(ped, true, false)
            SetEntityInvincible(ped, false)
        end
    end

    noClipStaff[src] = nil

    for _, viewer in ipairs(GetPlayers()) do
        local v = tonumber(viewer)
        TriggerClientEvent("RyzeNoclip:syncConceal", v, src, 0)
    end
end)

AddEventHandler("playerJoining", function()
    local src = source

    for target, _ in pairs(noClipStaff) do
        sendVisibilityToViewer(src, target)
    end

    for _, viewer in ipairs(GetPlayers()) do
        local v = tonumber(viewer)
        sendVisibilityToViewer(v, src)
    end
end)

-- Re-broadcast conceal state after a staff TP (called from sv/main.lua)
AddEventHandler("WolfAdmin:refreshConcealAfterTp", function(staffSrc)
    if not isInNoClip(staffSrc) then return end

    for _, viewer in ipairs(GetPlayers()) do
        local v = tonumber(viewer)
        sendVisibilityToViewer(v, staffSrc)
    end
end)
