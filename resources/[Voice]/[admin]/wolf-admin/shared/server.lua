WolfAdmin = {}
WolfAdmin.DoYouUseESX = "yes" --"yes" or "no"
WolfAdmin.TypeIdentifier =
"rockstar"                    --if you use steam authentification put this "steam", if you use rockstar (license) authentification put this "rockstar", if you use discord authentification put this "discord" | if you use ESX you don't need config

WolfAdmin.framework = function()
    ESX = exports['es_extended']:getSharedObject()
end

function getESXdata(source)
    while not ESX.GetPlayerFromId(source) do
        Citizen.Wait(0)
    end

    local xPlayer = ESX.GetPlayerFromId(source)
    local player_cash = xPlayer.getMoney()
    local player_bank = xPlayer.getAccount('bank').money
    local player_dirty = xPlayer.getAccount('black_money').money
    local label_job = xPlayer.job.label
    local player_job = xPlayer.job.name
    local player_job_grade_name = xPlayer.job.grade_label

    local firstname, lastname = nil, nil
    local identityRow = MySQL.Sync.fetchAll('SELECT firstname, lastname FROM users WHERE identifier = ? LIMIT 1',
        { xPlayer.identifier })
    if identityRow and identityRow[1] then
        firstname = identityRow[1].firstname
        lastname = identityRow[1].lastname
    end

    local rp_name = "Aucun"
    if firstname and lastname and firstname ~= '' and lastname ~= '' then
        rp_name = firstname .. ' ' .. lastname
    elseif xPlayer.name and xPlayer.name ~= '' then
        rp_name = xPlayer.name
    end

    local label_job2 = "Aucun"
    local player_job2 = "Aucun"
    local player_job2_grade_name = "Aucun"

    if xPlayer.job2 ~= nil then
        label_job2 = xPlayer.job2.label or "Aucun"
        player_job2 = xPlayer.job2.name or "Aucun"
        player_job2_grade_name = xPlayer.job2.grade_label or "Aucun"
    end

    local data = {
        ["rp_name"] = rp_name,
        ["cash"] = player_cash,
        ["bank"] = player_bank,
        ["dirty"] = player_dirty,
        ["job"] = player_job,
        ["job_label"] = label_job,
        ["job_grade"] = player_job_grade_name,
        ["job2"] = player_job2,
        ["job2_label"] = label_job2,
        ["job2_grade"] = player_job2_grade_name,
        ["veh"] = WolfAdmin.getPlayerOwnedVeh(source),
    }
    return data
end

function WolfAdmin.remvoeOwnedVeh(plate)
    MySQL.Async.execute('DELETE FROM owned_vehicles WHERE plate = @plate',
        {
            ['@plate'] = plate
        })
end

function WolfAdmin.getPlayerOwnedVeh(src)
    local xPlayer = ESX.GetPlayerFromId(src)
    local return_table = {}
    local result = MySQL.Sync.fetchAll('SELECT * FROM owned_vehicles WHERE owner = @owner',
        {
            ['@owner'] = xPlayer.identifier
        })
    for k, v in pairs(result) do
        table.insert(return_table, {
            veh_props = json.decode(v.vehicle),
            plate = v.plate,
            veh_name = v.vehiclename,
        })
    end
    return return_table
end

function WolfAdmin.setNewCoordsOff(id, newcoords)
    MySQL.Async.execute('UPDATE users SET position = @position WHERE identifier = @identifier',
        {
            ['@position'] = newcoords,
            ['@identifier'] = id
        })
end

-- ParislifeRP : supprime une ligne sans planter si la table n'existe pas sur ce serveur
local function WipeTable(query, id)
    local ok, err = pcall(function() MySQL.Sync.execute(query, { id }) end)
    if not ok then print(('^3[Wipe]^7 %s -> ignoré (%s)'):format(query, tostring(err))) end
end

