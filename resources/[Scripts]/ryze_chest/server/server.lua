ESX                         = exports['es_extended']:getSharedObject()

local SAVE_FILE             = "./server/save.json"
local MAX_INTERACT_DISTANCE = 3.0
local MAX_PLACE_DISTANCE    = 3.0
local CODE_LENGTH           = 20
local CODE_ATTEMPT_COOLDOWN = 1500
local CODE_MAX_ATTEMPTS     = 5
local CODE_LOCKOUT_TIME     = 30000
local CHEST_MODEL           = `prop_ld_int_safe_01`

local PoidsVIP              = {
    diamond = 1000000,
    gold    = 500000,
    secret  = 5000000,
    secrett = 9000000,
}

-- =====================================================================
--  ParislifeRP : suppression des coffres quand le propriétaire n'a plus de VIP
-- =====================================================================
local NO_VIP_DELETE_DELAY   = 30 * 60   -- 30 minutes sans VIP => coffre supprimé (avec son contenu)
local VIP_CHECK_INTERVAL    = 5 * 60    -- vérification toutes les 5 minutes

-- Joueurs HORS LIGNE : vérification directe dans la table SQL de ryze_vip.
-- ryze_vip enregistre les VIP par compte FiveM (colonne `fivem`, ex. "fivem:123456")
-- avec une date d'expiration en secondes (colonne `expiration`).
local VIP_SQL_ACTIVE        = "SELECT 1 FROM ryze_vip WHERE fivem = ? AND expiration > ? LIMIT 1"

local function GetFiveId(src)
    for _, v in pairs(GetPlayerIdentifiers(src)) do
        if v:sub(1, 6) == "fivem:" then return v end
    end
    return nil
end

local BlacklistZones        = {
    { coords = vector3(245.617584, -385.358246, 45.152344), radius = 10.0 },
}

local function IsInBlacklistedZone(coords)
    for _, zone in ipairs(BlacklistZones) do
        if #(coords - zone.coords) <= zone.radius then
            return true
        end
    end
    return false
end

local Chests = {}

local CodeAttempts = {}

local function IsAdmin(source)
    local xPlayer = ESX.GetPlayerFromId(source)
    if not xPlayer then return false end
    local group = xPlayer.getGroup()
    return group == 'admin' or group == 'superadmin'
end

local function GetDistanceFromPlayer(source, coords)
    local ped = GetPlayerPed(source)
    if not ped or ped == 0 then return math.huge end
    local playerCoords = GetEntityCoords(ped)
    return #(playerCoords - vector3(coords.x, coords.y, coords.z))
end

local function IsValidCode(code)
    return type(code) == "string" and #code > 0 and #code <= CODE_LENGTH
end

-- ParislifeRP : les nouveaux codes sont uniquement en chiffres (4 minimum)
local function IsNumericCode(code)
    return type(code) == "string" and #code >= 4 and #code <= CODE_LENGTH and code:match("^%d+$") ~= nil
end

local function CanAttemptCode(source)
    local data = CodeAttempts[source]
    local now = GetGameTimer()

    if not data then
        data = { count = 0, lastAttempt = 0, lockedUntil = 0 }
        CodeAttempts[source] = data
    end

    if now < data.lockedUntil then
        return false, math.ceil((data.lockedUntil - now) / 1000)
    end

    if now - data.lastAttempt < CODE_ATTEMPT_COOLDOWN then
        return false, 0
    end

    return true
end

local function RegisterCodeAttempt(source, success)
    local data = CodeAttempts[source]
    if not data then return end
    local now = GetGameTimer()
    data.lastAttempt = now

    if success then
        data.count = 0
    else
        data.count = data.count + 1
        if data.count >= CODE_MAX_ATTEMPTS then
            data.lockedUntil = now + CODE_LOCKOUT_TIME
            data.count = 0
        end
    end
end

AddEventHandler('playerDropped', function()
    CodeAttempts[source] = nil
end)

