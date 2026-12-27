Core.RegisterModule("markers", "server")

local SAVE_FILE    = "modules/markers/data/markers.json"
local savedMarkers = {}

local function StripInternalFields(data)
    local clean = {}
    for k, v in pairs(data) do
        if k ~= "_chunk" and k ~= "_routing" and k ~= "id" then
            if type(v) ~= "function" then
                clean[k] = v
            end
        end
    end
    return clean
end

local function SaveToFile()
    local ok, encoded = pcall(json.encode, savedMarkers, { indent = true })
    if ok then
        SaveResourceFile(GetCurrentResourceName(), SAVE_FILE, encoded, -1)
    else
        print("^1[Markers] Erreur lors de la sauvegarde : " .. tostring(encoded) .. "^0")
    end
end

local function LoadFromFile()
    local data = LoadResourceFile(GetCurrentResourceName(), SAVE_FILE)
    if data and data ~= "" then
        local ok, decoded = pcall(json.decode, data)
        if ok and type(decoded) == "table" then
            savedMarkers = decoded
            print(("^2[Markers] %d marker(s) chargés depuis le fichier^0"):format(
                table.count and table.count(savedMarkers) or (function()
                    local n = 0
                    for _ in pairs(savedMarkers) do n = n + 1 end
                    return n
                end)()
            ))
        else
            print("^1[Markers] Fichier markers.json corrompu, réinitialisation^0")
            savedMarkers = {}
        end
    else
        savedMarkers = {}
        print("^3[Markers] Aucun fichier de sauvegarde trouvé, démarrage vide^0")
    end
end

AddEventHandler("onResourceStart", function(res)
    if res ~= GetCurrentResourceName() then return end
    LoadFromFile()
end)

LoadFromFile()

RegisterNetEvent("ryze_admin:marker:ready", function()
    local src = source
    if next(savedMarkers) then
        TriggerClientEvent("ryze_admin:marker:updateAll", src, savedMarkers)
    end
end)

RegisterNetEvent("ryze_admin:marker:save", function(markerId, markerData)
    assert(type(markerId) == "string" and #markerId > 0, "markerId invalide")
    assert(type(markerData) == "table", "markerData invalide")
    local xPlayer = ESX.GetPlayerFromId(source)

    if not xPlayer then return end
    if xPlayer.getGroup() ~= "admin" then 
        return
    end

    local clean = StripInternalFields(markerData)

    if clean.action and type(clean.action) == "function" then
        print("^3[Markers] Impossible de sauvegarder un marker avec action = function(). Utilise une string ID.^0")
        return
    end

    savedMarkers[markerId] = clean
    SaveToFile()

    TriggerClientEvent("ryze_admin:marker:update", -1, markerId, clean)
    print(("^2[Markers] Marker '%s' sauvegardé^0"):format(markerId))
end)

RegisterNetEvent("ryze_admin:marker:delete", function(markerId)
    assert(type(markerId) == "string", "markerId invalide")

    local xPlayer = ESX.GetPlayerFromId(source)

    if not xPlayer then return end
    if xPlayer.getGroup() ~= "admin" then 
        return
    end

    if not savedMarkers[markerId] then
        print(("^3[Markers] Marker '%s' introuvable^0"):format(markerId))
        return
    end

    savedMarkers[markerId] = nil
    SaveToFile()

    TriggerClientEvent("ryze_admin:marker:update", -1, markerId, nil)
    print(("^2[Markers] Marker '%s' supprimé^0"):format(markerId))
end)

RegisterNetEvent("ryze_admin:marker:deleteAll", function()
    local xPlayer = ESX.GetPlayerFromId(source)

    if not xPlayer then return end
    if xPlayer.getGroup() ~= "admin" then 
        return
    end

    savedMarkers = {}
    SaveToFile()
    TriggerClientEvent("ryze_admin:marker:updateAll", -1, {})
    print("^2[Markers] Tous les markers supprimés^0")
end)
