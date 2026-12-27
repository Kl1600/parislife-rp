Core.RegisterModule("players", "client")

function PlayerManager.getAroundPlayers()
    local ped = PlayerPedId()
    local plyCoords = GetEntityCoords(ped)
    local data = {}

    local players = GetActivePlayers()
    for i = 1, #players do
        local player = players[i]
        local targetPed = GetPlayerPed(player)
        local targetCoords = GetEntityCoords(targetPed)
        if #(targetCoords - plyCoords) < 20.0 then
            table.insert(data, GetPlayerServerId(player))
        end
    end
    return data
end

function PlayerManager.getClosePlayers(radius)
	local players = GetActivePlayers()
	local closestDistance, closestPlayer = -1, -1
	local playerPed = PlayerPedId()
	local playerCoords = GetEntityCoords(playerPed)

	for _, playerId in ipairs(players) do
		local targetPed = GetPlayerPed(playerId)
		if targetPed ~= playerPed then
			local distance = #(GetEntityCoords(targetPed) - playerCoords)
			if closestDistance == -1 or distance < closestDistance then
				closestPlayer = playerId
				closestDistance = distance
			end
		end
	end

	if closestDistance ~= -1 and closestDistance <= radius then
		return closestPlayer
	end
	return nil
end