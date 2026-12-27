Core.RegisterModule("markers", "client")
local CHUNK_SIZE = 100

local XMarkersData     = {}
local markersByChunk   = {}
local nearbyMarkers    = {}
local closestMarker    = nil
local prevClosestId    = nil

local registeredActions = {}

function RegisterAction(actionId, callbacks)
    assert(type(actionId) == "string", "[Markers] RegisterAction: actionId doit être une string")
    assert(type(callbacks) == "table",  "[Markers] RegisterAction: callbacks doit être une table")
    registeredActions[actionId] = callbacks
    print(("^6[Markers] Action '%s' enregistrée^0"):format(actionId))
end

AddEventHandler("markers:registerAction", function(actionId, callbacks)
    RegisterAction(actionId, callbacks)
end)

local function DrawText3D(coords, text)
    local onScreen, _x, _y = World3dToScreen2d(coords.x, coords.y, coords.z)
    if onScreen then
        SetTextScale(0.35, 0.35)
        SetTextFont(4)
        SetTextProportional(1)
        SetTextColour(255, 255, 255, 215)
        SetTextEntry("STRING")
        SetTextCentre(1)
        AddTextComponentString(text)
        DrawText(_x, _y)
    end
end

local function GetChunkAtCoords(x, y)
    return (math.floor(x / CHUNK_SIZE) + 100) * 10000 + (math.floor(y / CHUNK_SIZE) + 100)
end

local function GetSurroundingChunks(playerCoords)
    local chunks = {}
    local cX = math.floor(playerCoords.x / CHUNK_SIZE)
    local cY = math.floor(playerCoords.y / CHUNK_SIZE)
    for dx = -1, 1 do
        for dy = -1, 1 do
            chunks[((cX + dx) + 100) * 10000 + ((cY + dy) + 100)] = true
        end
    end
    return chunks
end

local function DispatchAction(marker, event)
    if not marker or not marker.action then return end

    if type(marker.action) == "function" then
        if event == "onInteract" then
            marker.action(marker)
        end
        return
    end

    if type(marker.action) == "string" then
        local reg = registeredActions[marker.action]
        if reg and type(reg[event]) == "function" then
            reg[event](marker)
        elseif event == "onInteract" then
            print(("^3[Markers] Action '%s' non enregistrée (marker: %s)^0"):format(
                marker.action, tostring(marker.id)))
        end
    end
end

local function RegisterMarkerEntry(markerId, markerData)
    markerData.id = markerId

    local chunkId = GetChunkAtCoords(markerData.x, markerData.y)
    markerData._chunk = chunkId

    XMarkersData[markerId] = markerData

    if not markersByChunk[chunkId] then markersByChunk[chunkId] = {} end
    markersByChunk[chunkId][markerId] = markerData
end

local function UnregisterMarkerEntry(markerId)
    local m = XMarkersData[markerId]
    if m and markersByChunk[m._chunk] then
        markersByChunk[m._chunk][markerId] = nil
    end
    XMarkersData[markerId]  = nil
    nearbyMarkers[markerId] = nil
    if closestMarker and closestMarker.id == markerId then
        closestMarker = nil
        prevClosestId = nil
    end
end

RegisterNetEvent("ryze_admin:marker:update", function(markerId, markerData)
    if markerData == nil or markerData == 0 then
        local i = 1
        while XMarkersData[markerId .. "_" .. i] do
            UnregisterMarkerEntry(markerId .. "_" .. i)
            i = i + 1
        end
        UnregisterMarkerEntry(markerId)
        return
    end

    if markerData.positions and #markerData.positions > 0 then
        for i, pos in ipairs(markerData.positions) do
            local entry = {}
            for k, v in pairs(markerData) do entry[k] = v end
            entry.x         = pos.x or pos[1]
            entry.y         = pos.y or pos[2]
            entry.z         = pos.z or pos[3]
            entry.positions = nil
            RegisterMarkerEntry(markerId .. "_" .. i, entry)
        end
    else
        RegisterMarkerEntry(markerId, markerData)
    end
end)