local function LoadChestsFromDisk()
    local raw = LoadResourceFile(GetCurrentResourceName(), SAVE_FILE)
    local ok, decoded = pcall(json.decode, raw or "[]")

    if not ok or type(decoded) ~= "table" then
        print("^1[Ryze-Chest] save.json illisible ou corrompu, démarrage avec 0 coffre.^0")
        return {}
    end

    local byId = {}
    for _, v in pairs(decoded) do
        if v and v.id and v.Coords then
            byId[v.id] = v
        end
    end
    return byId
end

local function PersistChests()
    local arr = {}
    for id, chest in pairs(Chests) do
        arr[#arr + 1] = {
            id     = chest.id,
            Coords = chest.Coords,
            owner  = chest.owner,
            slots  = chest.slots,
            weight = chest.weight,
            code   = chest.code,
            vip    = chest.vip,
            noVipSince = chest.noVipSince, -- date (os.time) à laquelle le VIP a été perdu
            ownerFivem = chest.ownerFivem, -- compte FiveM du propriétaire (pour vérifier le VIP hors ligne)
        }
    end
    SaveResourceFile(GetCurrentResourceName(), SAVE_FILE, json.encode(arr, { indent = true }), -1)
end

local function RebuildPublicChestList()
    local public = {}
    for id, chest in pairs(Chests) do
        public[id] = { id = id, coords = chest.Coords }
    end
    GlobalState.ryzeChests = public
end

function CreateChestEntity(chest)
    Citizen.CreateThread(function()
        local c = chest.Coords
        local obj = CreateObjectNoOffset(CHEST_MODEL, c.x, c.y, c.z, true, false, false)

        while not DoesEntityExist(obj) do
            Citizen.Wait(10)
        end

        SetEntityRotation(obj, 0.0, 0.0, c.h, 2, 1)
        FreezeEntityPosition(obj, true)

        Entity(obj).state:set('ryze_chestId', chest.id, true)

        chest.entity     = obj
        chest.netId      = NetworkGetNetworkIdFromEntity(obj)
        Chests[chest.id] = chest

        RebuildPublicChestList()
    end)
end

local function DeleteChestEntity(chest)
    if chest.entity and DoesEntityExist(chest.entity) then
        DeleteEntity(chest.entity)
    end
end

AddEventHandler('onResourceStart', function(resourceName)
    if GetCurrentResourceName() ~= resourceName then return end

    Chests = LoadChestsFromDisk()

    local count = 0
    for _, chest in pairs(Chests) do
        CreateChestEntity(chest)
        count = count + 1
    end

    print(("[Ryze-Chest] %d coffre(s) chargé(s) depuis save.json."):format(count))
end)

AddEventHandler('onResourceStop', function(resourceName)
    if GetCurrentResourceName() ~= resourceName then return end

    for _, chest in pairs(Chests) do
        DeleteChestEntity(chest)
    end
end)

Citizen.CreateThread(function()
    while true do
        Citizen.Wait(30000)

        local recreated = 0
        for _, chest in pairs(Chests) do
            if not chest.entity or not DoesEntityExist(chest.entity) then
                CreateChestEntity(chest)
                recreated = recreated + 1
                Citizen.Wait(100)
            end
        end

        if recreated > 0 then
            print(("[Ryze-Chest] %d coffre(s) recréé(s) après disparition."):format(recreated))
        end
    end
end)

