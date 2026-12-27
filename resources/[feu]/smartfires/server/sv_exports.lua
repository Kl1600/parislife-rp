exports('GetAllFires', function()
    return Fires
end)

exports('GetAllSmokes', function()
    return Smoke
end)

exports('GetAutoFiresState', function()
    return AutomaticFiresEnabled
end)

exports('StartFire', function(coords, size, fireType, spreadable, sendAlert, fireId)
    fireType = fireType or 'normal'
    size = size or 2.0
    if spreadable == nil then spreadable = false end
    if sendAlert == nil then sendAlert = true end
    fireId = fireId or CreateFireId()
    if not FireTypes[fireType] then return nil end
    AddFire(fireId, vector3(coords.x, coords.y, coords.z), size, fireType, spreadable, sendAlert, false, false)
    return fireId
end)

exports('StopFire', function(fireId)
    if Fires[fireId] then
        RemoveFire(fireId)
        return true
    end
    return false
end)

exports('StopAllFires', function()
    local count = TableLength(Fires)
    if count > 0 then
        Fires = {}
        TriggerClientEvent('smartfires:client:clearAll', -1, false)
    end
    return count
end)

exports('StartSmoke', function(coords, size, smokeType)
    smokeType = smokeType or 'normal'
    size = size or 2.0
    if not SmokeTypes[smokeType] then return nil end
    local smokeId = CreateFireId()
    AddSmoke(smokeId, vector3(coords.x, coords.y, coords.z), size, smokeType)
    return smokeId
end)

exports('StopSmoke', function(smokeId)
    if Smoke[smokeId] then
        RemoveSmoke(smokeId)
        return true
    end
    return false
end)

exports('SetAutoFires', function(state)
    AutomaticFiresEnabled = state and true or false
    TriggerClientEvent('smartfires:client:toggleAuto', -1, AutomaticFiresEnabled)
end)
