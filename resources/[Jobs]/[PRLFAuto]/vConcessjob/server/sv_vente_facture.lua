-- =====================================================================
--  ParislifeRP : vente de véhicule par facture
--
--  1. Le commercial choisit un véhicule et le client le plus proche.
--  2. La société paie le prix fournisseur (prix du catalogue).
--  3. Le véhicule apparaît au petit garage de la concession,
--     ou sur le parking s'il y a déjà un véhicule.
--  4. Le client reçoit automatiquement une facture : prix fournisseur + 10 %.
--  5. Tant que la facture n'est pas payée, le véhicule reste fermé et le client
--     n'a pas les clés. Dès qu'il paie, le véhicule est à son nom et il reçoit les clés.
-- =====================================================================

local MARGE = 0.10          -- +10 % sur le prix fournisseur
local SOCIETY = 'society_cardealer'
local JOB = 'cardealer'
local MAX_DISTANCE = 6.0    -- le client doit être à côté du commercial

local busy = {}

local function round(n) return math.floor(n + 0.5) end

CreateThread(function()
    MySQL.query.await([[
        CREATE TABLE IF NOT EXISTS `prlf_concess_ventes` (
            `id`                INT          NOT NULL AUTO_INCREMENT,
            `plate`             VARCHAR(12)  NOT NULL,
            `model`             VARCHAR(60)  NOT NULL,
            `label`             VARCHAR(100) NOT NULL,
            `buyer_identifier`  VARCHAR(80)  NOT NULL,
            `buyer_name`        VARCHAR(100) NULL,
            `seller_identifier` VARCHAR(80)  NULL,
            `seller_name`       VARCHAR(100) NULL,
            `buy_price`         INT          NOT NULL,
            `sell_price`        INT          NOT NULL,
            `bill_id`           INT          NULL,
            `props`             LONGTEXT     NULL,
            `status`            VARCHAR(12)  NOT NULL DEFAULT 'waiting',
            `created_at`        TIMESTAMP    NOT NULL DEFAULT CURRENT_TIMESTAMP,
            `paid_at`           TIMESTAMP    NULL,
            PRIMARY KEY (`id`),
            KEY `bill_id` (`bill_id`),
            KEY `plate` (`plate`)
        )
    ]])
end)

local function newPlate()
    for _ = 1, 20 do
        local plate = GeneratePlate()
        if not MySQL.scalar.await('SELECT 1 FROM prlf_concess_ventes WHERE plate = ?', { plate }) then
            return plate
        end
    end
end

local function log(title, lines, color)
    if GetResourceState('PRLF_Logs') ~= 'started' then return end
    exports.PRLF_Logs:Send('concess', title, table.concat(lines, '\n'), color)
end

-- Le commercial vend le véhicule au client le plus proche
RegisterNetEvent('prlf_concess:vendreFacture', function(model, targetId, spot)
    local src = source
    if busy[src] then return end
    busy[src] = true

    local ok, err = pcall(function()
        local xSeller = ESX.GetPlayerFromId(src)
        local xBuyer = ESX.GetPlayerFromId(tonumber(targetId) or -1)
        if not xSeller or xSeller.job.name ~= JOB then return end
        if not xBuyer then return ConcessNotifyPlayer(src, "~r~Aucun client à proximité.") end
        if xBuyer.source == src then
            return ConcessNotifyPlayer(src, "~r~Vous ne pouvez pas vous vendre un véhicule à vous-même. Demandez à un collègue.")
        end

        local dist = #(GetEntityCoords(GetPlayerPed(src)) - GetEntityCoords(GetPlayerPed(xBuyer.source)))
        if dist > MAX_DISTANCE then
            return ConcessNotifyPlayer(src, "~r~Le client doit être à côté de vous.")
        end

        -- prix lu en base (jamais celui envoyé par le jeu)
        local veh = MySQL.single.await('SELECT name, price FROM vehicles WHERE model = ?', { model })
        if not veh or not tonumber(veh.price) then
            return ConcessNotifyPlayer(src, "~r~Ce modèle est introuvable.")
        end
        local buyPrice = math.floor(tonumber(veh.price))
        local sellPrice = round(buyPrice * (1 + MARGE))

        -- la société paie le fournisseur
        local account
        local p = promise.new()
        TriggerEvent('esx_addonaccount:getSharedAccount', SOCIETY, function(a) p:resolve(a) end)
        account = Citizen.Await(p)
        if not account then return ConcessNotifyPlayer(src, "~r~Compte de la société introuvable.") end
        if (account.money or 0) < buyPrice then
            return ConcessNotifyPlayer(src, ("~r~La société n'a pas assez d'argent (%s€ nécessaires)."):format(buyPrice))
        end

        local plate = newPlate()
        if not plate then return ConcessNotifyPlayer(src, "~r~Impossible de générer une plaque, réessayez.") end

        account.removeMoney(buyPrice)

        -- facture au client (payée -> argent dans la société, voir prlf:billPaid plus bas)
        local billLabel = ('Achat véhicule %s (%s)'):format(veh.name, plate)
        local billId = MySQL.insert.await(
            'INSERT INTO billing (identifier, sender, target_type, target, label, amount) VALUES (?, ?, ?, ?, ?, ?)',
            { xBuyer.identifier, xSeller.identifier, 'society', SOCIETY, billLabel, sellPrice })

        local saleId = MySQL.insert.await([[INSERT INTO prlf_concess_ventes
            (plate, model, label, buyer_identifier, buyer_name, seller_identifier, seller_name, buy_price, sell_price, bill_id)
            VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?)]],
            { plate, model, veh.name, xBuyer.identifier, xBuyer.getName(), xSeller.identifier, xSeller.getName(), buyPrice, sellPrice, billId })

        -- le véhicule apparaît (fermé) chez le commercial
        TriggerClientEvent('prlf_concess:spawnVendu', src, saleId, model, plate, spot)

        ConcessNotifyPlayer(src, ("Véhicule ~b~%s~s~ commandé (~r~-%s€~s~ pour la société).\nFacture de ~g~%s€~s~ envoyée à ~b~%s~s~."):format(
            veh.name, buyPrice, sellPrice, xBuyer.getName()))
        ConcessNotifyPlayer(xBuyer.source, ("Vous avez reçu une facture de ~g~%s€~s~ pour le véhicule ~b~%s~s~ (%s).\nPayez-la pour recevoir les clés."):format(
            sellPrice, veh.name, plate), "Concessionnaire", 10000)

        log('Commande véhicule (facture envoyée)', {
            ('**Véhicule :** %s'):format(veh.name),
            ('**Plaque :** %s'):format(plate),
            ('**Prix fournisseur :** %s€'):format(buyPrice),
            ('**Prix facturé :** %s€'):format(sellPrice),
            ('**Client :** %s'):format(xBuyer.getName()),
            ('**Commercial :** %s'):format(xSeller.getName()),
        }, 16744192)
    end)

    if not ok then print('^1[vConcessjob] Erreur vente par facture : ' .. tostring(err) .. '^0') end
    busy[src] = nil
