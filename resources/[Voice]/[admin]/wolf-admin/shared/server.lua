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

-- ParislifeRP : les phrases « Staff (1) a kick Joueur (2) pour ... » sont découpées en cases
-- (action, staff, cible, raison, durée, licences) pour que le staff trouve l'info d'un coup d'oeil
local STAFF_ACTIONS = {
    { "^(.-) %((%d+)%) c'est tp sur (.-) %((%d+)%)$",                         "🧭 Téléportation sur un joueur (goto)" },
    { "^(.-) %((%d+)%) a tp (.-) %((%d+)%) sur lui$",                         "🧲 Joueur ramené sur le staff (bring)" },
    { "^(.-) %((%d+)%) a tp (.-) %((%d+)%) a sa derniere position$",          "↩️ Joueur renvoyé à sa position" },
    { "^(.-) %((%d+)%) a kick (.-) %((%d+)%) pour (.+)$",                     "👢 Kick", "reason" },
    { "^(.-) %((%d+)%) a mis en prison (.-) %((%d+)%) pour (.-) pendant (.+)$", "⛓️ Prison (jail)", "reason", "duration" },
    { "^(.-) %((%d+)%) a warn (.-) %((%d+)%) pour (.+)$",                     "⚠️ Avertissement (warn)", "reason" },
    { "^(.-) %((%d+)%) a revive (.-) %((%d+)%) sans béquilles.*$",           "💉 Revive sans béquilles (cheat / freekill)" },
    { "^(.-) %((%d+)%) a revive (.-) %((%d+)%)$",                             "💉 Revive" },
    { "^(.-) %((%d+)%) a heal (.-) %((%d+)%)$",                               "❤️ Heal" },
    { "^(.-) %((%d+)%) a ajouter une note a (.-) %((%d+)%)$",                 "📝 Note ajoutée" },
}

local function licenseOf(id)
    id = tonumber(id)
    if not id or not GetPlayerName(id) then return nil end
    return GetPlayerIdentifierByType(id, 'license')
end