lib.callback.register('ryze_chest:addChest', function(source, heading, code)
    local src = source
    local xPlayer = ESX.GetPlayerFromId(src)
    if not xPlayer then return false, "Erreur." end

    if not IsNumericCode(code) then
        return false, "Code invalide : 4 chiffres minimum, sans lettres."
    end

    -- ParislifeRP : un seul coffre par joueur ET par compte FiveM
    -- (sinon un même joueur pouvait en poser un avec chaque licence Rockstar)
    local myFivem = GetFiveId(src)
    for _, chest in pairs(Chests) do
        if chest.owner == xPlayer.identifier or (myFivem and chest.ownerFivem == myFivem) then
            return false, "Vous avez déjà un coffre !"
        end
    end

    local ped = GetPlayerPed(src)
    local coords = GetEntityCoords(ped)
    local finalHeading = tonumber(heading) or GetEntityHeading(ped)

    if IsInBlacklistedZone(coords) then
        return false, "Zone protégée : impossible de placer un coffre ici."
    end

    local vip = exports.ryze_vip:GetVip(src)
    if not vip or not vip.type or vip.type == "aucun" then
        return false, "Vous devez avoir un VIP actif pour poser un coffre."
    end

    local newId = ("chest_%s_%d"):format(xPlayer.identifier, math.random(100000, 999999))

    local chest = {
        id     = newId,
        Coords = { x = coords.x, y = coords.y, z = coords.z, h = finalHeading },
        owner  = xPlayer.identifier,
        slots  = 50,
        weight = 5000,
        code   = code,
        vip    = vip.type,
        ownerFivem = GetFiveId(src),
    }

    exports.ox_inventory:RegisterStash(chest.id, "Coffre", chest.slots, chest.weight)

    CreateChestEntity(chest)
    PersistChests()

    SendWebhook("chest_create", "Création de coffre", "Nouveau coffre VIP créé", 16711680, {
        { name = "Joueur",   value = ("%s (%s)"):format(xPlayer.getName(), xPlayer.identifier), inline = true },
        { name = "Type VIP", value = chest.vip,                                                 inline = true },
        { name = "Position", value = json.encode(chest.Coords),                                 inline = false },
        { name = "Code",     value = chest.code,                                                inline = false }
    })
    print(("[Ryze-Chest] Le joueur %s (%s) a créé le coffre %s en %s"):format(xPlayer.getName(), xPlayer.identifier,
        chest.id, json.encode(chest.Coords)))

    return true, "Coffre ajouté avec succès à votre position !\nSi accès impossible : Déco/Reco."
end)