end)

-- Le jeu du commercial renvoie les propriétés du véhicule apparu
RegisterNetEvent('prlf_concess:spawnVenduProps', function(saleId, props)
    local src = source
    local xSeller = ESX.GetPlayerFromId(src)
    if not xSeller or type(props) ~= 'table' then return end
    local sale = MySQL.single.await('SELECT model, plate, seller_identifier, status FROM prlf_concess_ventes WHERE id = ?', { tonumber(saleId) })
    if not sale or sale.status ~= 'waiting' or sale.seller_identifier ~= xSeller.identifier then return end
    if GetHashKey(sale.model) ~= props.model then return end
    props.plate = sale.plate
    MySQL.update.await('UPDATE prlf_concess_ventes SET props = ? WHERE id = ?', { json.encode(props), tonumber(saleId) })
end)

-- Facture payée (esx_billing ou appli banque) -> le véhicule passe au nom du client + clés
AddEventHandler('prlf:billPaid', function(billId, payerIdentifier)
    local sale = MySQL.single.await('SELECT * FROM prlf_concess_ventes WHERE bill_id = ? AND status = ?', { tonumber(billId), 'waiting' })
    if not sale then return end

    MySQL.update.await('UPDATE prlf_concess_ventes SET status = ?, paid_at = NOW() WHERE id = ?', { 'paid', sale.id })

    local props = sale.props and json.decode(sale.props) or nil
    if type(props) ~= 'table' then props = { model = GetHashKey(sale.model), plate = sale.plate } end
    props.plate = sale.plate

    MySQL.insert.await('INSERT INTO owned_vehicles (owner, plate, vehicle) VALUES (?, ?, ?)',
        { sale.buyer_identifier, sale.plate, json.encode(props) })
    MySQL.insert.await('INSERT INTO open_car (label, value, NB, got, identifier) VALUES (?, ?, ?, ?, ?)',
        { 'Cles', sale.plate, 1, 'true', sale.buyer_identifier })
    MySQL.insert.await('INSERT INTO vehicle_sold (client, model, plate, soldby, date) VALUES (?, ?, ?, ?, ?)',
        { sale.buyer_name or '?', sale.model, sale.plate, sale.seller_name or '?', os.date('%Y-%m-%d %H:%M') })

    local xBuyer = ESX.GetPlayerFromIdentifier(sale.buyer_identifier)
    if xBuyer then
        ConcessNotifyPlayer(xBuyer.source, ("Facture payée : le véhicule ~b~%s~s~ (%s) est à vous. Vous avez reçu les clés. 🔑"):format(sale.label, sale.plate),
            "Concessionnaire", 8000)
        TriggerClientEvent('prlf_concess:venduPaye', xBuyer.source, sale.plate)
    end
    local xSeller = sale.seller_identifier and ESX.GetPlayerFromIdentifier(sale.seller_identifier)
    if xSeller then
        ConcessNotifyPlayer(xSeller.source, ("~g~%s~s~ a payé la facture du véhicule ~b~%s~s~ (%s€)."):format(sale.buyer_name or 'Le client', sale.label, sale.sell_price))
    end

    log('Vente véhicule payée ✅', {
        ('**Véhicule :** %s'):format(sale.label),
        ('**Plaque :** %s'):format(sale.plate),
        ('**Prix payé :** %s€'):format(sale.sell_price),
        ('**Bénéfice société :** %s€'):format(sale.sell_price - sale.buy_price),
        ('**Client :** %s'):format(sale.buyer_name or '?'),
        ('**Commercial :** %s'):format(sale.seller_name or '?'),
    }, 3066993)
end)
