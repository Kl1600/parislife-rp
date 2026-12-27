-- ParislifeRP : heure du dernier cambriolage (pour l'onglet « Mes missions » du menu illégal)
local lastRob = {}

RegisterNetEvent("skHouseRobbery:LeaveHouse")
AddEventHandler("skHouseRobbery:LeaveHouse", function()
    local source = source
    local xPlayer = ESX.GetPlayerFromId(source)

    if xPlayer then
        lastRob[xPlayer.identifier] = os.time()
        if xPlayer.job2 and xPlayer.job2.name ~= "unemployed2" and GetResourceState("resource") == "started" then
            exports.resource:AddPoints(
                xPlayer.job2.name,
                "burglary",
                "cambriolage",
                "Cambriolage de maison"
            )
        end
    end
end)

-- ParislifeRP : infos pour « Mes missions » (menu illégal)
-- le cœur du script est chiffré : le temps restant est estimé à partir de la sortie de la maison
exports('GetMissionInfo', function(src)
    local xPlayer = ESX.GetPlayerFromId(src)
    local first = Config.House and Config.House[1] or {}
    local total = first.cooldownPlayer or 7200
    local left = 0
    if xPlayer and lastRob[xPlayer.identifier] then
        left = math.max(0, total - (os.time() - lastRob[xPlayer.identifier]))
    end
    local points = {}
    for _, h in ipairs(Config.House or {}) do
        points[#points + 1] = { x = h.PositionEntry.x, y = h.PositionEntry.y, z = h.PositionEntry.z }
    end
    return { left = left, total = total, points = points, jobs = first.Alert and first.Alert.listJob or { 'police', 'gn' } }
end)

-- ParislifeRP : version légère (seulement le temps restant) pour la vérification en arrière-plan
exports('GetCooldownLeft', function(src)
    local xPlayer = ESX.GetPlayerFromId(src)
    if not xPlayer or not lastRob[xPlayer.identifier] then return 0 end
    local first = Config.House and Config.House[1] or {}
    local total = first.cooldownPlayer or 7200
    return math.max(0, total - (os.time() - lastRob[xPlayer.identifier]))
end)
