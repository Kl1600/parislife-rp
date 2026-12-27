local ESX = exports.es_extended:getSharedObject()
local hashToModel = {}

local function resolveModel(hash)
    hash = tonumber(hash)
    if not hash then return 'INCONNU' end
    return hashToModel[hash] or ('hash:%d'):format(hash)
end

local otherVehicle = {
    { model = 'tol22m5', coins = 1000, speed = 310, seat = 2, img = 'vehicles/tol22m5', label = '⭐Ubermacht Anzorus X' },
    { model = 'tolbmwm4csl', coins = 1000, speed = 310, seat = 2, img = 'vehicles/tolbmwm4csl', label = '⭐Ubermacht Anzorus 1' },
    { model = 'tolthorm4', coins = 1000, speed = 310, seat = 2, img = 'vehicles/tolthorm4', label = '⭐Ubermacht Anzorus 2' },
    { model = 'tolm2f22', coins = 1000, speed = 300, seat = 2, img = 'vehicles/tolm2f22', label = '⭐Ubermacht Cypher T3' },
    { model = 'tolt2tt', coins = 1000, speed = 300, seat = 2, img = 'vehicles/tolt2tt', label = '⭐Ubermacht Cypher T2' },
    { model = 'toli8ks', coins = 1000, speed = 300, seat = 2, img = 'vehicles/toli8ks', label = '⭐Ubermacht Cypher T1' },
    { model = 'tolsent5', coins = 1000, speed = 310, seat = 4, img = 'vehicles/tolsent5', label = '⭐Ubermacht TTS' },
    { model = 'gstsph1b', coins = 1000, speed = 290, seat = 4, img = 'vehicles/gstsph1b', label = '🔥Ubermacht Seraph SUV' },
    { model = 'gstsph1', coins = 1000, speed = 290, seat = 2, img = 'vehicles/gstsph1', label = '🔥Ubermacht Seraph Sedan' },
    { model = 'gbsentinelgts', coins = 1000, speed = 290, seat = 2, img = 'vehicles/gbsentinelgts', label = '🔥Ubermacht Sport X' },
    { model = 'tolmi8lb', coins = 1000, speed = 290, seat = 2, img = 'vehicles/tolmi8lb', label = '🔥Ubermacht Elec' },
    { model = 'tolurus23', coins = 1000, speed = 290, seat = 4, img = 'vehicles/tolurus23', label = '🔥Toros X' },
    { model = 'gbschwartzers', coins = 1000, speed = 290, seat = 4, img = 'vehicles/gbschwartzers', label = '🔥Benefactor Sport X' },
    { model = 'tolrs6', coins = 1000, speed = 290, seat = 4, img = 'vehicles/tolrs6', label = '🔥Benefactor Sport Z' },
    { model = 'tolg6322', coins = 1000, speed = 290, seat = 4, img = 'vehicles/tolg6322', label = '🔥Benefactor 4X4' },
    { model = 'gbschlagensp', coins = 500, speed = 260, seat = 2, img = 'vehicles/gbschlagensp', label = 'Benefactor 1' },
    { model = 'gbschrauber', coins = 500, speed = 240, seat = 2, img = 'vehicles/gbschrauber', label = 'Benefactor 2' },
    { model = 'gbsolace', coins = 500, speed = 260, seat = 2, img = 'vehicles/gbsolace', label = 'Benefactor 3' },
    { model = 'gbsolacev', coins = 500, speed = 260, seat = 2, img = 'vehicles/gbsolacev', label = 'Benefactor 4' },
    { model = 'gbargento7f', coins = 1000, speed = 290, seat = 4, img = 'vehicles/gbargento7f', label = '🔥Obey Sport X' },
    { model = 'gbtenfr', coins = 700, speed = 280, seat = 4, img = 'vehicles/gbtenfr', label = 'Obey 1' },
    { model = 'gbclubxr', coins = 500, speed = 260, seat = 2, img = 'vehicles/gbclubxr', label = 'BF 1' },
    { model = 'gbirisz', coins = 500, speed = 260, seat = 2, img = 'vehicles/gbirisz', label = 'BF 2' },
    { model = 'tololf7', coins = 1000, speed = 260, seat = 2, img = 'vehicles/tololf7', label = 'BF 3' },
    { model = 'gbstarlight', coins = 500, speed = 260, seat = 2, img = 'vehicles/gbstarlight', label = 'BF Starlight ZT' },
    { model = 'tolrover', coins = 500, speed = 260, seat = 2, img = 'vehicles/tolrover', label = 'Galivanter 1' },
    { model = 'gb811s2', coins = 500, speed = 260, seat = 2, img = 'vehicles/gb811s2', label = 'Pfister 1' },
    { model = 'gbbanshees', coins = 500, speed = 260, seat = 2, img = 'vehicles/gbbanshees', label = 'Pfister 2' },
    { model = 'gbcomets1t', coins = 500, speed = 260, seat = 2, img = 'vehicles/gbcomets1t', label = 'Pfister 3' },
    { model = 'gbcomets2r', coins = 1000, speed = 260, seat = 2, img = 'vehicles/gbcomets2r', label = 'Pfister 4 Sportif X' },
    { model = 'gbcomets2rc', coins = 500, speed = 260, seat = 2, img = 'vehicles/gbcomets2rc', label = 'Pfister 5' },
    { model = 'gbneonct', coins = 500, speed = 260, seat = 2, img = 'vehicles/gbneonct', label = 'Pfister 6' },
    { model = 'gbeon', coins = 500, speed = 260, seat = 2, img = 'vehicles/gbeon', label = 'Eon Elec 1' },
    { model = 'gbissimetro', coins = 500, speed = 260, seat = 2, img = 'vehicles/gbissimetro', label = 'Issi 1' },
    { model = 'issi2', coins = 500, speed = 100, seat = 2, img = 'vehicles/issi2', label = 'Issi 2' },
    { model = 'gbesperta', coins = 500, speed = 210, seat = 4, img = 'vehicles/gbesperta', label = 'Kurdov 1' },
    { model = 'gblod4', coins = 1000, speed = 280, seat = 4, img = 'vehicles/gblod4', label = '🔥Kurdov 2 X' },
    { model = 'gbmojave', coins = 500, speed = 220, seat = 4, img = 'vehicles/gbmojave', label = 'Kurdov 3' },
    { model = 'gbsidewinder', coins = 500, speed = 220, seat = 4, img = 'vehicles/gbsidewinder', label = 'Kurdov 4' },
    { model = 'gbdominatorgsx', coins = 500, speed = 280, seat = 4, img = 'vehicles/gbdominatorgsx', label = 'Dominator STX Sport X' },
    { model = 'gbemerussb1', coins = 500, speed = 280, seat = 2, img = 'vehicles/gbemerussb1', label = 'Emereus 1' },
    { model = 'gbharmann', coins = 500, speed = 280, seat = 4, img = 'vehicles/gbharmann', label = 'Harman 1' },
    { model = 'gbmilano', coins = 500, speed = 280, seat = 2, img = 'vehicles/gbmilano', label = 'Grotti 1' },
    { model = 'gbprospero', coins = 700, speed = 280, seat = 2, img = 'vehicles/gbprospero', label = 'Grotti 2' },
    { model = 'gbronin', coins = 500, speed = 280, seat = 2, img = 'vehicles/gbronin', label = 'Grotti 3' },
    { model = 'gbtr3s', coins = 1000, speed = 290, seat = 2, img = 'vehicles/gbtr3s', label = '🔥Grotti 4' },
    { model = 'gbmogulrs', coins = 500, speed = 260, seat = 2, img = 'vehicles/gbmogulrs', label = 'Karin 1' },
    { model = 'gbnexusrr', coins = 500, speed = 260, seat = 2, img = 'vehicles/gbnexusrr', label = 'Enus 1' },
    { model = 'gbsapphire', coins = 700, speed = 260, seat = 2, img = 'vehicles/gbsapphire', label = 'Enus Lux 2' },
    { model = 'gbsultanrsx', coins = 500, speed = 260, seat = 2, img = 'vehicles/gbsultanrsx', label = 'Sultan RSX' },
    { model = 'maxdp', coins = 500, speed = 300, seat = 2, img = 'vehicles/maxdp', label = '🔥Max DP' },
    { model = 'bati', coins = 500, speed = 500, seat = 2, img = 'vehicles/bati', label = 'Bati 801' },
    { model = 'bati2', coins = 500, speed = 500, seat = 2, img = 'vehicles/bati2', label = 'Bati 801RR' },
    { model = 'sanchez', coins = 500, speed = 80, seat = 2, img = 'vehicles/sanchez', label = 'Sanchez' },
    { model = 'bf400', coins = 500, speed = 180, seat = 2, img = 'vehicles/bf400', label = 'BF400' },
    { model = 'manana', coins = 500, speed = 100, seat = 2, img = 'vehicles/manana', label = 'Manana' },
    { model = 'jester2', coins = 500, speed = 100, seat = 2, img = 'vehicles/jester2', label = 'Jester 2' },
    { model = 'feltzer2', coins = 500, speed = 100, seat = 2, img = 'vehicles/feltzer2', label = 'Feltzer 2' },
    { model = 'cheetah', coins = 500, speed = 100, seat = 2, img = 'vehicles/cheetah', label = 'Cheetah' },
    { model = 'blista', coins = 500, speed = 100, seat = 2, img = 'vehicles/blista', label = 'Blista' },
    { model = 'baller2', coins = 500, speed = 100, seat = 4, img = 'vehicles/baller2', label = 'Baller 2' },
    { model = 'adder', coins = 500, speed = 100, seat = 2, img = 'vehicles/adder', label = 'Adder' },
    { model = 'panto', coins = 300, speed = 100, seat = 2, img = 'vehicles/panto', label = 'Panto' },
}

