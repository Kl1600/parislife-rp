local slots = 60
local weight = 50000

local registeredStashes = {}
local stashGroups = {}

for job, permissions in pairs(Config.Police.Permissions) do
    if permissions.stash then
        stashGroups[job] = permissions.stash.view
    end
end

---@param stashId string
---@param label string
local function RegisterStash(stashId, label)
    if registeredStashes[stashId] then
        return
    end

    if GetResourceState("ox_inventory") == "started" then
        exports.ox_inventory:RegisterStash(stashId, label, slots, weight, nil, stashGroups)
    end

    debugprint("Registered stash:", stashId)

    registeredStashes[stashId] = true
end

---@param source number
---@param stashId string
---@param label string
function OpenStash(source, stashId, label)
    RegisterStash(stashId, label)

    if GetResourceState("qb-inventory") == "started" then
        exports["qb-inventory"]:OpenInventory(source, stashId, {
            maxweight = weight,
            slots = slots,
            label = label
        })
    elseif GetResourceState("ps-inventory") == "started" then
        exports["ps-inventory"]:OpenInventory(source, stashId, {
            maxweight = weight,
            slots = slots,
            label = label
        })
    end

    debugprint(source .. " opened stash: " .. stashId)

    TriggerClientEvent("tablet:police:openStash", source, stashId)
end

local hookid = exports.ox_inventory:registerHook('swapItems', function(payload)
    if type(payload.fromInventory) == 'string' and string.find(payload.fromInventory, "^case%-") then
        local itemName = nil

        if payload.fromSlot and type(payload.fromSlot) == 'table' then
            itemName = payload.fromSlot.name
        elseif type(payload.item) == 'table' then
            itemName = payload.item.name
        elseif type(payload.item) == 'string' then
            itemName = payload.item
        end

        if itemName then
            if payload.source then
                TriggerClientEvent('ox_lib:notify', payload.source, {
                    type = 'error',
                    description = "Impossible de retirer un objet/arme d'un casier de saisie."
                })
            end
            return false
        end
    end
end, {
    print = true
})
