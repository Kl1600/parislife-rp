local _ENV = PRLF2_Env('mortier') -- PRLF_Core2 : environnement isolé (mortier)
-- ═══════════════════ By Sscript ═══════════════════
-- By Sscript
local ESX = exports['es_extended']:getSharedObject()

local ammoBySource = {}

-- By Sscript
local function getProfile(name)
    for _, p in ipairs(Config.Weapons) do
        if p.name == name then return p end
    end
    return Config.Weapons[1]
end

-- By Sscript
local defaultWeapon = Config.Weapons[1].name

-- By Sscript
local function getAmmo(src, weapon)
    ammoBySource[src] = ammoBySource[src] or {}
    if ammoBySource[src][weapon] == nil then
        ammoBySource[src][weapon] = getProfile(weapon).maxShots
    end
    return ammoBySource[src][weapon]
end

-- By Sscript
-- ParislifeRP : l'événement « mortier:giveWeaponOx » (arme gratuite pour tout le monde) est supprimé.

-- By Sscript
RegisterNetEvent('mortier:requestAmmo', function(weapon)
    local src = source
    weapon = weapon or defaultWeapon
    TriggerClientEvent('mortier:activate', src, getAmmo(src, weapon))
end)

-- By Sscript
RegisterNetEvent('mortier:hitPlayer', function(targetId, dmg)
    local src = source
    if not targetId then return end
    -- ParislifeRP : seul un joueur qui utilise un mortier peut toucher quelqu'un,
    -- et seulement à portée (sinon un tricheur faisait tomber n'importe qui)
    if not IsUsingMortar(src) then return end
    targetId = tonumber(targetId)
    if not targetId or GetPlayerPed(targetId) == 0 then return end
    if #(GetEntityCoords(GetPlayerPed(src)) - GetEntityCoords(GetPlayerPed(targetId))) > 500.0 then return end

    dmg = tonumber(dmg) or Config.HitPed.damage
    if dmg < 0 then dmg = 0 end
    if dmg > Config.HitPed.damage then dmg = Config.HitPed.damage end
    TriggerClientEvent('mortier:takeHit', targetId,
        math.floor(dmg), Config.HitPed.ragdollTime, Config.HitPed.canKill)
end)

-- By Sscript
RegisterNetEvent('mortier:requestFire', function(weapon)
    local src = source
    local xPlayer = ESX.GetPlayerFromId(src)
    if not xPlayer then return end
    weapon = weapon or defaultWeapon
    local prof = getProfile(weapon)

    -- ParislifeRP : le joueur doit vraiment avoir ce mortier dans son inventaire
    if not HasMortarItem(src, weapon) then
        TriggerClientEvent('mortier:onEmpty', src)
        return
    end

    local ammo = getAmmo(src, weapon)
    if ammo <= 0 then
        TriggerClientEvent('mortier:onEmpty', src)
        return
    end

    ammo = ammo - 1
    ammoBySource[src][weapon] = ammo
    TriggerClientEvent('mortier:setAmmo', src, ammo)

    if ammo <= 0 then
        if (prof.onEmpty or 'remove') == 'remove' then
            local weaponItem = string.upper(weapon)
            if GetResourceState('ox_inventory') == 'started' then
                exports.ox_inventory:RemoveItem(src, weaponItem, 1)
            else
                xPlayer.removeInventoryItem(weaponItem, 1)
            end
            ammoBySource[src][weapon] = nil
        end
        TriggerClientEvent('mortier:onEmpty', src)
    end
end)

-- By Sscript
local activePlayers = {}

-- ParislifeRP : vérifications anti-triche
function IsUsingMortar(src)
    return activePlayers[src] ~= nil
end

function HasMortarItem(src, weapon)
    local item = string.upper(weapon or defaultWeapon)
    if GetResourceState('ox_inventory') == 'started' then
        return (exports.ox_inventory:Search(src, 'count', item) or 0) > 0
    end
    local xPlayer = ESX.GetPlayerFromId(src)
    local it = xPlayer and xPlayer.getInventoryItem(item)
    return it and it.count and it.count > 0
end

-- By Sscript
RegisterNetEvent('mortier:setActive', function(profName, state)
    local src = source
    -- ParislifeRP : impossible de s'activer sans avoir le mortier dans l'inventaire
    if state and not HasMortarItem(src, profName) then return end
    if state then
        activePlayers[src] = profName
        TriggerClientEvent('mortier:remoteActive', -1, src, profName, true)
    else
        activePlayers[src] = nil
        TriggerClientEvent('mortier:remoteActive', -1, src, profName, false)
    end
end)

-- By Sscript
RegisterNetEvent('mortier:syncRequest', function()
    local src = source
    for other, prof in pairs(activePlayers) do
        if other ~= src then
            TriggerClientEvent('mortier:remoteActive', src, other, prof, true)
        end
    end
end)

-- By Sscript
RegisterNetEvent('mortier:shot', function(ox, oy, oz, dx, dy, dz, sp, g, mf, isBarrage)
    if not IsUsingMortar(source) then return end
    local src = source
    TriggerClientEvent('mortier:remoteShot', -1, src, ox, oy, oz, dx, dy, dz, sp, g, mf, isBarrage)
end)

-- By Sscript
RegisterNetEvent('mortier:barrageSound', function(state, coords)
    if state and not IsUsingMortar(source) then return end
    local src = source
    local x, y, z
    if coords then x, y, z = coords.x, coords.y, coords.z end
    TriggerClientEvent('mortier:remoteBarrageSound', -1, src, state, x, y, z)
end)

-- By Sscript
AddEventHandler('playerDropped', function()
    local src = source
    ammoBySource[src] = nil
    if activePlayers[src] then
        activePlayers[src] = nil
        TriggerClientEvent('mortier:remoteActive', -1, src, nil, false)
    end
end)
-- ═══════════════════ By Sscript ═══════════════════

PRLF2_Done('mortier') -- PRLF_Core2 : fichier chargé jusqu'au bout
