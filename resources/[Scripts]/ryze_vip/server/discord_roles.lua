-- =====================================================================
--  ParislifeRP : rôles Discord automatiques pour les VIP
--  - rôle ajouté quand un VIP est donné / renouvelé (givevip, Tebex...)
--  - rôle retiré automatiquement à l'expiration (même hors ligne)
--  - rôle vérifié à chaque connexion
--
--  Le TOKEN du bot se met dans le server.cfg (jamais dans ce fichier) :
--      set ryze_vip_discord_token "TON_TOKEN"
-- =====================================================================
local GUILD_ID = "1185677572768542791"

local ROLES = {
    gold    = "1280649158801231964",
    diamond = "1280649566311677963",
    secret  = "1352399624979087423",
    secrett = "1372322599031410688", -- Secret +
}

local function Token()
    local t = GetConvar("ryze_vip_discord_token", "")
    return t ~= "" and t or nil
end

-- ---------------------------------------------------------------
-- File d'attente des appels Discord (évite les limites de débit)
-- ---------------------------------------------------------------
local queue, running = {}, false

local function Process()
    if running then return end
    running = true
    CreateThread(function()
        while #queue > 0 do
            local job = table.remove(queue, 1)
            local token = Token()
            if token then
                local url = ("https://discord.com/api/v10/guilds/%s/members/%s/roles/%s"):format(GUILD_ID, job.discord, job.role)
                local done = false
                PerformHttpRequest(url, function(code, body, headers)
                    if code == 429 then
                        -- trop de requêtes : on réessaie un peu plus tard
                        table.insert(queue, 1, job)
                        Wait(2000)
                    elseif code ~= 204 and code ~= 404 then
                        print(("^3[Ryze VIP] Discord %s rôle %s pour %s : erreur %s^0"):format(job.method, job.role, job.discord, tostring(code)))
                    end
                    done = true
                end, job.method, "", {
                    ["Authorization"] = "Bot " .. token,
                    ["Content-Type"] = "application/json",
                    ["X-Audit-Log-Reason"] = "Ryze VIP",
                })
                local t = GetGameTimer()
                while not done and GetGameTimer() - t < 10000 do Wait(50) end
            end
            Wait(400)
        end
        running = false
    end)
end

local function Push(method, discord, role)
    if not discord or not role then return end
    queue[#queue + 1] = { method = method, discord = discord, role = role }
    Process()
end

-- ---------------------------------------------------------------
-- Lien compte FiveM <-> compte Discord (pour agir même hors ligne)
-- ---------------------------------------------------------------
CreateThread(function()
    MySQL.query([[
        CREATE TABLE IF NOT EXISTS `ryze_vip_discord` (
            `fivem` VARCHAR(50) NOT NULL,
            `discord` VARCHAR(30) NOT NULL,
            PRIMARY KEY (`fivem`)
        )
    ]])
end)

local function DiscordOfPlayer(src)
    for _, id in ipairs(GetPlayerIdentifiers(src)) do
        if id:sub(1, 8) == "discord:" then return id:sub(9) end
    end
end

local function OnlineSourceOf(fivemID)
    for _, id in ipairs(GetPlayers()) do
        if GetFiveId(id) == fivemID then return tonumber(id) end
    end
end

local function DiscordOf(fivemID)
    local src = OnlineSourceOf(fivemID)
    if src then
        local d = DiscordOfPlayer(src)
        if d then return d end
    end
    return MySQL.scalar.await("SELECT discord FROM ryze_vip_discord WHERE fivem = ?", { fivemID })
end

-- ---------------------------------------------------------------
-- Synchronisation : le bon rôle VIP, et aucun autre
-- ---------------------------------------------------------------
function SyncVipDiscord(fivemID, forceType)
    if not fivemID or not Token() then return end
    CreateThread(function()
        local discord = DiscordOf(fivemID)
        if not discord then return end
        local vip = VIP and VIP[fivemID]
        local current = forceType or (vip and vip.expiration and vip.expiration > os.time() and vip.type) or nil
        for vipType, role in pairs(ROLES) do
            if vipType == current then
                Push("PUT", discord, role)
            else
                Push("DELETE", discord, role)
            end
        end
    end)
end

-- Retire tous les rôles VIP (expiration)
function RemoveVipDiscord(fivemID)
    SyncVipDiscord(fivemID, "__aucun__")
end

-- À la connexion : on mémorise le lien FiveM <-> Discord puis on vérifie le rôle
AddEventHandler("esx:playerLoaded", function(src)
    local fivemID, discord = GetFiveId(src), DiscordOfPlayer(src)
    if not fivemID then return end
    if discord then
        MySQL.insert("INSERT INTO ryze_vip_discord (fivem, discord) VALUES (?, ?) ON DUPLICATE KEY UPDATE discord = VALUES(discord)",
            { fivemID, discord })
    end
    SetTimeout(5000, function()
        SyncVipDiscord(fivemID) -- après la vérification du VIP par ryze_vip
        -- VIP sans Discord lié : on lui explique comment recevoir son rôle
        local vip = VIP and VIP[fivemID]
        if not discord and vip and vip.expiration and vip.expiration > os.time() then
            TriggerClientEvent("ryze_vip:notify", src,
                "Ton VIP est actif, mais ton compte Discord n'est pas lié à FiveM : ouvre Discord avant de lancer FiveM puis reconnecte-toi pour recevoir ton rôle VIP sur le Discord.")
        end
    end)
end)

-- Au démarrage : tous les VIP actifs reçoivent leur rôle (une seule fois par démarrage)
CreateThread(function()
    Wait(15000)
    if not Token() then
        print("^3[Ryze VIP] Rôles Discord désactivés : ajoute « set ryze_vip_discord_token \"...\" » dans le server.cfg^0")
        return
    end
    for fivemID in pairs(VIP or {}) do
        SyncVipDiscord(fivemID)
        Wait(1500)
    end
end)

print("[Ryze VIP] - Load Discord Roles File")
