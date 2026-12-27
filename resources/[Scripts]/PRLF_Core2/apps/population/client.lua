local _ENV = PRLF2_Env('population') -- PRLF_Core2 : environnement isolé (prlf_population)
-- =====================================================================
--  ParislifeRP : circulation des véhicules PNJ et piétons PNJ (sans voitures garées)
--  Règle tout ici (0.0 = aucun, 1.0 = densité normale de GTA).
-- =====================================================================
local Config = {
    VehicleDensity = 0.2,   -- voitures PNJ qui roulent (circulation)
    RandomVehicles = 0.2,   -- véhicules qui apparaissent au hasard sur les routes
    ParkedVehicles = 0.0,   -- voitures PNJ garées le long des rues : aucune
    PedDensity     = 0.4,   -- piétons PNJ qui marchent dans les rues
    ScenarioPeds   = 0.3,   -- PNJ « décor » (assis sur les bancs, au travail...)

    NoPolice       = true,  -- pas de police PNJ, ni dispatch, ni niveau de recherche
    NoGarbageTruck = true,  -- pas de camions-poubelles PNJ
    NoRandomBoats  = true,  -- pas de bateaux PNJ
    NoRandomTrains = false, -- true = pas de trains PNJ

    LockNpcVehicles = true, -- véhicules PNJ verrouillés (il faut les crocheter pour les voler)
}

-- Les PNJ (conducteurs de gangs, police, secours...) ne sont pas hostiles aux joueurs
-- (repris de l'ancien module « npc » de PRLF_discordRPC)
local FRIENDLY_GROUPS = {
    "AMBIENT_GANG_LOST", "AMBIENT_GANG_SALVA", "AMBIENT_GANG_HILLBILLY", "AMBIENT_GANG_BALLAS",
    "AMBIENT_GANG_MEXICAN", "AMBIENT_GANG_FAMILY", "AMBIENT_GANG_MARABUNTE",
    "GANG_1", "GANG_2", "GANG_9", "GANG_10", "FIREMAN", "MEDIC", "COP",
}

CreateThread(function()
    local playerGroup = GetHashKey('PLAYER')
    for _, group in ipairs(FRIENDLY_GROUPS) do
        SetRelationshipBetweenGroups(1, GetHashKey(group), playerGroup)
        SetRelationshipBetweenGroups(1, playerGroup, GetHashKey(group))
    end

    if Config.NoPolice then
        for i = 1, 32 do EnableDispatchService(i, false) end
        SetMaxWantedLevel(0)
    end
    -- pas de voitures garées : on coupe aussi les « générateurs » de véhicules garés de la carte
    if Config.ParkedVehicles <= 0.0 then
        SetAllLowPriorityVehicleGeneratorsActive(false)
    end
    SetGarbageTrucks(not Config.NoGarbageTruck)
    SetRandomBoats(not Config.NoRandomBoats)
    SetRandomTrains(not Config.NoRandomTrains)

    while true do
        -- à refaire à chaque image : GTA remet sa densité par défaut sinon
        SetVehicleDensityMultiplierThisFrame(Config.VehicleDensity)
        SetRandomVehicleDensityMultiplierThisFrame(Config.RandomVehicles)
        SetParkedVehicleDensityMultiplierThisFrame(Config.ParkedVehicles)
        SetPedDensityMultiplierThisFrame(Config.PedDensity)
        SetScenarioPedDensityMultiplierThisFrame(Config.ScenarioPeds, Config.ScenarioPeds)

        if Config.NoPolice then
            SetCreateRandomCops(false)
            SetCreateRandomCopsNotOnScenarios(false)
            SetCreateRandomCopsOnScenarios(false)
            local playerId = PlayerId()
            if GetPlayerWantedLevel(playerId) > 0 then
                ClearPlayerWantedLevel(playerId)
            end
        end
        Wait(0)
    end
end)

-- =====================================================================
--  Véhicules PNJ verrouillés
--  Seuls les véhicules de la circulation (population « aléatoire » de GTA) sont concernés :
--  les véhicules des joueurs, du concessionnaire, des garages et des métiers ne sont jamais touchés.
--  Chaque véhicule n'est verrouillé qu'UNE fois : s'il est crocheté ensuite (lockpick),
--  il reste ouvert.
-- =====================================================================
local RANDOM_POPULATION = { [1] = true, [2] = true, [3] = true, [4] = true, [5] = true }
local handled = {}

CreateThread(function()
    if not Config.LockNpcVehicles then return end
    while true do
        local seen = {}
        for _, veh in ipairs(GetGamePool('CVehicle')) do
            seen[veh] = true
            if not handled[veh]
                and RANDOM_POPULATION[GetEntityPopulationType(veh)]
                and NetworkHasControlOfEntity(veh) then -- seul le « propriétaire » réseau verrouille (synchronisé pour tous)
                handled[veh] = true
                SetVehicleDoorsLocked(veh, 2)
            end
        end
        -- oubli des véhicules disparus
        for veh in pairs(handled) do
            if not seen[veh] then handled[veh] = nil end
        end
        Wait(1000)
    end
end)

PRLF2_Done('population') -- PRLF_Core2 : fichier chargé jusqu'au bout
