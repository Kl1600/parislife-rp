-- =====================================================================
--  LGCOUGAR : 1 s max après le tir, nuage central + 2 à 3 cartouches éjectées
--  (soit 3 à 4 nuages au total), envoyés à tous les joueurs
-- =====================================================================

local GAS_DURATION = 60000              -- ms de fumée par nuage (1 minute)
local CLOUDS_MIN, CLOUDS_MAX = 3, 4     -- nombre total de nuages (central compris)
local SPREAD_MIN, SPREAD_MAX = 3.0, 6.0 -- distance des cartouches autour de l'impact (m)
local COOLDOWN = 1000                   -- ms mini entre deux grenades d'un même joueur (anti-spam)
local MAX_DIST = 200.0                  -- distance max tireur / impact (anti-triche)

local lastBurst = {}

RegisterNetEvent('laxi_lgcougar:burst', function(x, y, z)
    local src = source
    x, y, z = tonumber(x), tonumber(y), tonumber(z)
    if not x or not y or not z then return end

    local now = GetGameTimer()
    if lastBurst[src] and (now - lastBurst[src]) < COOLDOWN then return end
    lastBurst[src] = now

    local ped = GetPlayerPed(src)
    if not ped or ped == 0 then return end
    if #(GetEntityCoords(ped) - vector3(x, y, z)) > MAX_DIST then return end

    -- nuage central
    TriggerClientEvent('laxi_lgcougar:cloud', -1, x, y, z, GAS_DURATION, 0)

    -- cartouches éjectées, réparties autour, l'une après l'autre
    local extra = math.random(CLOUDS_MIN, CLOUDS_MAX) - 1
    local base = math.random() * 2.0 * math.pi
    local delay = 0
    for i = 1, extra do
        local angle = base + (i - 1) * (2.0 * math.pi / extra) + (math.random() - 0.5) * 0.8
        local dist = SPREAD_MIN + math.random() * (SPREAD_MAX - SPREAD_MIN)
        delay = delay + math.random(120, 250) -- toutes les cartouches éclatent en moins d'1 s
        TriggerClientEvent('laxi_lgcougar:cloud', -1,
            x + math.cos(angle) * dist, y + math.sin(angle) * dist, z, GAS_DURATION, delay)
    end
end)

-- ---------------------------------------------------------------------
--  Toux entendue par les joueurs proches (volume selon la distance)
-- ---------------------------------------------------------------------
local COUGH_RANGE = 15.0      -- m : distance à laquelle on entend tousser
local COUGH_COOLDOWN = 1500   -- ms mini entre deux toux d'un même joueur (anti-spam)
local lastCough = {}

RegisterNetEvent('laxi_lgcougar:cough', function()
    local src = source
    local now = GetGameTimer()
    if lastCough[src] and (now - lastCough[src]) < COUGH_COOLDOWN then return end
    lastCough[src] = now

    local ped = GetPlayerPed(src)
    if not ped or ped == 0 then return end
    local pos = GetEntityCoords(ped)

    for _, id in ipairs(GetPlayers()) do
        local target = tonumber(id)
        if target ~= src then
            local tped = GetPlayerPed(target)
            if tped and tped ~= 0 and #(GetEntityCoords(tped) - pos) <= COUGH_RANGE then
                TriggerClientEvent('laxi_lgcougar:hearCough', target, pos.x, pos.y, pos.z)
            end
        end
    end
end)

AddEventHandler('playerDropped', function()
    lastBurst[source] = nil
    lastCough[source] = nil
end)
