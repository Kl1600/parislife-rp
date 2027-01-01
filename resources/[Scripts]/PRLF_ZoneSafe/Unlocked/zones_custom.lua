-- ParislifeRP : ajoute les zones safe créées en jeu avec /zonesafe (ressource PRLF_ZoneTools).
-- Les zones sont en base ; PRLF_ZoneTools les partage via GlobalState.prlfZoneSafe.
-- Chaque zone reprend les réglages de la zone « parkingcentre » (armes désactivées, affichage zone safe).
local list = GlobalState and GlobalState.prlfZoneSafe
if type(list) ~= 'table' or #list == 0 then return end
if type(Config) ~= 'table' or type(Config.PolyZone) ~= 'table' or type(Config.ZoneProperty) ~= 'table' then return end

local template = Config.ZoneProperty['parkingcentre'] or {
    PauseFood = false, PauseWater = false, ReduceStress = false,
    EnableSafeZoneUI = true, EnableAFKZoneUI = false, GodMode = false,
    DisableWeapon = true, Speedlimit = false, StressRelief = 0.5, SpeedlimitValue = 30,
    WhitelistJobs = { 'ambulance', 'police', 'gn', 'municipale', 'pompier' },
    WhitelisedWeapons = {},
}

for _, z in ipairs(list) do
    if type(z.points) == 'table' and #z.points >= 3 and z.id then
        local key = 'prlf_zonesafe_' .. z.id
        local coords = {}
        for i, p in ipairs(z.points) do coords[i] = vector2(p.x + 0.0, p.y + 0.0) end
        Config.ZoneProperty[key] = template
        Config.PolyZone[key] = {
            Debug = false,
            Zones = { { Coords = coords, minZ = z.minZ + 0.0, maxZ = z.maxZ + 0.0 } },
        }
    end
end