lib.callback.register('ryze_chest:checkCode', function(source, id, code)
    local src = source
    local xPlayer = ESX.GetPlayerFromId(src)
    if not xPlayer then return false, "Erreur." end

    local chest = Chests[id]
    if not chest then
        return false, "Coffre introuvable !"
    end

    local canAttempt, waitSeconds = CanAttemptCode(src)
    if not canAttempt then
        if waitSeconds and waitSeconds > 0 then
            return false, ("Trop de tentatives, réessayez dans %ds."):format(waitSeconds)
        end
        return false -- cooldown court : pas de message pour éviter le spam de notif
    end

    if GetDistanceFromPlayer(src, chest.Coords) > MAX_INTERACT_DISTANCE then
        return false, "Vous êtes trop loin du coffre !"
    end

    if not IsValidCode(code) or code ~= chest.code then
        RegisterCodeAttempt(src, false)
        print(("[Ryze-Chest] Le joueur %s (%s) a échoué à ouvrir le coffre %s (Code incorrect: %s)"):format(
        xPlayer.getName(), xPlayer.identifier, chest.id, code))
        return false, "Code incorrect."
    end

    RegisterCodeAttempt(src, true)

    if chest.noVipSince and xPlayer.identifier ~= chest.owner then
        return false, "Ce coffre est verrouillé : son propriétaire n'a plus de VIP."
    end

    if xPlayer.identifier == chest.owner then
        local vipCheck = exports.ryze_vip:GetVip(src)
        local newVip = (vipCheck and vipCheck.type) or "aucun"

        if newVip ~= chest.vip then
            chest.vip = newVip
            PersistChests()
        end

        -- Sans VIP : coffre inaccessible (même s'il était déjà marqué « aucun ») et suppression dans 30 min
        if newVip == "aucun" then
            if not chest.noVipSince then
                chest.noVipSince = os.time()
                PersistChests()
            end
            local left = math.max(0, NO_VIP_DELETE_DELAY - (os.time() - chest.noVipSince))
            return false, ("Vous n'avez plus de VIP : votre coffre sera supprimé dans %d min, avec son contenu."):format(math.ceil(left / 60))
        elseif chest.noVipSince then
            chest.noVipSince = nil
            PersistChests()
        end
    end

    local weight = PoidsVIP[chest.vip] or 500000

    exports.ox_inventory:RegisterStash(chest.id, "Coffre VIP: " .. (chest.vip or "gold"), chest.slots or 50, weight)
    exports.ox_inventory:forceOpenInventory(src, 'stash', chest.id)

    SendWebhook("chest_open", "Ouverture de coffre", "Un joueur a ouvert son coffre", 65280, {
        { name = "Joueur",    value = ("%s (%s)"):format(xPlayer.getName(), xPlayer.identifier), inline = true },
        { name = "ID Coffre", value = chest.id,                                                  inline = true },
        { name = "Position",  value = json.encode(chest.Coords),                                 inline = false },
    })
    print(("[Ryze-Chest] Le joueur %s (%s) a ouvert le coffre %s"):format(xPlayer.getName(), xPlayer.identifier, chest
    .id))

    return true
end)

lib.callback.register('ryze_chest:pickupChest', function(source, id)
    local src = source
    local xPlayer = ESX.GetPlayerFromId(src)
    if not xPlayer then return false, "Erreur." end

    local chest = Chests[id]
    if not chest then return false, "Coffre introuvable." end

    if chest.owner ~= xPlayer.identifier then
        return false, "Vous n'êtes pas propriétaire de ce coffre !"
    end

    if GetDistanceFromPlayer(src, chest.Coords) > MAX_INTERACT_DISTANCE then
        return false, "Vous êtes trop loin du coffre !"
    end

    local inventory = exports.ox_inventory:GetInventoryItems(chest.id, false)

    if inventory == nil then
        return false, "Merci de patienter, synchronisation en cours..."
    end

    if #inventory > 0 then
        return false, "Votre coffre possède encore des objets !"
    end

    local netId = chest.netId
    DeleteChestEntity(chest)
    Chests[id] = nil
    PersistChests()
    RebuildPublicChestList()

    TriggerClientEvent("ryze_chest:deleteCoffre", -1, netId)

    SendWebhook("chest_delete", "Suppression de coffre", "Un joueur a récupéré son coffre", 16711680, {
        { name = "Joueur",    value = ("%s (%s)"):format(xPlayer.getName(), xPlayer.identifier), inline = true },
        { name = "ID Coffre", value = chest.id,                                                  inline = true },
        { name = "Position",  value = json.encode(chest.Coords),                                 inline = false },
    })
    print(("[Ryze-Chest] Le joueur %s (%s) a ramassé le coffre %s"):format(xPlayer.getName(), xPlayer.identifier,
        chest.id))

    return true
end)


RegisterCommand("ryzeChestDev", function(source)
    if not IsAdmin(source) then return end

    local list = {}
    for id, chest in pairs(Chests) do
        local xTarget = ESX.GetPlayerFromIdentifier(chest.owner)
        list[id] = {
            id        = chest.id,
            Coords    = chest.Coords,
            owner     = chest.owner,
            vip       = chest.vip,
            code      = chest.code,
            connected = xTarget ~= nil,
        }
    end

    TriggerClientEvent("ryze_chest:dev", source, list)
end, false)


RegisterCommand("ryzeChest", function(source, args, rawCommand)
    if source ~= 0 then return end

    if not args[1] then return end

    if args[1] == "findById" then
        local chestId = args[2]

        if not chestId then return end

        local chest = Chests[chestId]
        if not chest then return end

        local xTarget = ESX.GetPlayerFromIdentifier(chest.owner)

        print("[Ryze-Chest] Coffre: ")
        print("\tID: " .. chest.id)
        print("\tOwner: " .. chest.owner)
        print("\tOwner Online: " .. (xTarget and "Yes" or "No"))
        print("\tVIP: " .. chest.vip)
        print("\tCode: " .. chest.code)
        print("\tCoords: " .. json.encode(chest.Coords))

        local inventory = exports.ox_inventory:GetInventoryItems(chest.id, false)
        print("\tItems: " .. #inventory)
        for k, v in pairs(inventory) do
            print("\t\tItem: " ..
            v.name .. " x" .. v.count .. (v.metadata and "\tMetadata: " .. json.encode(v.metadata) or ""))
        end
    elseif args[1] == "findByOwner" then
        local owner = args[2]

        if not owner then return end

        for id, chest in pairs(Chests) do
            if chest.owner == owner then
                local xTarget = ESX.GetPlayerFromIdentifier(chest.owner)
                print("[Ryze-Chest] Coffre: ")
                print("\tID: " .. chest.id)
                print("\tOwner: " .. chest.owner)
                print("\tOwner Online: " .. (xTarget and "Yes" or "No"))
                print("\tVIP: " .. chest.vip)
                print("\tCode: " .. chest.code)
                print("\tCoords: " .. json.encode(chest.Coords))

                local inventory = exports.ox_inventory:GetInventoryItems(chest.id, false)
                print("\tItems: " .. #inventory)
                for k, v in pairs(inventory) do
                    print("\t\tItem: " ..
                    v.name .. " x" .. v.count .. (v.metadata and "\tMetadata: " .. json.encode(v.metadata) or "\t"))
                end
            end
        end
    end
end)


lib.callback.register('ryze_chest:adminDeleteChest', function(source, id)
    local src = source
    if not IsAdmin(src) then
        return false, "Vous n'avez pas la permission !"
    end

    local chest = Chests[id]
    if not chest then return false, "Coffre introuvable." end

    DeleteChestEntity(chest)
    Chests[id] = nil
    PersistChests()
    RebuildPublicChestList()

    TriggerClientEvent("ryze_chest:deleteCoffre", -1, chest.netId)

    SendWebhook("chest_admin", "Suppression manuelle", ("Coffre %s supprimé par %s"):format(id, GetPlayerName(src)),
        16711680)
    print(("[Ryze-Chest] Le coffre %s a été supprimé par %s"):format(id, GetPlayerName(src)))

    return true, "Le coffre a été supprimé !"
end)

lib.callback.register('ryze_chest:adminChangeCode', function(source, chestId, newCode)
    local src = source
    if not IsAdmin(src) then
        return false, "Vous n'avez pas la permission !"
    end

    if not IsValidCode(newCode) then
        return false, "Code invalide."
    end

    local chest = Chests[chestId]
    if not chest then
        return false, "Coffre introuvable !"
    end

    chest.code = newCode
    PersistChests()

    SendWebhook("chest_admin", "Changement de code",
        ("Code du coffre %s modifié par %s"):format(chestId, GetPlayerName(src)), 65280)
    print(("[Ryze-Chest] Le code du coffre %s a été modifié par %s"):format(chestId, GetPlayerName(src)))

    return true, "Code mis à jour."
end)


-- =====================================================================
--  ParislifeRP : coffres des joueurs sans VIP -> supprimés après 30 min
-- =====================================================================
-- Renvoie true (VIP actif), false (pas de VIP) ou nil (impossible à savoir)
local function OwnerHasVip(chest)
    local identifier = chest.owner
    local xPlayer = ESX.GetPlayerFromIdentifier(identifier)
    if xPlayer then
        local ok, vip = pcall(function() return exports.ryze_vip:GetVip(xPlayer.source) end)
        if not ok then return nil end
        return (vip and vip.type and vip.type ~= "aucun") and true or false
    end

    if VIP_SQL_ACTIVE and MySQL and chest.ownerFivem then
        local ok, row = pcall(MySQL.scalar.await, VIP_SQL_ACTIVE, { chest.ownerFivem, os.time() })
        if not ok then
            print(("^1[Ryze-Chest] Erreur SQL VIP : %s^0"):format(tostring(row)))
            return nil
        end
        return row ~= nil
    end

    return nil -- hors ligne et pas de requête SQL : on ne sait pas
end

local function DeleteChestNoVip(id, chest)
    -- vide l'inventaire du coffre puis supprime le coffre
    pcall(function() exports.ox_inventory:ClearInventory(chest.id) end)

    local netId = chest.netId
    DeleteChestEntity(chest)
    Chests[id] = nil
    PersistChests()
    RebuildPublicChestList()
    TriggerClientEvent("ryze_chest:deleteCoffre", -1, netId)

    SendWebhook("chest_delete", "Suppression automatique", "Coffre supprimé : propriétaire sans VIP depuis 30 min", 16711680, {
        { name = "Propriétaire", value = tostring(chest.owner),        inline = true },
        { name = "ID Coffre",    value = tostring(chest.id),           inline = true },
        { name = "Position",     value = json.encode(chest.Coords),    inline = false },
    })
    print(("[Ryze-Chest] Coffre %s de %s supprimé (plus de VIP depuis 30 min)."):format(chest.id, chest.owner))
end

local function CheckChestsVip()
    local now, changed = os.time(), false
    for id, chest in pairs(Chests) do
        local hasVip = OwnerHasVip(chest)

        if hasVip == true then
            if chest.noVipSince then
                chest.noVipSince = nil
                changed = true
            end
        elseif hasVip == false then
            if not chest.noVipSince then
                chest.noVipSince = now
                chest.vip = "aucun"
                changed = true
                local xOwner = ESX.GetPlayerFromIdentifier(chest.owner)
                if xOwner then
                    TriggerClientEvent('ryze_chest:notify', xOwner.source,
                        "Vous n'avez plus de VIP : votre coffre sera supprimé dans 30 min, avec son contenu.")
                end
            end
        end
        -- hasVip == nil (hors ligne, pas de SQL) : le compte à rebours déjà lancé continue

        if Chests[id] and chest.noVipSince and now - chest.noVipSince >= NO_VIP_DELETE_DELAY then
            DeleteChestNoVip(id, chest)
            changed = false -- déjà sauvegardé
        end
        Wait(0)
    end
    if changed then PersistChests() end
end

CreateThread(function()
    Wait(60 * 1000) -- laisse le temps aux coffres et à ryze_vip de démarrer
    while true do
        CheckChestsVip()
        Wait(VIP_CHECK_INTERVAL * 1000)
    end
end)

-- Les anciens coffres n'ont pas le compte FiveM du propriétaire : on l'enregistre
-- à sa prochaine connexion, pour pouvoir ensuite vérifier son VIP même hors ligne.
AddEventHandler('esx:playerLoaded', function(src, xPlayer)
    if not xPlayer then return end
    local fivem = GetFiveId(src)
    if not fivem then return end
    local changed = false
    for _, chest in pairs(Chests) do
        if chest.owner == xPlayer.identifier and chest.ownerFivem ~= fivem then
            chest.ownerFivem = fivem
            changed = true
        end
    end
    if changed then PersistChests() end
end)


-- =====================================================================
--  ParislifeRP : anciens codes avec des lettres -> le propriétaire choisit
--  un nouveau code en chiffres (définitif). Il est reconnu par son identifiant,
--  il n'a donc pas besoin de retaper son ancien code.
-- =====================================================================
lib.callback.register('ryze_chest:ownerNeedsNewCode', function(source, id)
    local xPlayer = ESX.GetPlayerFromId(source)
    local chest = Chests[id]
    if not xPlayer or not chest or chest.owner ~= xPlayer.identifier then return false end
    return type(chest.code) == "string" and chest.code:match("^%d+$") == nil
end)

lib.callback.register('ryze_chest:ownerChangeCode', function(source, id, newCode)
    local src = source
    local xPlayer = ESX.GetPlayerFromId(src)
    local chest = Chests[id]
    if not xPlayer or not chest then return false, "Coffre introuvable." end
    if chest.owner ~= xPlayer.identifier then return false, "Ce coffre ne vous appartient pas." end
    if not IsNumericCode(newCode) then return false, "Code invalide : 4 chiffres minimum, sans lettres." end

    -- même distance que pour l'ouvrir
    local ped = GetPlayerPed(src)
    if chest.Coords and #(GetEntityCoords(ped) - vector3(chest.Coords.x, chest.Coords.y, chest.Coords.z)) > 5.0 then
        return false, "Vous êtes trop loin du coffre."
    end

    chest.code = newCode
    PersistChests()

    SendWebhook("chest_code", "Nouveau code (ancien code à lettres)",
        ("%s a remplacé l'ancien code de son coffre %s par un code en chiffres."):format(GetPlayerName(src), id), 3447003)
    return true, "Nouveau code enregistré."
end)
