local ESX = exports['es_extended']:getSharedObject()

-- Cache serveur (évite xPlayer.set/get qui peut coûter cher selon ton ESX)
local PlayerStatus = {}

---@param src number
---@param xPlayer table
AddEventHandler('esx:playerLoaded', function(src, xPlayer)
	if not xPlayer then return end

	local identifier = xPlayer.getIdentifier()
	local statusJson = MySQL.scalar.await(
		'SELECT `status` FROM `users` WHERE `identifier` = ? LIMIT 1',
		{ identifier }
	)

	local status = statusJson and json.decode(statusJson) or {}
	if type(status) ~= 'table' then status = {} end

	PlayerStatus[src] = status

	-- On envoie au joueur uniquement (ciblé)
	TriggerClientEvent('esx_status:load', src, status)
end)

---@param src number
---@param reason string
AddEventHandler('esx:playerDropped', function(src, reason)
	local xPlayer = ESX.GetPlayerFromId(src)

	-- On sauvegarde même si xPlayer n’existe plus (au pire status vide)
	local identifier = xPlayer and xPlayer.getIdentifier() or nil
	local status = PlayerStatus[src] or {}

	PlayerStatus[src] = nil

	if not identifier then return end

	MySQL.update(
		'UPDATE users SET status = ? WHERE identifier = ?',
		{ json.encode(status), identifier }
	)
end)

---@param src number
---@param statusName string
---@param cb function|table
AddEventHandler('esx_status:getStatus', function(src, statusName, cb)
	local status = PlayerStatus[src]
	if not status then return end

	for i = 1, #status do
		if status[i].name == statusName then
			return cb(status[i])
		end
	end
end)

---@param status table
RegisterNetEvent('esx_status:update', function(status)
	local src = source
	if type(status) ~= 'table' then return end

	-- Stockage en cache serveur (léger)
	PlayerStatus[src] = status
end)

-- (Optionnel) si tu veux être safe en cas de restart de resource
AddEventHandler('onResourceStop', function(res)
	if res == GetCurrentResourceName() then
		PlayerStatus = {}
	end
end)
