local _ENV = PRLF_Core.Env("ammu") -- environnement isolé du module (évite les conflits de variables)
if not PRLF_Core.IsEnabled("ammu") then return end

ESX = exports.es_extended:getSharedObject()
Data = {}

Citizen.CreateThread(function()
    local result = json.decode(LoadResourceFile(GetCurrentResourceName(), "data/ammu.json"))
    
    if result then    
        Data = result
    end
end)

function GetDataWithWeapon(source, weapon_name)
    local xPlayer = ESX.GetPlayerFromId(source)
    if not xPlayer or not Data[xPlayer.identifier] or not Data[xPlayer.identifier][weapon_name] then
        return nil
    end

    local currentTime = os.time()
    local validList = {}
    local hasExpired = false

    for i, item in ipairs(Data[xPlayer.identifier][weapon_name]) do
        if item.expiration and item.expiration > currentTime then
            table.insert(validList, item)
        else
            hasExpired = true
        end
    end

    if hasExpired then
        if #validList > 0 then
            Data[xPlayer.identifier][weapon_name] = validList
        else
            Data[xPlayer.identifier][weapon_name] = nil
        end
        SaveData()
    end

    return #validList > 0 and validList or nil
end

function GetWeaponVip(source) -- Player data
    local xPlayer = ESX.GetPlayerFromId(source)
    if xPlayer then
        return Data[xPlayer.identifier] or false
    else
        return false
    end
end

ESX.RegisterServerCallback('ryze:getVIPWeapon', function(source, cb)
    local xPlayer = ESX.GetPlayerFromId(source)
    local playerData = GetWeaponVip(source)
    local expirationData = {}

    if xPlayer and playerData then
        local currentTime = os.time()
        for weaponName, weaponList in pairs(playerData) do
            expirationData[weaponName] = {}
            local validList = {}
            for i = 1, #weaponList do
                local timeRemaining = weaponList[i].expiration - currentTime
                if timeRemaining > 0 then
                    table.insert(validList, weaponList[i])
                    table.insert(expirationData[weaponName], {count = weaponList[i].count, expiration = timeRemaining})
                end
            end
            if #validList ~= #weaponList then
                if #validList > 0 then
                    Data[xPlayer.identifier][weaponName] = validList
                else
                    Data[xPlayer.identifier][weaponName] = nil
                end
                SaveData()
            end
        end
    end

    cb(expirationData)
end)

function SaveData()
    SaveResourceFile(GetCurrentResourceName(), "data/ammu.json", json.encode(Data), -1)
end

function buyWeaponVIP(source, weapon_name, duration)
    local xPlayer = ESX.GetPlayerFromId(source)
    if not xPlayer or not duration then return end

    local currentTime = os.time()
    Data[xPlayer.identifier] = Data[xPlayer.identifier] or {}
    Data[xPlayer.identifier][weapon_name] = Data[xPlayer.identifier][weapon_name] or {}

    local expirationDuration = currentTime + duration
    table.insert(Data[xPlayer.identifier][weapon_name], {count = 1, expiration = expirationDuration})

    SaveData()
end
