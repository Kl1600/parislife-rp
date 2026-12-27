if not lib then return end

local eventHooks = {}
local microtime = os.microtime

local function emitLoopInventoryLog(action, payload, allowed)
	pcall(function()
		local itemName = nil
		if type(payload) == 'table' then
			itemName = payload.itemName
				or (type(payload.item) == 'table' and payload.item.name or payload.item)
				or (type(payload.recipe) == 'table' and payload.recipe.name or payload.recipe)
				or (type(payload.fromSlot) == 'table' and payload.fromSlot.name or nil)
		end

		exports['es_extended']:EmitLoopServerLog('INVENTORY', {
			action = action,
			message = ('ox_inventory %s'):format(action),
			playerSource = type(payload) == 'table' and payload.source or nil,
			allowed = allowed ~= false,
			fromInventory = type(payload) == 'table' and payload.fromInventory or nil,
			toInventory = type(payload) == 'table' and payload.toInventory or nil,
			inventoryId = type(payload) == 'table' and payload.inventoryId or nil,
			inventoryType = type(payload) == 'table' and (payload.inventoryType or payload.fromType) or nil,
			shopType = type(payload) == 'table' and payload.shopType or nil,
			shopId = type(payload) == 'table' and payload.shopId or nil,
			benchId = type(payload) == 'table' and payload.benchId or nil,
			itemName = itemName and tostring(itemName) or nil,
			count = type(payload) == 'table' and (payload.count or payload.quantity) or nil,
			price = type(payload) == 'table' and payload.price or nil,
			totalPrice = type(payload) == 'table' and payload.totalPrice or nil,
			currency = type(payload) == 'table' and payload.currency or nil,
			dropId = type(payload) == 'table' and payload.dropId or nil,
			slot = type(payload) == 'table' and payload.slot or nil,
			toSlot = type(payload) == 'table' and payload.toSlot or nil,
		})
	end)
end

local function itemFilter(filter, item, secondItem)
	local itemName = type(item) == 'table' and item.name or item

	if not itemName or not filter[itemName] then
		if type(secondItem) ~= 'table' or not filter[secondItem.name] then
			return false
		end
	end

	return true
end

local function inventoryFilter(filter, inventory, secondInventory)
	for i = 1, #filter do
		local pattern = filter[i]

		if inventory:match(pattern) or (secondInventory and secondInventory:match(pattern)) then
			return true
		end
	end

	return false
end

local function typeFilter(filter, type)
	return filter[type] or false
end

local function TriggerEventHooks(event, payload)
    local hooks = eventHooks[event]

    if hooks then
		local fromInventory = payload.fromInventory and tostring(payload.fromInventory) or payload.inventoryId and tostring(payload.inventoryId) or payload.shopType and tostring(payload.shopType)
		local toInventory = payload.toInventory and tostring(payload.toInventory)

        for i = 1, #hooks do
			local hook = hooks[i]

			if hook.itemFilter and not itemFilter(hook.itemFilter, payload.fromSlot or payload.item or payload.itemName or payload.recipe, payload.toSlot) then
				goto skipLoop
			end

			if hook.inventoryFilter and not inventoryFilter(hook.inventoryFilter, fromInventory, toInventory) then
				goto skipLoop
			end

			if hook.typeFilter and not typeFilter(hook.typeFilter, payload.inventoryType or payload.shopType or payload.fromType) then
				goto skipLoop
			end

			local start = microtime()
            local _, response = pcall(hooks[i], payload)
			local executionTime = microtime() - start

			if event == 'createItem' then
				if type(response) == 'table' then
					payload.metadata = response
				end
			elseif response == false then
				emitLoopInventoryLog(event, payload, false)
                return false
            end

			::skipLoop::
        end
    end

	if event == 'createItem' then
		emitLoopInventoryLog(event, payload, true)
		return payload.metadata
	end

	emitLoopInventoryLog(event, payload, true)

    return true
end

local hookId = 0

exports('registerHook', function(event, cb, options)
    if not eventHooks[event] then
        eventHooks[event] = {}
    end

	local mt = getmetatable(cb)
	mt.__index = nil
	mt.__newindex = nil
   	cb.resource = GetInvokingResource()
	hookId += 1
	cb.hookId = hookId

	if options then
		for k, v in pairs(options) do
			cb[k] = v
		end
	end

    eventHooks[event][#eventHooks[event] + 1] = cb
	return hookId
end)

local function removeResourceHooks(resource, id)
    for _, hooks in pairs(eventHooks) do
        for i = #hooks, 1, -1 do
			local hook = hooks[i]

            if hook.resource == resource and (not id or hook.hookId == id) then
                table.remove(hooks, i)
            end
        end
    end
end

AddEventHandler('onResourceStop', removeResourceHooks)

exports('removeHooks', function(id)
	removeResourceHooks(GetInvokingResource() or cache.resource, id)
end)

return TriggerEventHooks