function WolfAdmin.Wipe(id)
    if not id or id == '' then return end
    -- requêtes avec paramètre (?) : plus de risque d'injection SQL via l'identifiant
    WipeTable("DELETE FROM users WHERE identifier = ?", id)
    WipeTable("DELETE FROM player_houses WHERE owner = ?", id)
    WipeTable("DELETE FROM user_licenses WHERE owner = ?", id)
    WipeTable("DELETE FROM billing WHERE identifier = ?", id)
    WipeTable("DELETE FROM phone_backups WHERE id = ?", id)
    WipeTable("DELETE FROM phone_phones WHERE id = ?", id)
    ---MySQL.Sync.execute("DELETE FROM owned_vehicles WHERE identifier='" .. id .. "'")

    -- ParislifeRP : données du personnage qui restaient après un wype
    WipeTable("DELETE FROM ryze_banking_data WHERE uuid = ?", id)      -- banque PRLF_Core : IBAN, ÉPARGNE, historique
    WipeTable("DELETE FROM prlf_carnet WHERE identifier = ?", id)       -- carnet de santé / nationalité (PRLF_creator)
    WipeTable("DELETE FROM prlf_creator_heritage WHERE identifier = ?", id) -- hérédité / couleur de peau (PRLF_creator)

    -- ParislifeRP : après un wype, le marquage légal/illégal est effacé et le jail « wype » levé
    -- (petit délai : le joueur vient d'être expulsé et sa fiche wolf-admin est sauvegardée à la déconnexion)
    TriggerEvent("prlf_wype:playerWiped", id)
    SetTimeout(5000, function()
        if WolfAdmin_WypeClearJail then WolfAdmin_WypeClearJail(id) end
    end)
end

function WolfAdmin.logs(webh, title, message, color)
    if not color then
        color = 16711680
    end
    local embed = {
        {
            ["color"] = color,
            ["title"] = title,
            ["description"] = message,
            ["footer"] = {
                ["text"] = "Staff Logs",
            },
        }
    }

    PerformHttpRequest(webh, function(err, text, headers) end, 'POST',
        json.encode({ username = "Staff Logs", embeds = embed }), { ['Content-Type'] = 'application/json' })
end

-- Log enrichi avec ping de rôle, pour les actions sensibles (donner de
-- l'argent, donner des items) : ajoute ID, nom RP, métier, license FiveM
-- et Discord de la cible, en plus des champs additionnels passés dans `extra`.
WolfAdmin.SecurityLogRoleId = "1346893661052604490"

function WolfAdmin.SecurityLog(webh, title, targetSource, staffSource, extra)
    if not webh then return end

    local license, discordId = "Inconnu", "Inconnu"
    local ids = GetPlayerIdentifiers(targetSource) or {}
    for _, id in ipairs(ids) do
        if id:find("license:") then
            license = id
        elseif id:find("discord:") then
            discordId = id:gsub("discord:", "")
        end
    end

    local rpName, jobLabel = "Inconnu", "Inconnu"
    local ok, esxData = pcall(getESXdata, targetSource)
    if ok and esxData then
        rpName = esxData.rp_name or "Inconnu"
        jobLabel = esxData.job_label or "Inconnu"
    end

    local staffName = "Inconnu"
    if staffSource then
        local okStaff, staffEsx = pcall(getESXdata, staffSource)
        if okStaff and staffEsx then
            staffName = staffEsx.rp_name or GetPlayerName(staffSource) or "Inconnu"
        else
            staffName = GetPlayerName(staffSource) or "Inconnu"
        end
    end

    local fields = {
        { ["name"] = "Staff", ["value"] = tostring(staffName), ["inline"] = true },
        { ["name"] = "ID joueur", ["value"] = tostring(targetSource), ["inline"] = true },
        { ["name"] = "Nom Prénom RP", ["value"] = tostring(rpName), ["inline"] = true },
        { ["name"] = "Métier", ["value"] = tostring(jobLabel), ["inline"] = true },
        { ["name"] = "License FiveM", ["value"] = tostring(license), ["inline"] = false },
        { ["name"] = "Discord", ["value"] = discordId ~= "Inconnu" and ("<@" .. discordId .. ">") or "Inconnu", ["inline"] = false },
    }

    if extra then
        for _, f in ipairs(extra) do
            table.insert(fields, f)
        end
    end

    local embed = {
        {
            ["color"] = 16711680,
            ["title"] = title,
            ["fields"] = fields,
            ["footer"] = { ["text"] = "Staff Logs - Sécurité" },
            ["timestamp"] = os.date("!%Y-%m-%dT%H:%M:%S"),
        }
    }

    PerformHttpRequest(webh, function() end, 'POST',
        json.encode({
            username = "Staff Logs",
            content = "<@&" .. WolfAdmin.SecurityLogRoleId .. ">",
            embeds = embed,
            allowed_mentions = { parse = { "roles" } }
        }),
        { ['Content-Type'] = 'application/json' })
end

function WolfAdmin.kickPlayer(ID, reason)
    DropPlayer(ID, reason)
end

function WolfAdmin.revivePlayer(ID)
    TriggerClientEvent('esx_ambulancejob:revive', ID)
end

-- ParislifeRP : revive « cheater/freekill » -> réanimé SANS béquilles ni fauteuil
function WolfAdmin.revivePlayerNoCrutch(ID)
    ID = tonumber(ID)
    if not ID or not GetPlayerName(ID) then return end

    -- indique à wasabi_ambulance de ne pas donner les béquilles automatiques
    Player(ID).state:set('noCrutchRevive', true, true)

    local function clearInjury()
        if GetResourceState('wasabi_crutch') == 'started' then
            pcall(function() exports.wasabi_crutch:ClearInjuryTarget(ID) end)
        end
    end

    clearInjury()                       -- retire celles qu'il avait déjà
    TriggerClientEvent('esx_ambulancejob:revive', ID)
    SetTimeout(12000, clearInjury)      -- sécurité, après la réanimation

    SetTimeout(30000, function()
        if GetPlayerName(ID) then
            Player(ID).state:set('noCrutchRevive', nil, true)
        end
    end)
end

WolfAdmin.Webhook = {
    ["deleteVeh"]          =
    "https://discord.com/api/webhooks/1353459405210910780/tcjaiJ7nc_TSrTT1spttQQ8ahSeLb3J_QjoyEvknScjKZKy5-_M5h7FNqDhYqaPfqSKx",
    ["ban"]                =
    "https://discord.com/api/webhooks/1353459405210910780/tcjaiJ7nc_TSrTT1spttQQ8ahSeLb3J_QjoyEvknScjKZKy5-_M5h7FNqDhYqaPfqSKx",
    ["kick"]               =
    "https://discord.com/api/webhooks/1353459405210910780/tcjaiJ7nc_TSrTT1spttQQ8ahSeLb3J_QjoyEvknScjKZKy5-_M5h7FNqDhYqaPfqSKx",
    ["warn"]               =
    "https://discord.com/api/webhooks/1353459405210910780/tcjaiJ7nc_TSrTT1spttQQ8ahSeLb3J_QjoyEvknScjKZKy5-_M5h7FNqDhYqaPfqSKx",
    ["create_rank"]        =
    "https://discord.com/api/webhooks/1353459405210910780/tcjaiJ7nc_TSrTT1spttQQ8ahSeLb3J_QjoyEvknScjKZKy5-_M5h7FNqDhYqaPfqSKx",
    ["remove_rank"]        =
    "https://discord.com/api/webhooks/1353459405210910780/tcjaiJ7nc_TSrTT1spttQQ8ahSeLb3J_QjoyEvknScjKZKy5-_M5h7FNqDhYqaPfqSKx",
    ["update_rank"]        =
    "https://discord.com/api/webhooks/1353459405210910780/tcjaiJ7nc_TSrTT1spttQQ8ahSeLb3J_QjoyEvknScjKZKy5-_M5h7FNqDhYqaPfqSKx",
    ["setnewcoords"]       =
    "https://discord.com/api/webhooks/1353459405210910780/tcjaiJ7nc_TSrTT1spttQQ8ahSeLb3J_QjoyEvknScjKZKy5-_M5h7FNqDhYqaPfqSKx",
    ["wipe"]               =
    "https://discord.com/api/webhooks/1353459405210910780/tcjaiJ7nc_TSrTT1spttQQ8ahSeLb3J_QjoyEvknScjKZKy5-_M5h7FNqDhYqaPfqSKx",
    ["screen"]             =
    "https://discord.com/api/webhooks/1353459405210910780/tcjaiJ7nc_TSrTT1spttQQ8ahSeLb3J_QjoyEvknScjKZKy5-_M5h7FNqDhYqaPfqSKx",
    ["goto"]               =
    "https://discord.com/api/webhooks/1353459405210910780/tcjaiJ7nc_TSrTT1spttQQ8ahSeLb3J_QjoyEvknScjKZKy5-_M5h7FNqDhYqaPfqSKx",
    ["freeze"]             =
    "https://discord.com/api/webhooks/1353459405210910780/tcjaiJ7nc_TSrTT1spttQQ8ahSeLb3J_QjoyEvknScjKZKy5-_M5h7FNqDhYqaPfqSKx",
    ["unfreeze"]           =
    "https://discord.com/api/webhooks/1353459405210910780/tcjaiJ7nc_TSrTT1spttQQ8ahSeLb3J_QjoyEvknScjKZKy5-_M5h7FNqDhYqaPfqSKx",
    ["give_weapon"]        =
    "https://discord.com/api/webhooks/1353459405210910780/tcjaiJ7nc_TSrTT1spttQQ8ahSeLb3J_QjoyEvknScjKZKy5-_M5h7FNqDhYqaPfqSKx",
    ["give_account_moeny"] =
    "https://discord.com/api/webhooks/1551443468566532146/tLG_HPbgfk6xjaOnZcuW_1veVeYxDjQQL56cZgr1uby8rPLEkKnevLhpBZ1q3MI8PLrw",
    ["giveitem"]           =
    "https://discord.com/api/webhooks/1551443468566532146/tLG_HPbgfk6xjaOnZcuW_1veVeYxDjQQL56cZgr1uby8rPLEkKnevLhpBZ1q3MI8PLrw",
    ["player_dropped"]     =
    "https://discord.com/api/webhooks/1353459405210910780/tcjaiJ7nc_TSrTT1spttQQ8ahSeLb3J_QjoyEvknScjKZKy5-_M5h7FNqDhYqaPfqSKx",
    ["bring-back"]         =
    "https://discord.com/api/webhooks/1353459405210910780/tcjaiJ7nc_TSrTT1spttQQ8ahSeLb3J_QjoyEvknScjKZKy5-_M5h7FNqDhYqaPfqSKx",
    ["jail"]               =
    "https://discord.com/api/webhooks/1353459405210910780/tcjaiJ7nc_TSrTT1spttQQ8ahSeLb3J_QjoyEvknScjKZKy5-_M5h7FNqDhYqaPfqSKx",
    ["revive"]             =
    "https://discord.com/api/webhooks/1353459405210910780/tcjaiJ7nc_TSrTT1spttQQ8ahSeLb3J_QjoyEvknScjKZKy5-_M5h7FNqDhYqaPfqSKx",
}

-- ============================================================
-- AVIS STAFF APRÈS REPORT (fenêtre NUI avec étoiles sur 5)
-- ============================================================
WolfAdmin.ReportRating = {
    enabled          = true,  -- active / désactive le système d'avis
    onlyIfTaken      = true,  -- true = avis demandé seulement si un staff a pris le report en charge
                              -- false = si personne ne l'a pris, c'est le staff qui l'a fermé qui est noté
    openDelay        = 1500,  -- délai (ms) avant l'ouverture de la fenêtre chez le joueur
    timeout          = 90,    -- secondes avant fermeture automatique si le joueur ne répond pas
    commentMaxLength = 200,   -- taille max du commentaire (0 = pas de commentaire)
    notifyStaff      = true,  -- prévient le staff noté quand il reçoit un avis
    allowSelfRating  = true,  -- true = un staff peut noter son propre report s'il le traite lui-même

    -- Webhook du salon #avis-staff (Discord > Paramètres du salon > Intégrations > Webhooks > Copier l'URL)
    webhook          = "https://discord.com/api/webhooks/1552593712410918942/FhgoIljXV8FexEnJvq8WGK47SUBsnPJCbuz4_HzaxfvoTfWg5j2uMammz2IJYYjwaqNj",
    webhookName      = "Parislife RP - Avis Staff",         -- nom affiché par le webhook
    webhookAvatar    = "",                   -- URL d'une image pour l'avatar du webhook (facultatif)
    -- Grades masqués : grade affiché « Inconnu » dans la fenêtre et dans le message Discord
    -- (clé = nom du groupe dans le menu rangs : "f" = Fonda)
    hiddenGrades     = { ["f"] = true },
    logSkipped       = false,                -- true = log aussi quand le joueur clique « Plus tard » ou laisse expirer
    screenshot       = true,                 -- joint la capture de la fenêtre d'avis au moment du clic sur « Envoyer l'avis »
    screenshotWait   = 10,                   -- secondes max d'attente de la capture avant d'envoyer l'avis sans image
    singleMessage    = true,                 -- true  = UN seul message dans #avis-staff (texte + capture)
                                             --         (le jeu du joueur publie lui-même le message avec la capture)
                                             -- false = la capture est d'abord déposée dans un salon de stockage (imageWebhook)
    imageWebhook     = "",                   -- seulement si singleMessage = false : webhook d'un salon PRIVÉ de stockage
                                             -- (vide = WolfAdmin.screenshot)
}

WolfAdmin.screenshot =
"https://discord.com/api/webhooks/1353459405210910780/tcjaiJ7nc_TSrTT1spttQQ8ahSeLb3J_QjoyEvknScjKZKy5-_M5h7FNqDhYqaPfqSKx" -- Screenshot / video Storage

WolfAdmin.JailCoords = {
    enter = { x = 1651.0923, y = 2568.4417, z = 45.5649 },
    out = { x = 1851.991943, y = 2585.872070, z = 45.666790 },
}

RegisterServerEvent("WolfShield-Best-AntiCheat:open-menu-skin")
AddEventHandler("WolfShield-Best-AntiCheat:open-menu-skin", function(ID)
    TriggerClientEvent("esx_skin:openSaveableMenu", ID)
end)
