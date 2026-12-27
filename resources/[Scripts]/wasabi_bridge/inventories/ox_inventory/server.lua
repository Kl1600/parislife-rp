---@diagnostic disable: duplicate-set-field
-----------------For support, scripts, and more----------------
--------------- https://discord.gg/wasabiscripts  -------------
---------------------------------------------------------------
-- Use this file to add support for another inventory by simply copying the file and replacing the logic within the functions

local found = GetResourceState('ox_inventory')
if found ~= 'started' and found ~= 'starting' then return end

WSB.inventorySystem = 'ox_inventory'
WSB.inventory = {}

local registeredStashes = {}
local registeredShops = {}

-- Réinitialise le cache quand ox_inventory redémarre (sinon les shops/coffres ne sont plus réenregistrés)
AddEventHandler('onResourceStart', function(resourceName)
    if resourceName == 'ox_inventory' then
        registeredStashes = {}
        registeredShops = {}
    end
end)

function WSB.inventory.getItemSlot(source, item)
    return exports.ox_inventory:GetSlotIdWithItem(source, item) or false
end

function WSB.inventory.getItemSlots(source, item)
    local src = source
    return exports.ox_inventory:GetSlotIdsWithItem(src, item)
end

function WSB.inventory.getItemMetadata(source, slot)
    local item = exports.ox_inventory:GetSlot(source, slot)
    return item and item.metadata or {}
end

function WSB.inventory.setItemMetadata(source, slot, metadata)
    return exports.ox_inventory:SetMetadata(source, slot, metadata)
end

---Clears specified inventory
---@param source number
---@param keepItems string | table
function WSB.inventory.clearInventory(source, identifier, keepItems)
    exports.ox_inventory:ClearInventory(source, type(keepItems) == 'table' and next(keepItems) and keepItems or nil)
end

ESX = exports.es_extended:getSharedObject()

---------------------------------------------------------------
-- SECURE REGISTER STASH
---------------------------------------------------------------
WSB.registerCallback('wasabi_bridge:registerStash', function(_source, cb, data)
    local xPlayer = ESX.GetPlayerFromId(_source)
    if not xPlayer then
        cb(false)
        return
    end

    -- Vérifie que le job est autorisé (et non OR)
    if xPlayer.getJob() and (xPlayer.job.name ~= "ambulance" and xPlayer.job.name ~= "pompier") then
        cb(false)
        return
    end

    -- Vérifie la validité des données
    if not data or not data.name or not data.slots or not data.maxWeight then
        cb(false)
        return
    end

    -- Empêche un double enregistrement
    if registeredStashes[data.name] then
        cb(true)
        return
    end

    exports.ox_inventory:RegisterStash(
        data.name,
        data.name,
        data.slots,
        data.maxWeight,
        data.unique or false,
        nil,
        nil
    )

    registeredStashes[data.name] = true
    cb(true)
end)

---------------------------------------------------------------
-- SECURE REGISTER SHOP
---------------------------------------------------------------
WSB.registerCallback('wasabi_bridge:registerShop', function(_source, cb, data)
    local xPlayer = ESX.GetPlayerFromId(_source)
    if not xPlayer then
        cb(false)
        return
    end

    -- Vérifie que le job est autorisé
    if xPlayer.getJob() and (xPlayer.job.name ~= "ambulance" and xPlayer.job.name ~= "pompier") then
        cb(false)
        return
    end

    -- Vérifie la validité des données
    if not data or not data.identifier or not data.name or not data.inventory then
        cb(false)
        return
    end

    -- Empêche un double enregistrement
    if registeredShops[data.identifier] then
        cb(true)
        return
    end

    exports.ox_inventory:RegisterShop(data.identifier, {
        name = data.name,
        inventory = data.inventory,
        locations = data.locations
    })

    registeredShops[data.identifier] = true
    cb(true)
end)