local function loadHashDictionary(cb)
    MySQL.Async.fetchAll('SELECT model, name FROM vehicles', {}, function(results)
        hashToModel = {}
        if results then
            for _, v in ipairs(results) do
                local hash = GetHashKey(v.model)
                hashToModel[hash] = v.model
            end
            print(('[DETECT_SWAP] ✅ %d modèles chargés dans le dictionnaire.'):format(#results))
        end
    end)

    for k, v in pairs(otherVehicle) do
        local hash = GetHashKey(v.model)
        hashToModel[hash] = v.model
    end

    if cb then cb() end
end

RegisterCommand('detectswap', function(source, args, rawCommand)
    if source ~= 0 then
        local xPlayer = ESX.GetPlayerFromId(source)
        if not xPlayer or xPlayer.getGroup() ~= 'superadmin' then
            ConcessNotifyPlayer(source, '~r~Accès refusé. Réservé aux superadmins.')
            return
        end
    end

    print('')
    print('║   🔍 DÉTECTION DES VÉHICULES SWAPPÉS (Exploit Plaque)     ║')
    print('║   Chargement des modèles...                                 ║')

    loadHashDictionary(function()
        MySQL.Async.fetchAll([[
        SELECT
            vs.plate        AS plaque,
            vs.model        AS modele_vendu_nom,
            vs.client       AS nom_acheteur,
            vs.soldby       AS vendu_par,
            vs.date         AS date_achat,
            ov.owner        AS identifier,
            ov.vehicle      AS vehicle_json,
            ov.name         AS nom_vehicule,
            ov.type         AS type_vehicule,
            ov.stored       AS est_gare
        FROM vehicle_sold vs
        INNER JOIN owned_vehicles ov ON ov.plate = vs.plate
        ORDER BY vs.date DESC
    ]], {}, function(results)
            if not results or #results == 0 then
                print('║   ℹ️  Aucun véhicule vendu trouvé dans la base.           ║')
                return
            end

            local swapped = {}
            local ok_count = 0
            local error_count = 0

            for _, row in ipairs(results) do
                local vehicleData = nil
                if row.vehicle_json and row.vehicle_json ~= '' then
                    local success, decoded = pcall(json.decode, row.vehicle_json)
                    if success then
                        vehicleData = decoded
                    end
                end

                if vehicleData and vehicleData.model then
                    local expectedHash = GetHashKey(row.modele_vendu_nom)
                    local actualHash = vehicleData.model

                    actualHash = tonumber(actualHash)

                    if actualHash and expectedHash and actualHash ~= expectedHash then
                        table.insert(swapped, {
                            plaque            = row.plaque,
                            modele_vendu      = row.modele_vendu_nom,
                            hash_vendu        = expectedHash,
                            modele_actuel_nom = resolveModel(actualHash),
                            hash_actuel       = actualHash,
                            acheteur          = row.nom_acheteur,
                            identifier        = row.identifier,
                            vendeur           = row.vendu_par,
                            date_achat        = row.date_achat,
                            nom_vehicule      = row.nom_vehicule,
                            type_vehicule     = row.type_vehicule,
                            est_gare          = row.est_gare
                        })
                    else
                        ok_count = ok_count + 1
                    end
                else
                    error_count = error_count + 1
                end
            end

            if #swapped == 0 then
            else
                print(('║⚠️  %d VÉHICULE(S) SWAPPÉ(S) DÉTECTÉ(S) !               ║'):format(#swapped))

                local playerSwaps = {}

                for _, v in ipairs(swapped) do
                    if not playerSwaps[v.identifier] then
                        playerSwaps[v.identifier] = { nom = v.acheteur, count = 0, details = {} }
                    end
                    playerSwaps[v.identifier].count = playerSwaps[v.identifier].count + 1
                    table.insert(playerSwaps[v.identifier].details,
                        ('%s → %s (%s)'):format(v.modele_vendu, v.modele_actuel_nom, v.plaque))
                end

                local sorted = {}
                for id, data in pairs(playerSwaps) do
                    table.insert(sorted, { identifier = id, nom = data.nom, count = data.count, details = data.details })
                end
                table.sort(sorted, function(a, b) return a.count > b.count end)

                for i, v in ipairs(sorted) do
                    print(('║ [%d] %s (%s) — %d swap(s)'):format(i, v.nom, v.identifier, v.count))
                    for _, detail in ipairs(v.details) do
                        print(('║     → %s'):format(detail))
                    end
                    print('║──────────────────────────────────────────────────────────────║')
                end
            end

            if error_count > 0 then
                print(('║   ❓ %d véhicule(s) avec JSON invalide ou manquant.       ║'):format(error_count))
            end

            print('╚══════════════════════════════════════════════════════════════╝')
            print('')

            if source ~= 0 and #swapped > 0 then
                ConcessNotifyPlayer(source,
                    ('~r~⚠️ %d véhicule(s) swappé(s) détecté(s) ! Voir console F8.'):format(#swapped))
            elseif source ~= 0 then
                ConcessNotifyPlayer(source, '~g~✅ Aucun véhicule swappé détecté.')
            end
        end)

        MySQL.Async.fetchAll([[
        SELECT
            vs.plate    AS plaque,
            vs.model    AS modele_vendu,
            vs.client   AS acheteur,
            vs.soldby   AS vendeur,
            vs.date     AS date_vente
        FROM vehicle_sold vs
        LEFT JOIN owned_vehicles ov ON ov.plate = vs.plate
        WHERE ov.plate IS NULL
        ORDER BY vs.date DESC
    ]], {}, function(missing)
            if missing and #missing > 0 then
                print('')
                print('╔══════════════════════════════════════════════════════════════╗')
                print(('║   🔴 %d PLAQUE(S) VENDUE(S) DISPARUE(S) DE LA BDD        ║'):format(#missing))
                print('╠══════════════════════════════════════════════════════════════╣')

                for i, v in ipairs(missing) do
                    print(('║ [%d] Plaque: %s | Modèle: %s | Acheteur: %s | Date: %s'):format(
                        i, v.plaque, v.modele_vendu, v.acheteur, v.date_vente
                    ))
                end

                print('╚══════════════════════════════════════════════════════════════╝')
            end
        end)
    end)
end, true)

RegisterCommand('deleteswapped', function(source, args, rawCommand)
    if source ~= 0 then
        local xPlayer = ESX.GetPlayerFromId(source)
        if not xPlayer or xPlayer.getGroup() ~= 'superadmin' then
            ConcessNotifyPlayer(source, '~r~Accès refusé.')
            return
        end
    end

    local mode = args[1]

    if mode == 'all' then
        MySQL.Async.fetchAll([[
            SELECT
                vs.plate    AS plaque,
                vs.model    AS modele_vendu,
                ov.vehicle  AS vehicle_json,
                ov.owner    AS identifier
            FROM vehicle_sold vs
            INNER JOIN owned_vehicles ov ON ov.plate = vs.plate
        ]], {}, function(results)
            if not results or #results == 0 then
                print('[DETECT_SWAP] ✅ Aucun véhicule vendu trouvé.')
                return
            end

            local deleted = 0

            for _, row in ipairs(results) do
                local vehicleData = nil
                if row.vehicle_json and row.vehicle_json ~= '' then
                    local success, decoded = pcall(json.decode, row.vehicle_json)
                    if success then vehicleData = decoded end
                end

                if vehicleData and vehicleData.model then
                    local expectedHash = GetHashKey(row.modele_vendu)
                    local actualHash = tonumber(vehicleData.model)

                    if actualHash and expectedHash and actualHash ~= expectedHash then
                        MySQL.Async.execute('DELETE FROM owned_vehicles WHERE plate = @plate', {
                            ['@plate'] = row.plaque
                        })
                        MySQL.Async.execute('DELETE FROM open_car WHERE value = @plate', {
                            ['@plate'] = row.plaque
                        })
                        deleted = deleted + 1
                        print(('[DETECT_SWAP] 🗑️ Supprimé : %s (vendu: %s, hash attendu: %d, hash actuel: %d) | Owner: %s')
                            :format(
                                row.plaque, row.modele_vendu, expectedHash, actualHash, row.identifier
                            ))
                    end
                end
            end

            if deleted == 0 then
                print('[DETECT_SWAP] ✅ Aucun véhicule swappé à supprimer.')
            else
                print(('[DETECT_SWAP] ✅ %d véhicule(s) swappé(s) supprimé(s).'):format(deleted))
            end
        end)
    elseif mode and #mode > 0 then
        local plate = mode:upper()
        MySQL.Async.execute('DELETE FROM owned_vehicles WHERE plate = @plate', {
            ['@plate'] = plate
        })
        MySQL.Async.execute('DELETE FROM open_car WHERE value = @plate', {
            ['@plate'] = plate
        })
        print(('[DETECT_SWAP] 🗑️ Véhicule avec plaque %s supprimé.'):format(plate))

        if source ~= 0 then
            ConcessNotifyPlayer(source,
                ('~g~Véhicule %s supprimé.'):format(plate))
        end
    else
        print('[DETECT_SWAP] Usage : /deleteswapped all  OU  /deleteswapped PLAQUE')
    end
end, true)
