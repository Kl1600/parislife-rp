local _ENV = PRLF2_Env('discordunban') -- PRLF_Core2 : environnement isolé (PRLF_DiscordUnban)
-- =====================================================================
--  PRLF_DiscordUnban (serveur) — lit le salon Discord via l'API REST
-- =====================================================================
local cfg = UnbanConfig

-- La SEULE commande que cette ressource peut exécuter (fixée dans le code, pas dans la config)
local UNBAN_COMMAND = "waveshield unban %s"
local CLEARALL_COMMAND = "waveshield clear all"
local API = "https://discord.com/api/v10"
local lastId = nil
local memberCache = {} -- [userId] = { roles, time }

local function Token()
    local t = GetConvar("prlf_unban_token", "")
    if t == "" then t = GetConvar("ryze_vip_discord_token", "") end
    return t ~= "" and t or nil
end

local function Request(method, path, body)
    local p = promise.new()
    PerformHttpRequest(API .. path, function(code, data)
        local ok, decoded = pcall(json.decode, data or "")
        p:resolve({ code = code, data = ok and decoded or nil })
    end, method, body and json.encode(body) or "", {
        ["Authorization"] = "Bot " .. Token(),
        ["Content-Type"] = "application/json",
    })
    return Citizen.Await(p)
end

local function Reply(msg, text)
    Request("POST", ("/channels/%s/messages"):format(cfg.ChannelId), {
        content = text,
        message_reference = { message_id = msg.id, fail_if_not_exists = false },
        allowed_mentions = { parse = {} },
    })
end

local function HasAllowedRole(userId, roles)
    roles = roles or cfg.AllowedRoles
    local c = memberCache[userId]
    if not c or os.time() - c.time > 60 then
        local r = Request("GET", ("/guilds/%s/members/%s"):format(cfg.GuildId, userId))
        c = { roles = (r.data and r.data.roles) or {}, time = os.time() }
        memberCache[userId] = c
    end
    for _, role in ipairs(c.roles) do
        if roles[role] then return true end
    end
    return false
end

local function Handle(msg)
    if not msg.content or msg.author == nil or msg.author.bot then return end
    local content = msg.content:gsub("^%s+", "")
    local who0 = msg.author.global_name or msg.author.username or "?"

    -- !clearall confirmer -> waveshield clear all
    local cp = cfg.ClearAllPrefix or "!clear"
    if content:lower():sub(1, #cp) == cp:lower() then
        local roles = (cfg.ClearAllRoles and next(cfg.ClearAllRoles)) and cfg.ClearAllRoles or cfg.AllowedRoles
        if not HasAllowedRole(msg.author.id, roles) then
            print(("^3[DiscordUnban] clear all refusé : %s (%s)^0"):format(who0, msg.author.id))
            return Reply(msg, "⛔ Tu n'as pas la permission d'utiliser cette commande.")
        end
        local arg = content:sub(#cp + 1):match("^%s*(%S*)") or ""
        if arg:lower() ~= "confirmer" then
            return Reply(msg, ("⚠️ Cette commande lance `%s`. Pour confirmer, tape : `%s confirmer`"):format(CLEARALL_COMMAND, cp))
        end
        ExecuteCommand(CLEARALL_COMMAND)
        pcall(function() exports.PRLF_Logs:Send('deban_anticheat', '🧹 Clear all anticheat', ('**Demandé par :** %s (`%s`)\n**Commande :** `%s`'):format(who0, msg.author.id, CLEARALL_COMMAND), 0xE67E22) end)
        print(("[DiscordUnban] %s (%s) -> %s"):format(who0, msg.author.id, CLEARALL_COMMAND))
        return Reply(msg, ("✅ Commande envoyée : `%s` (demandé par %s)"):format(CLEARALL_COMMAND, who0))
    end

    if content:sub(1, #cfg.Prefix):lower() ~= cfg.Prefix:lower() then return end

    local who = msg.author.global_name or msg.author.username or "?"
    if not HasAllowedRole(msg.author.id) then
        print(("^3[DiscordUnban] Refusé : %s (%s) n'a pas de rôle autorisé^0"):format(who, msg.author.id))
        return Reply(msg, "⛔ Tu n'as pas la permission de débannir.")
    end

    local banId = content:sub(#cfg.Prefix + 1):match("^%s*(%S+)")
    -- uniquement lettres, chiffres, tirets (aucune autre commande ne peut être injectée)
    if not banId or not banId:match("^[%w%-_]+$") or #banId > 64 then
        return Reply(msg, ("❓ Utilisation : `%s <id du ban>`"):format(cfg.Prefix))
    end

    ExecuteCommand(UNBAN_COMMAND:format(banId))
    pcall(function() exports.PRLF_Logs:Send('deban_anticheat', '🔓 Débannissement anticheat', ('**Ban :** `%s`\n**Demandé par :** %s (`%s`)\n**Commande :** `%s`'):format(banId, who, msg.author.id, UNBAN_COMMAND:format(banId)), 0x3498DB) end)
    print(("[DiscordUnban] %s (%s) -> %s"):format(who, msg.author.id, UNBAN_COMMAND:format(banId)))
    Reply(msg, ("✅ Commande envoyée : `%s` (demandé par %s)"):format(UNBAN_COMMAND:format(banId), who))
end

local function Poll()
    local path = ("/channels/%s/messages?limit=20%s"):format(cfg.ChannelId, lastId and ("&after=" .. lastId) or "")
    local r = Request("GET", path)
    if r.code ~= 200 or type(r.data) ~= "table" then
        if r.code == 401 then print("^1[DiscordUnban] Token du bot invalide.^0")
        elseif r.code == 403 then print("^1[DiscordUnban] Le bot n'a pas accès au salon (voir / lire l'historique).^0")
        elseif r.code == 404 then print("^1[DiscordUnban] Salon introuvable : vérifie ChannelId.^0") end
        return
    end
    -- Discord renvoie du plus récent au plus ancien
    local msgs = r.data
    if lastId == nil then
        -- au démarrage : on ignore l'historique, on part du dernier message
        local newest = "0"
        for _, m in ipairs(msgs) do
            if #m.id > #newest or (#m.id == #newest and m.id > newest) then newest = m.id end
        end
        lastId = newest
        return
    end
    -- tri du plus ancien au plus récent (les ID Discord sont des nombres très grands, comparés en texte)
    table.sort(msgs, function(a, b)
        if #a.id ~= #b.id then return #a.id < #b.id end
        return a.id < b.id
    end)
    for _, m in ipairs(msgs) do
        lastId = m.id
        pcall(Handle, m)
    end
end

CreateThread(function()
    Wait(5000)
    if not Token() then
        return print("^3[DiscordUnban] Désactivé : aucun token (set ryze_vip_discord_token ou prlf_unban_token).^0")
    end
    if cfg.ChannelId == "" or cfg.ChannelId == "ID_DU_SALON" or next(cfg.AllowedRoles) == nil then
        return print("^3[DiscordUnban] Désactivé : renseigne ChannelId et AllowedRoles dans config.lua.^0")
    end
    print("[DiscordUnban] Salon Discord surveillé : " .. cfg.ChannelId)
    while true do
        Poll()
        Wait((cfg.PollEvery or 5) * 1000)
    end
end)

PRLF2_Done('discordunban') -- PRLF_Core2 : fichier chargé jusqu'au bout
