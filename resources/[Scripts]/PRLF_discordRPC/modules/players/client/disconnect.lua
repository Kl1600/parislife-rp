local CONFIG = {
    DRAW_DISTANCE = 10.0,
    CACHE_TTL = 60 * 1000,
    TICK_NEAR = 1,
    TICK_FAR = 1500,
    TEXT_OFFSET_Y = 0.10,
}

local cachedPlayers = {}
local function applyTextStyle(scale, font, r, g, b, a)
    SetTextScale(scale, scale)
    SetTextFont(font)
    SetTextProportional(1)
    SetTextColour(r, g, b, a)
    SetTextDropshadow(0, 0, 0, 0, 255)
    SetTextEdge(2, 0, 0, 0, 150)
    SetTextDropShadow()
    SetTextOutline()
    SetTextCentre(1)
end

local function drawText3D(x, y, z, text, scale, r, g, b, a)
    local onScreen, sx, sy = World3dToScreen2d(x, y, z)
    if not onScreen then return end

    applyTextStyle(scale, 6, r, g, b, a)
    SetTextEntry("STRING")
    AddTextComponentString(text)
    DrawText(sx, sy)
end


local function renderDisconnectedPlayer(id, info)
    local x, y, z = info.pos.x, info.pos.y, info.pos.z

    drawText3D(x, y, z + CONFIG.TEXT_OFFSET_Y, "Un joueur a quitté la ville", 0.45, 255, 255, 255, 255)
    drawText3D(x, y, z, string.format("~s~[~b~%s~s~] %s\nRaison: %s", id, info.name, info.res), 0.40, 255, 255, 255, 255)
end


RegisterNetEvent("utils:playerDisconnect")
AddEventHandler("utils:playerDisconnect", function(player, info)
    cachedPlayers[player] = info

    Citizen.SetTimeout(CONFIG.CACHE_TTL, function()
        cachedPlayers[player] = nil
    end)
end)

Citizen.CreateThread(function()
    while true do
        local pCoords = GetEntityCoords(PlayerPedId())
        local isNear  = false

        for id, info in pairs(cachedPlayers) do
            if #(info.pos - pCoords) < CONFIG.DRAW_DISTANCE then
                isNear = true
                renderDisconnectedPlayer(id, info)
            end
        end

        Wait(isNear and CONFIG.TICK_NEAR or CONFIG.TICK_FAR)
    end
end)