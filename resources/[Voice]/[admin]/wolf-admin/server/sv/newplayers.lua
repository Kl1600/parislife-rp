-- =====================================================================
--  ParislifeRP : 🆕 devant le nom des nouveaux joueurs (moins de 3 h de jeu)
--  Le temps de jeu est celui affiché dans le menu wolf-admin (WaveShield, en minutes).
--  La liste est envoyée aux membres du staff connectés (étiquettes au-dessus des têtes).
-- =====================================================================
local NEW_PLAYER_HOURS = 3
local NEW_PLAYER_MINUTES = NEW_PLAYER_HOURS * 60
local REFRESH_EVERY = 60 * 1000 -- 1 minute

local newList = {}

-- même temps de jeu que le menu wolf-admin (« Temps : … ») : statebag WaveShield « WS:playTime » (minutes)
local function playTime(src)
    local ok, pt = pcall(function() return Player(src).state['WS:playTime'] end)
    if ok and tonumber(pt) then return tonumber(pt) end
    return nil -- inconnu : pas de 🆕
end

local function buildList()
    local list = {}
    for _, p in ipairs(GetPlayers()) do
        local src = tonumber(p)
        local pt = playTime(src)
        -- temps de jeu inconnu : pas de 🆕 (on n'affiche que ce qui est sûr)
        if pt and pt < NEW_PLAYER_MINUTES then list[src] = true end
    end
    return list
end

local function sendTo(target)
    -- les clés numériques ne passent pas bien en JSON : on envoie une liste d'ID
    local ids = {}
    for src in pairs(newList) do ids[#ids + 1] = src end
    TriggerClientEvent("wolfadmin:newplayers", target, ids)
end

CreateThread(function()
    Wait(5000)
    while true do
        newList = buildList()
        for staffSrc in pairs(staffOnline or {}) do sendTo(staffSrc) end
        Wait(REFRESH_EVERY)
    end
end)

-- un membre du staff qui vient d'arriver demande la liste tout de suite
RegisterNetEvent("wolfadmin:newplayers:request", function()
    local src = source
    if staffOnline and staffOnline[src] then sendTo(src) end
end)
