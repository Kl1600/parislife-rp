-- ============================================================
-- WolfAdmin - Avis staff après un report (étoiles sur 5, NUI)
-- ============================================================
-- Flux :
--   1. Un staff prend le report  -> on mémorise ses infos (ReportRating_SetTaker)
--   2. Le report est fermé       -> ReportRating_Request ouvre la fenêtre chez le joueur
--   3. Le joueur note (ou passe) -> WolfAdmin:rating:submit / WolfAdmin:rating:skip
--   4. L'avis est enregistré en base et envoyé dans le salon #avis-staff
--
-- Sécurité : le serveur garde une "demande en attente" par joueur. Un avis
-- n'est accepté que s'il correspond à une demande réelle, non expirée, et
-- une seule fois. Le client ne choisit jamais quel staff il note.

local pendingRatings = {} -- [playerSrc] = { ...infos du report... }
local awaitingImage = {}  -- [playerSrc] = avis envoyé, en attente de la capture (mode 2 messages)
local awaitingPost = {}   -- [playerSrc] = message confié à la NUI (mode 1 message)
local warnedWebhook = false


local function cfg()
    return WolfAdmin.ReportRating or {}
end

-- Mode « un seul message » activé par défaut (même si la ligne manque dans la config)
local function singleMode()
    return cfg().singleMessage ~= false
end

local function ensureRatingsTable()
    MySQL.Async.execute([[
        CREATE TABLE IF NOT EXISTS wolfadmin_staff_ratings (
            id INT NOT NULL AUTO_INCREMENT,
            staff_identifier VARCHAR(60) NOT NULL,
            staff_name VARCHAR(100) DEFAULT '',
            player_identifier VARCHAR(60) NOT NULL,
            player_name VARCHAR(100) DEFAULT '',
            stars TINYINT NOT NULL,
            comment VARCHAR(255) DEFAULT NULL,
            report_reason VARCHAR(255) DEFAULT NULL,
            created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
            PRIMARY KEY (id),
            KEY staff_identifier (staff_identifier)
        ) ENGINE=InnoDB
    ]], {})
end

MySQL.ready(function()
    ensureRatingsTable()
    local c = WolfAdmin.ReportRating or {}
    print(("^2[WolfAdmin] ^0Avis staff v3 : %s, capture %s"):format(
        c.singleMessage ~= false and "un seul message" or "2 messages (salon de stockage)",
        c.screenshot and "activée" or "désactivée"))
end)

-- ------------------------------------------------------------
-- Utilitaires
-- ------------------------------------------------------------
local function trim(str)
    return (str:gsub("^%s+", ""):gsub("%s+$", ""))
end

local function getSourceFromIdentifier(identifier)
    if not identifier then return nil end
    local xPlayer = ESX.GetPlayerFromIdentifier(identifier)
    return xPlayer and xPlayer.source or nil
end