RegisterNetEvent("ryze_admin:marker:updateAll", function(markers)
    XMarkersData     = {}
    markersByChunk   = {}
    nearbyMarkers    = {}
    closestMarker    = nil
    prevClosestId    = nil

    print(json.encode(markers))
    for id, data in pairs(markers or {}) do
        TriggerEvent("ryze_admin:marker:update", id, data)
    end
end)

CreateThread(function()
    while true do
        local coords       = GetEntityCoords(PlayerPedId())
        local activeChunks = GetSurroundingChunks(coords)

        local newNearby   = {}
        local newClosest  = nil
        local closestDist = 9999.0

        for chunkId in pairs(activeChunks) do
            if markersByChunk[chunkId] then
                for markerId, marker in pairs(markersByChunk[chunkId]) do
                    local dist = #(coords - vector3(marker.x, marker.y, marker.z))

                    if dist < (marker.renderDistance or 15.0) then
                        newNearby[markerId] = marker

                        local r = marker.radius or 1.5
                        if dist < r and dist < closestDist then
                            closestDist = dist
                            newClosest  = marker
                        end
                    end
                end
            end
        end

        local newClosestId = newClosest and newClosest.id or nil

        if newClosestId ~= prevClosestId then
            if prevClosestId and XMarkersData[prevClosestId] then
                DispatchAction(XMarkersData[prevClosestId], "onExit")
            end
            if newClosest then
                DispatchAction(newClosest, "onEnter")
            end
            prevClosestId = newClosestId
        end

        nearbyMarkers = newNearby
        closestMarker = newClosest

        Wait(250)
    end
end)

CreateThread(function()
    while true do
        local hasNearby = false

        for _, marker in pairs(nearbyMarkers) do
            hasNearby = true

            local mType   = marker.type   or 1
            local scale   = marker.scale  or vector3(1.0, 1.0, 1.0)
            local r       = marker.r      or 0
            local g       = marker.g      or 150
            local b       = marker.b      or 255
            local a       = marker.a      or 200
            local zOffset = marker.zOffset or -0.95

            DrawMarker(
                mType,
                marker.x, marker.y, marker.z + zOffset,
                0.0, 0.0, 0.0, 0.0, 0.0, 0.0,
                scale.x, scale.y, scale.z,
                r, g, b, a,
                false, true, 2, false, nil, nil, false
            )

            if marker.text3D then
                DrawText3D(vector3(marker.x, marker.y, marker.z + 0.5), marker.text3D)
            end
        end

        if closestMarker then
            BeginTextCommandDisplayHelp("STRING")
            AddTextComponentSubstringPlayerName("Appuyez sur ~INPUT_CONTEXT~ pour " ..
                (closestMarker.label or "Interagir"))
            EndTextCommandDisplayHelp(0, false, true, -1)

            if IsControlJustPressed(0, 38) and not IsNuiFocused() then
                DispatchAction(closestMarker, "onInteract")
                Wait(500)
            end
        end

        Wait(hasNearby and 0 or 500)
    end
end)

CreateThread(function()
    while not ESX.IsPlayerLoaded() do
        Wait(100)
    end

    TriggerServerEvent("ryze_admin:marker:ready")
end)

function SaveMarker(markerId, markerData)
    assert(type(markerId) == "string" and #markerId > 0, "[Markers] SaveMarker: markerId invalide")
    assert(type(markerData) == "table", "[Markers] SaveMarker: markerData invalide")
    assert(type(markerData.action) ~= "function", "[Markers] SaveMarker: action doit être une string ID, pas une function")
    TriggerServerEvent("ryze_admin:marker:save", markerId, markerData)
end

function DeleteMarker(markerId)
    assert(type(markerId) == "string", "[Markers] DeleteMarker: markerId invalide")
    TriggerServerEvent("ryze_admin:marker:delete", markerId)
end