local function structureStaffLog(title, message)
    if message and message ~= '' then return nil end
    local plain = tostring(title or ''):gsub('%*%*', ''):gsub('^%s+', ''):gsub('%s+$', '')
    for _, a in ipairs(STAFF_ACTIONS) do
        local caps = { plain:match(a[1]) }
        if caps[1] then
            local staff, staffId, target, targetId = caps[1], caps[2], caps[3], caps[4]
            local fields = {
                { name = "Staff", value = ("%s (ID %s)"):format(staff, staffId), inline = true },
                { name = "Joueur", value = ("%s (ID %s)"):format(target, targetId), inline = true },
            }
            local i = 5
            for k = 3, #a do
                if caps[i] then
                    fields[#fields + 1] = { name = a[k] == "reason" and "Raison" or "Durée", value = caps[i], inline = false }
                end
                i = i + 1
            end
            local ls, lt = licenseOf(staffId), licenseOf(targetId)
            if ls then fields[#fields + 1] = { name = "Licence staff", value = ls, inline = false } end
            if lt then fields[#fields + 1] = { name = "Licence joueur", value = lt, inline = false } end
            return a[2], fields
        end
    end
    -- « Staff (1) a delete le vehicule XXX »
    local s, sid, veh = plain:match("^(.-) %((%d+)%) a delete le vehicule (.+)$")
    if s then
        return "🚗 Véhicule supprimé", {
            { name = "Staff", value = ("%s (ID %s)"):format(s, sid), inline = true },
            { name = "Véhicule", value = veh, inline = true },
        }
    end
    return nil
end

function WolfAdmin.logs(webh, title, message, color)
    if not color then
        color = 16711680
    end

    local newTitle, fields = structureStaffLog(title, message)
    local embed = {
        {
            ["color"] = color,
            ["title"] = newTitle or title,
            ["description"] = (not newTitle) and message or nil,
            ["fields"] = fields,
            ["footer"] = {
                ["text"] = "Staff Logs",
            },
        }
    }

    -- ParislifeRP : tous les logs staff passent par PRLF_Logs (salon « staff », mise en forme commune)
    if GetResourceState('PRLF_Logs') == 'started' then
        local theme = exports.PRLF_Logs:ThemeForUrl(webh) or 'admin'
        exports.PRLF_Logs:Post(theme, nil, 'POST', json.encode({ embeds = embed }))
        return
    end

    PerformHttpRequest(webh, function(err, text, headers) end, 'POST',
        json.encode({ username = "Staff Logs", embeds = embed }), { ['Content-Type'] = 'application/json' })
end

-- Log enrichi pour les actions sensibles (donner de l'argent, des items) :
-- staff ET joueur avec ID, nom RP, license FiveM et Discord, en plus des champs
-- additionnels passés dans `extra`. Un give à soi-même est signalé.
-- ParislifeRP : passe par PRLF_Logs (même mise en forme que les autres logs) ;
-- l'ancien ping de rôle (rôle de l'ancien Discord, affiché « @rôle inconnu ») est retiré.
WolfAdmin.SecurityLogRoleId = "1346893661052604490" -- plus utilisé, gardé pour les scripts qui le lisent

local function playerCard(src)
    local card = { id = src, name = "Inconnu", fivem = "Inconnu", license = "Inconnue", discord = nil, job = "Inconnu" }
    if not src or not GetPlayerName(src) then return card end
    card.fivem = GetPlayerName(src) or "Inconnu"
    for _, id in ipairs(GetPlayerIdentifiers(src) or {}) do
        if id:find("^license:") then
            card.license = id
        elseif id:find("^discord:") then
            card.discord = id:gsub("^discord:", "")
        end
    end
    local ok, esxData = pcall(getESXdata, src)
    if ok and esxData then
        card.name = esxData.rp_name or card.fivem
        card.job = esxData.job_label or "Inconnu"
    else
        card.name = card.fivem
    end
    return card
end

local function discordText(card)
    return card.discord and ("<@%s> `%s`"):format(card.discord, card.discord) or "Pas de Discord lié"
end

function WolfAdmin.SecurityLog(webh, title, targetSource, staffSource, extra)
    if not webh then return end

    targetSource = tonumber(targetSource)
    staffSource = tonumber(staffSource)
    local target = playerCard(targetSource)
    local staff = playerCard(staffSource)
    local selfGive = staffSource ~= nil and staffSource == targetSource

    local fields = {
        { ["name"] = "Staff", ["value"] = ("%s (ID %s)"):format(staff.name, tostring(staffSource or "?")), ["inline"] = true },
        { ["name"] = "Joueur", ["value"] = ("%s (ID %s)"):format(target.name, tostring(targetSource or "?")), ["inline"] = true },
        { ["name"] = "Give à lui-même", ["value"] = selfGive and "Oui" or "Non", ["inline"] = true },
    }
    if extra then
        for _, f in ipairs(extra) do
            table.insert(fields, f)
        end
    end
    table.insert(fields, { ["name"] = "Métier du joueur", ["value"] = tostring(target.job), ["inline"] = true })
    table.insert(fields, { ["name"] = "License joueur", ["value"] = tostring(target.license), ["inline"] = false })
    table.insert(fields, { ["name"] = "Discord joueur", ["value"] = discordText(target), ["inline"] = false })
    if not selfGive then
        table.insert(fields, { ["name"] = "License staff", ["value"] = tostring(staff.license), ["inline"] = false })
        table.insert(fields, { ["name"] = "Discord staff", ["value"] = discordText(staff), ["inline"] = false })
    end

    local embed = {
        {
            ["color"] = selfGive and 15105570 or 16711680,
            ["title"] = selfGive and (title .. " (à lui-même)") or title,
            ["fields"] = fields,
            ["footer"] = { ["text"] = "Staff Logs - Sécurité" },
            ["timestamp"] = os.date("!%Y-%m-%dT%H:%M:%S"),
        }
    }

    if GetResourceState('PRLF_Logs') == 'started' then
        local theme = exports.PRLF_Logs:ThemeForUrl(webh) or 'give_admin'
        exports.PRLF_Logs:Post(theme, nil, 'POST', json.encode({ embeds = embed }))
        return
    end

    PerformHttpRequest(webh, function() end, 'POST',
        json.encode({ username = "Staff Logs", embeds = embed, allowed_mentions = { parse = {} } }),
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
    GetConvar('prlf_logs_admin', ''),
    ["ban"]                =
    GetConvar('prlf_logs_bannissements', GetConvar('prlf_logs_admin', '')),
    ["kick"]               =
    GetConvar('prlf_logs_admin', ''),
    ["warn"]               =
    GetConvar('prlf_logs_admin', ''),
    ["create_rank"]        =
    GetConvar('prlf_logs_admin', ''),
    ["remove_rank"]        =
    GetConvar('prlf_logs_admin', ''),
    ["update_rank"]        =
    GetConvar('prlf_logs_admin', ''),
    ["setnewcoords"]       =
    GetConvar('prlf_logs_admin', ''),
    ["wipe"]               =
    GetConvar('prlf_logs_wype', ''),
    ["screen"]             =
    GetConvar('prlf_logs_snap', ''),
    ["goto"]               =
    GetConvar('prlf_logs_admin', ''),
    ["freeze"]             =
    GetConvar('prlf_logs_admin', ''),
    ["unfreeze"]           =
    GetConvar('prlf_logs_admin', ''),
    ["give_weapon"]        =
    GetConvar('prlf_logs_give_admin', ''),
    ["give_account_moeny"] =
    GetConvar('prlf_logs_give_admin', ''),
    ["giveitem"]           =
    GetConvar('prlf_logs_give_admin', ''),
    ["player_dropped"]     =
    GetConvar('prlf_logs_deconnexion', ''),
    ["bring-back"]         =
    GetConvar('prlf_logs_admin', ''),
    ["jail"]               =
    GetConvar('prlf_logs_admin', ''),
    ["revive"]             =
    GetConvar('prlf_logs_revive_log', ''),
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
    webhook          = GetConvar('prlf_logs_admin', ''),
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
GetConvar('prlf_logs_snap', '') -- Screenshot / video Storage

WolfAdmin.JailCoords = {
    enter = { x = 1651.0923, y = 2568.4417, z = 45.5649 },
    out = { x = 1851.991943, y = 2585.872070, z = 45.666790 },
}

RegisterServerEvent("WolfShield-Best-AntiCheat:open-menu-skin")
AddEventHandler("WolfShield-Best-AntiCheat:open-menu-skin", function(ID)
    TriggerClientEvent("esx_skin:openSaveableMenu", ID)
end)