local function getIdentifierOfType(src, idType)
    if not src then return nil end
    for _, id in ipairs(GetPlayerIdentifiers(src) or {}) do
        if id:sub(1, #idType + 1) == idType .. ":" then
            return id:sub(#idType + 2)
        end
    end
    return nil
end

-- Retire les codes couleur GTA (~r~) et FiveM (^1) d'un texte
local function stripColors(str)
    return (tostring(str or ""):gsub("~[%a_]~", ""):gsub("%^%d", ""))
end

-- Prénom Nom RP (ESX)
local function getRpName(xPlayer)
    if not xPlayer then return nil end
    local first = xPlayer.get and (xPlayer.get("firstName") or xPlayer.get("firstname")) or nil
    local last = xPlayer.get and (xPlayer.get("lastName") or xPlayer.get("lastname")) or nil
    if (first and first ~= "") or (last and last ~= "") then
        return trim(("%s %s"):format(first or "", last or ""))
    end
    if xPlayer.getName then
        local ok, name = pcall(xPlayer.getName)
        if ok and name and name ~= "" then return name end
    end
    return nil
end

-- Grade staff (label du rang Wolf Admin, sinon groupe ESX)
local function getStaffGrade(src, xPlayer)
    local group
    if Splayer and Splayer.get then
        local ok, data = pcall(Splayer.get, Splayer, src)
        if ok and data and data.group then group = data.group end
    end
    if not group and xPlayer and xPlayer.getGroup then
        local ok, g = pcall(xPlayer.getGroup)
        if ok then group = g end
    end
    if not group then return nil, nil end

    local rank = Sperm_data and Sperm_data[group]
    local label = rank and rank.label
    if label and label ~= "" then return stripColors(label), group end
    return group, group
end

-- Photo des infos d'un joueur à un instant T (il peut se déconnecter ensuite)
local function snapshot(src)
    if not src then return {} end
    local xPlayer = ESX.GetPlayerFromId(src)
    local grade, group = getStaffGrade(src, xPlayer)
    return {
        src = src,
        name = GetPlayerName(src) or "Inconnu",
        rpName = getRpName(xPlayer),
        grade = grade,
        group = group,
        identifier = xPlayer and xPlayer.identifier or nil,
        discord = getIdentifierOfType(src, "discord"),
        license = getIdentifierOfType(src, "license"),
    }
end

local function formatDuration(seconds)
    if not seconds or seconds < 0 then return "?" end
    local h = math.floor(seconds / 3600)
    local m = math.floor((seconds % 3600) / 60)
    local s = seconds % 60
    if h > 0 then return ("%d h %02d min"):format(h, m) end
    if m > 0 then return ("%d min %02d s"):format(m, s) end
    return ("%d s"):format(s)
end

local function starsLine(stars)
    return string.rep("★", stars) .. string.rep("☆", 5 - stars)
end

-- Webhook où la NUI dépose la capture (salon de stockage, pas #avis-staff)
local function getImageWebhook()
    local url = cfg().imageWebhook
    if type(url) ~= "string" or not url:find("^https://") then
        url = WolfAdmin.screenshot
    end
    if type(url) ~= "string" or not url:find("^https://") then return nil end
    return url .. (url:find("?", 1, true) and "&" or "?") .. "wait=true"
end

local function isDiscordCdnUrl(url)
    return type(url) == "string" and #url < 2000
        and (url:find("^https://cdn%.discordapp%.com/attachments/")
            or url:find("^https://media%.discordapp%.net/attachments/")) ~= nil
end

local function getWebhook()
    local url = cfg().webhook
    if type(url) == "string" and url:find("^https://") then
        return url
    end
    if not warnedWebhook then
        warnedWebhook = true
        print("^3[WolfAdmin] ^0Webhook avis-staff non configuré (WolfAdmin.ReportRating.webhook), "
            .. "utilisation du webhook des reports à la place.")
    end
    return WolfAdmin.Webhook and WolfAdmin.Webhook["deleteVeh"] or nil
end

local function postJson(url, payload, cb)
    PerformHttpRequest(url, function(status)
        if cb then cb(status) end
    end, "POST", json.encode(payload), { ["Content-Type"] = "application/json" })
end

-- Grades masqués (ex. Fonda) : grade affiché « Inconnu » (en jeu et sur Discord)
local function isHiddenStaff(staff)
    local hidden = cfg().hiddenGrades or {}
    return staff and staff.group and hidden[staff.group] == true or false
end

local function displayGrade(staff)
    if isHiddenStaff(staff) then return "Inconnu" end
    return staff and staff.grade or "Inconnu"
end

-- Grade affichable d'un staff (utilisé aussi par le menu de prison)
function WolfAdmin_GetStaffGradeLabel(src)
    if not src or src == 0 then return "Console" end
    local xPlayer = ESX.GetPlayerFromId(src)
    local grade, group = getStaffGrade(src, xPlayer)
    return displayGrade({ grade = grade, group = group })
end

local function mention(discordId)
    return discordId and ("<@%s>"):format(discordId) or "*(Discord non lié)*"
end

local function oneLine(str, max)
    str = tostring(str or ""):gsub("[\r\n]+", " ")
    if #str > max then str = str:sub(1, max) .. "..." end
    return str
end

-- Message texte simple (pas d'embed) dans #avis-staff
local function sendMessage(content, pings)
    local url = getWebhook()
    if not url then return end
    local c = cfg()

    local payload = {
        username = c.webhookName or "Avis Staff",
        content = content:sub(1, 2000), -- limite Discord
    }
    if pings and #pings > 0 then
        payload.allowed_mentions = { users = pings } -- ne ping que le joueur et le staff
    end
    if c.webhookAvatar and c.webhookAvatar ~= "" then
        payload.avatar_url = c.webhookAvatar
    end

    postJson(url, payload, function(status)
        if status and (status < 200 or status >= 300) then
            print(("^1[WolfAdmin] ^0Webhook avis-staff : erreur HTTP %s"):format(tostring(status)))
        end
    end)
end

-- Log facultatif quand aucun avis n'est laissé
local function logNoRating(p, why)
    if not cfg().logSkipped then return end
    sendMessage(("Aucun avis laissé par **%s** pour **%s %s** (%s)."):format(
        p.player.rpName or p.player.name or "Inconnu", displayGrade(p.staff), p.staff.name or "Inconnu", why))
end

-- ------------------------------------------------------------
-- Hooks appelés depuis server/sv/main.lua
-- ------------------------------------------------------------

-- Un staff prend le report en charge
function ReportRating_SetTaker(report, staffSrc)
    if not report or not staffSrc then return end
    local s = snapshot(staffSrc)
    report.TakenByIdentifier = s.identifier
    report.TakenBySrc = staffSrc
    report.TakenBySnapshot = s
    report.TakenAt = os.time()
end

-- Le report est fermé/supprimé
function ReportRating_Request(report, closerSrc)
    local c = cfg()
    if not c.enabled or not report then return end

    local closer = snapshot(closerSrc)
    local staff

    if report.IsTaken and report.TakenByIdentifier then
        staff = report.TakenBySnapshot or { identifier = report.TakenByIdentifier, name = report.TakenBy }
    elseif not c.onlyIfTaken and closer.identifier then
        staff = closer
    end

    if not staff or not staff.identifier then return end

    -- Le joueur a pu se reconnecter depuis son report : on repart de son identifier
    local playerSrc = getSourceFromIdentifier(report.identifier)
    if not playerSrc then return end

    local selfRating = report.identifier == staff.identifier
    if selfRating and not c.allowSelfRating then return end

    local timeout = tonumber(c.timeout) or 90
    local openDelay = tonumber(c.openDelay) or 0
    local now = os.time()

    local pending = {
        staff = staff,
        player = snapshot(playerSrc),
        closer = closer,
        reason = report.raison or "",
        reportDate = report.date,
        reportTime = report.timestamp or now,
        takenAt = report.TakenAt,
        closedAt = now,
        selfRating = selfRating,
        hidden = isHiddenStaff(staff),
        -- petite marge pour absorber le délai d'ouverture et la latence
        expires = now + timeout + math.ceil(openDelay / 1000) + 10,
    }
    pendingRatings[playerSrc] = pending

    SetTimeout(openDelay, function()
        if pendingRatings[playerSrc] ~= pending then return end
        TriggerClientEvent("WolfAdmin:rating:open", playerSrc, {
            staffName = staff.name or "Staff",
            staffGrade = displayGrade(staff),
            reason = pending.reason,
            timeout = timeout,
            commentMaxLength = tonumber(c.commentMaxLength) or 0,
            imageWebhook = (c.screenshot and not singleMode()) and getImageWebhook() or nil,
        })
    end)

    -- Nettoyage si le client ne répond jamais
    SetTimeout((pending.expires - now + 5) * 1000, function()
        if pendingRatings[playerSrc] == pending then
            pendingRatings[playerSrc] = nil
            logNoRating(pending, "délai expiré")
        end
    end)
end

-- ------------------------------------------------------------
-- Réponses du joueur
-- ------------------------------------------------------------
-- Envoi final dans #avis-staff (avec la capture si elle est arrivée)
-- Texte du message #avis-staff (sans la capture)
local function buildContent(p, row)
    local r = p.result
    local stars, comment = r.stars, r.comment
    local player = r.playerNow or p.player
    local playerDiscord = player.discord or p.player.discord
    local staffDiscord = p.staff.discord

    local lines = {
        ("## ⭐ Nouvel avis staff : %s (%d/5)"):format(starsLine(stars), stars),
        "",
        ("👤 **Joueur :** %s %s"):format(player.rpName or p.player.rpName or player.name or "Inconnu", mention(playerDiscord)),
        ("🎖️ **Staff en charge :** %s %s %s"):format(displayGrade(p.staff), p.staff.name or "Inconnu", mention(staffDiscord)),
        ("📝 **Raison du report :** %s"):format(p.reason ~= "" and oneLine(p.reason, 300) or "Non précisée"),
    }

    if comment then
        lines[#lines + 1] = "💬 **Commentaire :**"
        lines[#lines + 1] = "> " .. comment:gsub("\n", "\n> ")
    else
        lines[#lines + 1] = "💬 **Commentaire :** aucun"
    end

    lines[#lines + 1] = ("-# Pris en charge après %s | Durée totale %s | Moyenne du staff %.1f/5 (%d avis)%s"):format(
        p.takenAt and formatDuration(p.takenAt - p.reportTime) or "?",
        formatDuration(p.closedAt - p.reportTime),
        tonumber(row.avg_stars) or stars, tonumber(row.total) or 1,
        p.selfRating and " | Auto-évaluation" or "")

    lines[#lines + 1] = ""
    lines[#lines + 1] = ("Merci pour ton avis sur l'équipe staff, cela aide beaucoup au développement du serveur ! 💙")
        :format(mention(playerDiscord))

    local pings = {}
    if playerDiscord then pings[#pings + 1] = playerDiscord end
    if staffDiscord and staffDiscord ~= playerDiscord then pings[#pings + 1] = staffDiscord end

    return table.concat(lines, "\n"), pings
end

-- Secours : message texte envoyé par le serveur, sans image
local function sendTextFallback(content, pings, why)
    sendMessage(content .. "\n-# 📸 Capture : " .. (why or "non reçue"), pings)
end

-- Envoi final dans #avis-staff
local function finalizeRating(p)
    local r = p.result
    if not r or p.done then return end
    p.done = true
    if awaitingImage[r.src] == p then awaitingImage[r.src] = nil end

    local c = cfg()

    MySQL.Async.fetchAll(
        "SELECT ROUND(AVG(stars), 1) AS avg_stars, COUNT(*) AS total FROM wolfadmin_staff_ratings WHERE staff_identifier = ?",
        { p.staff.identifier },
        function(rows)
            local content, pings = buildContent(p, rows and rows[1] or {})

            if not c.screenshot then
                return sendMessage(content, pings)
            end

            -- Mode 1 message : la NUI publie le texte + la capture en pièce jointe
            if singleMode() then
                if not GetPlayerName(r.src) then
                    return sendTextFallback(content, pings, "joueur déconnecté")
                end
                local job = { p = p, content = content, pings = pings }
                awaitingPost[r.src] = job
                TriggerClientEvent("WolfAdmin:rating:post", r.src, {
                    webhook = getWebhook(),
                    content = content:sub(1, 2000),
                    pings = pings,
                    username = c.webhookName or "Avis Staff",
                    avatar = (c.webhookAvatar ~= "" and c.webhookAvatar) or nil,
                })
                SetTimeout((tonumber(c.screenshotWait) or 10) * 1000, function()
                    if awaitingPost[r.src] == job then
                        awaitingPost[r.src] = nil
                        sendTextFallback(content, pings, "délai dépassé")
                    end
                end)
                return
            end

            -- Mode 2 messages : lien de la capture déposée sur le webhook de stockage
            if p.imageUrl then
                sendMessage(content .. "\n" .. p.imageUrl, pings)
            else
                sendTextFallback(content, pings, p.imageError)
            end
        end
    )
end

-- Résultat de la publication faite par la NUI (mode 1 message)
RegisterNetEvent("WolfAdmin:rating:posted", function(ok, errorText)
    local src = source
    local job = awaitingPost[src]
    if not job then return end
    awaitingPost[src] = nil

    if ok ~= true then
        print(("^3[WolfAdmin] ^0Publication de l'avis par la NUI échouée (%s) : %s"):format(
            GetPlayerName(src) or src, tostring(errorText)))
        sendTextFallback(job.content, job.pings, "échec de l'envoi de l'image")
    end
end)

exports["wolf-admin"]:GetAllPlayer("WolfAdmin:rating:submit", function(source, stars, comment)
    local src = source
    local p = pendingRatings[src]
    if not p then return end
    pendingRatings[src] = nil -- usage unique, même si la suite échoue

    if os.time() > p.expires then return end

    stars = math.floor(tonumber(stars) or 0)
    if stars < 1 or stars > 5 then return end

    local c = cfg()
    local maxLen = tonumber(c.commentMaxLength) or 0
    if type(comment) ~= "string" or maxLen <= 0 then
        comment = nil
    else
        comment = trim(comment)
        if #comment == 0 then
            comment = nil
        elseif #comment > maxLen then
            comment = comment:sub(1, maxLen)
        end
    end

    local playerNow = snapshot(src)
    p.result = { src = src, stars = stars, comment = comment, playerNow = playerNow }

    MySQL.Async.execute(
        "INSERT INTO wolfadmin_staff_ratings (staff_identifier, staff_name, player_identifier, player_name, stars, comment, report_reason) VALUES (?, ?, ?, ?, ?, ?, ?)",
        {
            p.staff.identifier, p.staff.name or "", p.player.identifier or "",
            playerNow.name, stars, comment, p.reason:sub(1, 255)
        }
    )

    if c.notifyStaff then
        local staffSrc = getSourceFromIdentifier(p.staff.identifier)
        if staffSrc then
            TriggerClientEvent('WolfAdmin:notify', staffSrc,
                ("~b~%s ~w~Nouvel avis reçu : ~b~%d/5"):format(starsLine(stars), stars))
        end
    end

    -- La capture voyage à part (événement latent) : elle peut arriver avant ou après l'avis
    if c.screenshot and not singleMode() and not p.imageUrl and not p.imageError then
        awaitingImage[src] = p
        SetTimeout((tonumber(c.screenshotWait) or 10) * 1000, function()
            if awaitingImage[src] == p then finalizeRating(p) end
        end)
    else
        finalizeRating(p)
    end
end)

-- Réception du lien de la capture (déposée par la NUI sur le webhook de stockage)
RegisterNetEvent("WolfAdmin:rating:image", function(imageUrl, errorText)
    local src = source
    if not cfg().screenshot then return end

    -- Uniquement pour un avis réellement demandé par le serveur, une seule fois
    local p = awaitingImage[src] or pendingRatings[src]
    if not p or p.imageUrl or p.imageError or p.done then return end

    if isDiscordCdnUrl(imageUrl) then
        p.imageUrl = imageUrl
    else
        p.imageError = "Échec de l'envoi de l'image"
        print(("^3[WolfAdmin] ^0Capture d'avis non envoyée par %s : %s"):format(
            GetPlayerName(src) or src, tostring(errorText or "lien invalide")))
    end

    if awaitingImage[src] == p then finalizeRating(p) end
end)

exports["wolf-admin"]:GetAllPlayer("WolfAdmin:rating:skip", function(source)
    local p = pendingRatings[source]
    pendingRatings[source] = nil
    if p then logNoRating(p, "« Plus tard » ou fenêtre fermée") end
end)

AddEventHandler("playerDropped", function()
    local src = source
    local p = pendingRatings[src]
    pendingRatings[src] = nil
    if p then logNoRating(p, "joueur déconnecté") end

    -- Avis déjà envoyé mais capture pas encore arrivée : on publie sans attendre
    if awaitingImage[src] then finalizeRating(awaitingImage[src]) end

    -- Message confié à la NUI mais joueur parti : on publie le texte seul
    local job = awaitingPost[src]
    if job then
        awaitingPost[src] = nil
        sendTextFallback(job.content, job.pings, "joueur déconnecté")
    end
end)

-- Moyenne des avis d'un staff (utilisable par d'autres scripts)
-- exports["wolf-admin"]:GetStaffRating(identifier, function(avg, count) end)
exports("GetStaffRating", function(identifier, cb)
    MySQL.Async.fetchAll(
        "SELECT AVG(stars) AS avg_stars, COUNT(*) AS total FROM wolfadmin_staff_ratings WHERE staff_identifier = ?",
        { identifier },
        function(rows)
            local row = rows and rows[1] or {}
            cb(tonumber(row.avg_stars) or 0, tonumber(row.total) or 0)
        end
    )
end)
