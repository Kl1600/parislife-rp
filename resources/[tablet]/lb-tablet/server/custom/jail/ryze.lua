if Config.JailScript ~= "ryze_scripts" then
    return
end

local ESX = exports["es_extended"]:getSharedObject()

-- Positions par défaut des cellules selon le métier (Cellule N°1 de chaque mapping)
local defaultCells = {
    ["police"] = { x = -1075.328125, y = -799.657654, z = 10.951617 },
    ["gn"] = { x = -476.648315, y = 6034.819336, z = 34.371563 },
    ["municipale"] = { x = -571.353638, y = -429.414886, z = 31.160089 },
    ["douane"] = { x = 1570.2612, y = 842.0398, z = 78.127 }
}

---@param identifier string
---@param time integer The jail time in seconds
---@param reason string
---@param officerSource number
---@return boolean success
function JailPlayer(identifier, time, reason, officerSource)
    local minutes = math.floor(time / 60)
    local source = GetSourceFromIdentifier(identifier)

    if not source then
        return false
    end

    local xOfficer = ESX.GetPlayerFromId(officerSource)
    local officerJob = xOfficer and xOfficer.job.name or "police"
    local cell = defaultCells[officerJob] or defaultCells["police"]

    MySQL.insert.await('REPLACE INTO gardevue (steam, posx, posy, posz, time) VALUES (?, ?, ?, ?, ?)', {
        identifier, cell.x, cell.y, cell.z, minutes
    })

    TriggerClientEvent('SetGardeVue', source, cell.x, cell.y, cell.z, minutes)

    return true
end

---@param identifier string
---@return boolean success
function UnjailPlayer(identifier)
    local source = GetSourceFromIdentifier(identifier)

    MySQL.query.await('DELETE FROM gardevue WHERE steam = ?', { identifier })

    if source then
        TriggerClientEvent('StopGardeVueClient', source)
    end

    return true
end

---@param identifier string
---@return integer remainingTime seconds
function GetRemainingPrisonSentence(identifier)
    local time = MySQL.scalar.await("SELECT time FROM gardevue WHERE steam = ?", { identifier }) or 0
    return time * 60
end
