-- =====================================================================
--  PRLF_creator
--  Sauvegarde l'apparence ET l'identité du personnage dans la table users
--  (comme esx_identity / 4p-identity), avec l'identifiant ESX du joueur.
-- =====================================================================
local ESX = exports['es_extended']:getSharedObject()
local RES = GetCurrentResourceName()

-- ParislifeRP : webhook Discord « nouveau personnage » (côté serveur uniquement :
-- ne jamais mettre ce lien dans Config.lua, qui est envoyé aux joueurs)
local WEBHOOK = "https://discord.com/api/webhooks/1399475778789441647/-knFm59kgsJVQd29Z2aTHhmDik4Uxp90Jqe6S7uc1m3Hnz8Ob3gzfCJkSEPUD9t2z-qH"

local function GetId(src, prefix)
    for _, id in ipairs(GetPlayerIdentifiers(src)) do
        if id:sub(1, #prefix) == prefix then return id end
    end
    return nil
end

local function SendCreationWebhook(src, identifier, firstname, lastname, dob, sex, carnet)
    if not WEBHOOK or WEBHOOK == "" then return end
    local discord = GetId(src, 'discord:')
    local fields = {
        { name = "Personnage", value = ("**%s %s**"):format(firstname, lastname), inline = true },
        { name = "Sexe", value = sex == 'f' and "Femme" or "Homme", inline = true },
        { name = "Date de naissance", value = dob, inline = true },
        { name = "Nationalité", value = carnet.nationality ~= '' and carnet.nationality or "—", inline = true },
        { name = "Groupe sanguin", value = carnet.blood ~= '' and carnet.blood or "—", inline = true },
        { name = "ID serveur", value = tostring(src), inline = true },
        { name = "Joueur", value = GetPlayerName(src) or "?", inline = true },
        { name = "Discord", value = discord and ("<@%s>"):format(discord:sub(9)) or "Non lié", inline = true },
        { name = "Identifiant", value = ("`%s`"):format(identifier), inline = false },
        { name = "Carnet de santé", value = ("Allergies : %s\nMaladies : %s\nSpécificités : %s\nAddictions : %s")
            :format(carnet.allergies, carnet.maladies, carnet.specificites, carnet.addictions), inline = false },
    }
    PerformHttpRequest(WEBHOOK, function() end, 'POST', json.encode({
        username = "Parislife RP",
        embeds = { {
            title = "🆕 Nouveau personnage créé",
            color = 3066993,
            fields = fields,
            footer = { text = "PRLF_creator" },
            timestamp = os.date("!%Y-%m-%dT%H:%M:%SZ"),
        } },
    }), { ['Content-Type'] = 'application/json' })
end

-- Nationalité et carnet de santé : enregistrés dans une table dédiée (créée automatiquement)
CreateThread(function()
    MySQL.query([[
        CREATE TABLE IF NOT EXISTS `prlf_carnet` (
            `identifier` VARCHAR(60) NOT NULL,
            `nationality` VARCHAR(40) DEFAULT NULL,
            `blood` VARCHAR(5) DEFAULT NULL,
            `allergies` VARCHAR(60) DEFAULT NULL,
            `maladies` VARCHAR(60) DEFAULT NULL,
            `specificites` VARCHAR(60) DEFAULT NULL,
            `addictions` VARCHAR(60) DEFAULT NULL,
            PRIMARY KEY (`identifier`)
        )
    ]])
    -- ParislifeRP : hérédité (couleur de peau + forme du visage) gardée à part : skinchanger ne connaît pas
    -- mom_skin / dad_skin..., et une tenue (esx_skin:save) pouvait les effacer -> perso qui redevenait blanc
    MySQL.query([[
        CREATE TABLE IF NOT EXISTS `prlf_creator_heritage` (
            `identifier` VARCHAR(60) NOT NULL,
            `data` TEXT NOT NULL,
            PRIMARY KEY (`identifier`)
        )
    ]])
end)

local HERITAGE_KEYS = { 'mom_skin', 'dad_skin', 'mom_face', 'dad_face', 'face_md_weight', 'skin_md_weight' }

local function ExtractHeritage(skin)
    if type(skin) ~= 'table' or skin.mom_skin == nil or skin.dad_skin == nil then return nil end
    local h = {}
    for _, k in ipairs(HERITAGE_KEYS) do h[k] = tonumber(skin[k]) or 0 end
    return h
end

local function SaveHeritage(identifier, h)
    if not identifier or not h then return end
    MySQL.insert('INSERT INTO prlf_creator_heritage (identifier, data) VALUES (?, ?) ON DUPLICATE KEY UPDATE data = VALUES(data)',
        { identifier, json.encode(h) })
end

-- clés lues par skinchanger (mom / dad) : la couleur de peau reste juste même quand skinchanger réapplique le skin
local function AddSkinchangerKeys(skin, h)
    if type(skin) ~= 'table' or not h then return skin end
    skin.mom_skin, skin.dad_skin = h.mom_skin, h.dad_skin
    skin.mom_face, skin.dad_face = h.mom_face, h.dad_face
    skin.face_md_weight, skin.skin_md_weight = h.face_md_weight, h.skin_md_weight
    skin.mom, skin.dad = h.mom_skin, h.dad_skin
    return skin
end

local function Notify(src, msg)
    TriggerClientEvent(RES .. ':notify', src, msg)
end

local function Refuse(src, msg)
    Notify(src, msg)
    TriggerClientEvent(RES .. ':saveResult', src, false, msg)
end

-- Identifiant ESX (gère aussi les multipersonnages), sinon la licence
local function GetIdentifier(src)
    local xPlayer = ESX.GetPlayerFromId(src)
    if xPlayer and xPlayer.identifier then return xPlayer.identifier end
    for _, id in ipairs(GetPlayerIdentifiers(src)) do
        if id:sub(1, 8) == 'license:' then return id:sub(9) end
    end
end

local function Clean(str, max)
    str = tostring(str or ''):gsub('^%s+', ''):gsub('%s+$', ''):gsub('%s+', ' ')
    if #str > (max or 30) then str = str:sub(1, max or 30) end
    return str
end

local NAME_MAX = 16 -- doit correspondre à VARCHAR(16) de users.firstname / users.lastname

local function ValidName(str)
    -- 2 à NAME_MAX caractères : lettres (accents compris), espaces, tirets et apostrophes
    local len = utf8.len(str) -- compte les caractères, pas les octets (accents)
    return len ~= nil and len >= 2 and len <= NAME_MAX and not str:find("[^%a%s%-'\128-\255]")
end

-- "AAAA-MM-JJ" (champ date du navigateur) -> "JJ/MM/AAAA" (format ESX)
local function FormatDate(d)
    d = tostring(d or '')
    local y, m, day = d:match('^(%d%d%d%d)%-(%d%d)%-(%d%d)$')
    if y then return ('%s/%s/%s'):format(day, m, y) end
    if d:match('^%d%d/%d%d/%d%d%d%d$') then return d end
    return nil
end

local function Capitalize(str)
    return (str:gsub("(%a)([%w\128-\255]*)", function(a, b) return a:upper() .. b:lower() end))
end

-- =====================================================================
--  ParislifeRP : chaque joueur crée son personnage SEUL.
--  Pendant la création, le joueur est mis dans sa propre « instance »
--  (routing bucket) : deux nouveaux joueurs ne se voient plus.
--  Il revient dans le monde normal (bucket 0) une fois le personnage créé.
-- =====================================================================
local CREATION_BUCKET_BASE = 50000   -- instances 50001, 50002... (une par joueur)
local inCreation = {}                -- [src] = bucket

local function PutInCreationBucket(src)
    local bucket = CREATION_BUCKET_BASE + src
    SetRoutingBucketPopulationEnabled(bucket, false) -- pas de PNJ dans l'instance
    SetPlayerRoutingBucket(src, bucket)
    inCreation[src] = bucket
end

local function LeaveCreationBucket(src)
    if not inCreation[src] then return end
    inCreation[src] = nil
    if GetPlayerPing(src) > 0 then
        SetPlayerRoutingBucket(src, 0)
    end
end

AddEventHandler('playerDropped', function()
    inCreation[source] = nil
end)

RegisterNetEvent(RES .. ':saveCharacterData', function(skinData, identity)
    local src = source
    local identifier = GetIdentifier(src)
    if not identifier then
        print(('[PRLF_creator] Identifiant introuvable pour %s'):format(src))
        return Refuse(src, "Erreur : identifiant du joueur introuvable.")
    end
    if type(skinData) ~= 'table' then return Refuse(src, "Erreur : apparence invalide.") end
    identity = type(identity) == 'table' and identity or {}
    local heritage = ExtractHeritage(skinData)
    AddSkinchangerKeys(skinData, heritage)

    -- marge large ici : un nom trop long est refusé par ValidName, jamais tronqué en silence
    local firstname = Capitalize(Clean(identity.firstname, 64))
    local lastname  = Capitalize(Clean(identity.lastname, 64))
    local dob       = FormatDate(identity.dateofbirth)
    local sex       = (identity.sex == 'f') and 'f' or 'm'

    if firstname == '' or lastname == '' or not ValidName(firstname) or not ValidName(lastname) then
        return Refuse(src, ("Prénom ou nom invalide (2 à %d lettres, sans chiffres)."):format(NAME_MAX))
    end
    if not dob then
        return Refuse(src, "Date de naissance invalide.")
    end

    local carnet = {
        nationality  = Clean(identity.nationality, 40),
        blood        = Clean(identity.blood, 5),
        allergies    = Clean(identity.allergies, 60),
        maladies     = Clean(identity.maladies, 60),
        specificites = Clean(identity.specificites, 60),
        addictions   = Clean(identity.addictions, 60),
    }
    -- ParislifeRP : seule la nationalité est obligatoire, le carnet de santé est facultatif
    if carnet.nationality == '' then
        return Refuse(src, "Choisis une nationalité.")
    end
    if carnet.blood == '' then carnet.blood = 'Inconnu' end
    for _, k in ipairs({ 'allergies', 'maladies', 'specificites', 'addictions' }) do
        if carnet[k] == '' then carnet[k] = 'Aucune' end
    end

    MySQL.update([[
        UPDATE users
        SET skin = ?, firstname = ?, lastname = ?, dateofbirth = ?, sex = ?, height = ?
        WHERE identifier = ?
    ]], { json.encode(skinData), firstname, lastname, dob, sex, Config.Utils.DefaultHeight or 180, identifier },
    function(affected)
        if not affected or affected == 0 then
            print(('[PRLF_creator] Aucune ligne users pour %s'):format(identifier))
            return Refuse(src, "Erreur lors de la sauvegarde du personnage.")
        end

        -- met à jour le joueur ESX déjà connecté
        SaveHeritage(identifier, heritage)

        local xPlayer = ESX.GetPlayerFromId(src)
        if xPlayer then
            if xPlayer.setName then xPlayer.setName(firstname .. ' ' .. lastname) end
            xPlayer.set('firstName', firstname)
            xPlayer.set('lastName', lastname)
            xPlayer.set('dateofbirth', dob)
            xPlayer.set('sex', sex)
            xPlayer.set('height', Config.Utils.DefaultHeight or 180)
        end

        MySQL.insert([[
            INSERT INTO prlf_carnet (identifier, nationality, blood, allergies, maladies, specificites, addictions)
            VALUES (?, ?, ?, ?, ?, ?, ?)
            ON DUPLICATE KEY UPDATE nationality = VALUES(nationality), blood = VALUES(blood), allergies = VALUES(allergies),
                maladies = VALUES(maladies), specificites = VALUES(specificites), addictions = VALUES(addictions)
        ]], { identifier, carnet.nationality, carnet.blood, carnet.allergies, carnet.maladies, carnet.specificites, carnet.addictions })

        Notify(src, ("Bienvenue %s %s, ton personnage est créé !"):format(firstname, lastname))
        SendCreationWebhook(src, identifier, firstname, lastname, dob, sex, carnet)
        -- PRLF_Arrivee : cadeau de bienvenue · PRLF_Core : parrainage (code parrain facultatif)
        TriggerEvent('prlf:characterCreatedServer', src, identifier, (tostring(identity.parrain or ''):match('%d+')))
        TriggerClientEvent(RES .. ':saveResult', src, true)
        TriggerClientEvent(RES .. ':creationSaved', src, {
            firstname = firstname, lastname = lastname, dateofbirth = dob, sex = sex,
            height = Config.Utils.DefaultHeight or 180,
        })
        -- retour dans le monde normal une fois le joueur téléporté à l'aéroport
        SetTimeout(2500, function() LeaveCreationBucket(src) end)
    end)
end)

-- Charge l'apparence, ou ouvre la création si le personnage n'a pas encore d'identité / de skin
RegisterNetEvent(RES .. ':requestCharacterSkin', function()
    local src = source
    local identifier = GetIdentifier(src)
    if not identifier then return end

    -- ParislifeRP : un tout nouveau joueur n'a pas encore sa ligne users à la 1re seconde :
    -- on réessaie quelques secondes au lieu d'abandonner (sinon pas de création)
    local row
    for _ = 1, 20 do
        row = MySQL.single.await('SELECT skin, firstname FROM users WHERE identifier = ?', { identifier })
        if row or GetPlayerPing(src) == 0 then break end
        Wait(500)
        identifier = GetIdentifier(src) or identifier
    end
    if not row then return end

    local hasIdentity = row.firstname and row.firstname ~= ''
    local skin = row.skin and row.skin ~= '' and json.decode(row.skin) or nil

    if skin and hasIdentity then
        -- hérédité gardée à part ; anciens persos : récupérée depuis le skin s'il l'a encore
        local hrow = MySQL.single.await('SELECT data FROM prlf_creator_heritage WHERE identifier = ?', { identifier })
        local heritage = hrow and hrow.data and json.decode(hrow.data) or nil
        if not heritage then
            heritage = ExtractHeritage(skin)
            SaveHeritage(identifier, heritage)
        end
        AddSkinchangerKeys(skin, heritage)
        LeaveCreationBucket(src)
        TriggerClientEvent(RES .. ':loadCharacterSkin', src, skin)
    else
        PutInCreationBucket(src)
        TriggerClientEvent(RES .. ':openCharacterCreation', src)
    end
end)
