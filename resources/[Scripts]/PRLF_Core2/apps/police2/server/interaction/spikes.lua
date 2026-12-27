local _ENV = PRLF2_Env('police2') -- PRLF_Core2 : environnement isolé (PRLF_Police2)
local ESX = exports.es_extended:getSharedObject()
local Ox_inventory = exports.ox_inventory
local restrictedJob = {
    ["police"] = true,
    ["pn"] = true,
    ["gn"] = true,
    ["municipale"] = true
}

RegisterServerEvent('Ryze_Police:deploySpikestrip', function(data)
    local src = source
    local xPlayer = ESX.GetPlayerFromId(src)
    if not xPlayer then return end

    local jobName = xPlayer.getJob() and xPlayer.getJob().name
    if not jobName or not restrictedJob[jobName] then
        TriggerClientEvent("esx:showNotification", src, "Vous n'avez pas la compétence pour déployer des herses.")
        return
    end

    local count = Ox_inventory:Search(src, 'count', 'stopstick')
    local size = (data and data.size) or 1

    if count < size then return end

    Ox_inventory:RemoveItem(src, 'stopstick', size)

    local startPt = vector3(data.segment[1].x, data.segment[1].y, data.segment[1].z)
    local endPt = vector3(data.segment[2].x, data.segment[2].y, data.segment[2].z)
    local diff = endPt - startPt
    local heading = math.deg(math.atan(diff.y, diff.x)) - 90.0

    for i = 1, size do
        local t = (i - 0.5) / size
        local coords = startPt + (diff * t)
        local object = CreateObject(`p_ld_stinger_s`, coords.x, coords.y, coords.z, true, true, true)

        while not DoesEntityExist(object) do
            Wait(0)
        end

        SetEntityHeading(object, heading)
        Entity(object).state:set('inScope', true, true)
        Wait(300)
    end
end)

RegisterServerEvent('Ryze_Police:retrieveSpikestrip', function(netId)
    local src = source
    local ped = GetPlayerPed(src)
    local xPlayer = ESX.GetPlayerFromId(src)
    if not xPlayer then return end

    if GetVehiclePedIsIn(ped, false) ~= 0 then return end

    local pedPos = GetEntityCoords(ped)
    local spike = NetworkGetEntityFromNetworkId(netId)

    if not DoesEntityExist(spike) then return end

    local spikePos = GetEntityCoords(spike)
    if #(pedPos - spikePos) > 5 then return end

    local jobName = xPlayer.getJob() and xPlayer.getJob().name
    if not jobName or not restrictedJob[jobName] then
        TriggerClientEvent("esx:showNotification", src, "Vous n'avez pas la compétence pour ramasser des herses.")
        return
    end

    if not Ox_inventory:CanCarryItem(src, 'stopstick', 1) then return end

    DeleteEntity(spike)

    Ox_inventory:AddItem(src, 'stopstick', 1)
end)

PRLF2_Done('police2') -- PRLF_Core2 : fichier chargé jusqu'au bout
