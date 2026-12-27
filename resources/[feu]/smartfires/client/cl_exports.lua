local Foam = false

local function isFireNearby(range)
    range = range or 15.0
    local coords = GetEntityCoords(PlayerPedId())
    for _, data in pairs(Fires) do
        if data.active then
            if #(coords - data.coords) < range then
                return true
            end
        end
    end
    return false
end

local function isSmokeNearby(range)
    range = range or 15.0
    local coords = GetEntityCoords(PlayerPedId())
    for _, data in pairs(Smoke) do
        if data.active then
            if #(coords - data.coords) < range then
                return true
            end
        end
    end
    return false
end

local function isFireStillActive(fireId)
    return Fires[fireId] ~= nil and Fires[fireId].active == true
end

local function setFoam(state)
    Foam = state == true
    return Foam
end

local function getFoamState()
    return Foam
end

exports("IsFireNearby", isFireNearby)
exports("IsSmokeNearby", isSmokeNearby)
exports("IsFireStillActive", isFireStillActive)
exports("SetFoam", setFoam)
exports("GetFoamState", getFoamState)

exports("GetAllFires", function()
    return Fires
end)

exports("GetAllSmokes", function()
    return Smoke
end)
