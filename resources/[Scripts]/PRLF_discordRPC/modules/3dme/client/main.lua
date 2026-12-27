Core.RegisterModule("3dme", "client")

local active3D = {}

---@param x number
---@param y number
---@param z number
---@param text string
local function DrawText3D(x, y, z, text)
    local onScreen, _x, _y = World3dToScreen2d(x, y, z)
    if not onScreen then return end
    local camCoords = GetGameplayCamCoord()
    local dist = #(camCoords - vector3(x, y, z))
    if dist > 20.0 then return end

    local scale = (1.0 / math.max(dist, 0.01)) * 2.0
    local fov = (1.0 / GetGameplayCamFov()) * 100.0
    scale = scale * fov

    SetTextFont(7)
    SetTextScale(0.0 * scale, 0.55 * scale)
    SetTextProportional(1)
    SetTextColour(255, 255, 255, 255)
    SetTextCentre(true)

    SetTextEdge(2, 0, 0, 0, 255)
    SetTextOutline()
    SetTextEntry("STRING")
    AddTextComponentString(text)
    DrawText(_x, _y)
end

---@param playerId number
---@param text string
local function taskDisplay3D(playerId, text)
    if not playerId or not text or text == "" then return end
    if active3D[playerId] then return end
    active3D[playerId] = true
    CreateThread(function()
        local endAt = GetGameTimer() + 7000
        while GetGameTimer() < endAt do
            local player = GetPlayerPed(playerId)
            if not DoesEntityExist(player) then break end
            local playerCoords = GetEntityCoords(player)
            DrawText3D(playerCoords.x, playerCoords.y, playerCoords.z + 1.0, text)
            Wait(0)
        end
        active3D[playerId] = nil
    end)
end

RegisterNetEvent("parislife.display3dme", function(text, source)
    if not text or text == "" then return end
    local playerId = GetPlayerFromServerId(source)
    if playerId == -1 then return end
    taskDisplay3D(playerId, text)
end)

RegisterCommand("me", function(_, args)
    if #args == 0 then return end
    
    if isRateLimited("3dmeLimit", 5000) then
        ESX.ShowNotification("~r~Veuillez patienter avant de faire un autre /me")
        return
    end
    
    if GetResourceState('wasabi_ambulance') == 'started' and exports["wasabi_ambulance"]:isDead() then 
        ESX.ShowNotification("~r~Vous devez être en vie pour effectuer un /me")
        return
    end
    
    local text = "* " .. table.concat(args, " ") .. " *"
    
    local players = lib.getNearbyPlayers(GetEntityCoords(cache.ped), 15, true)
    local playerIds = {}
    for i=1, #players do
        playerIds[#playerIds+1] = GetPlayerServerId(players[i].id)
    end
    
    TriggerServerEvent("parislife.request3dme", playerIds, text)
end)
