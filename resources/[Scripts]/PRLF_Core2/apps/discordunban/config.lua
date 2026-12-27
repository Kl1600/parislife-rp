local _ENV = PRLF2_Env('discordunban') -- PRLF_Core2 : environnement isolé (PRLF_DiscordUnban)
-- =====================================================================
--  PRLF_DiscordUnban : commandes WaveShield depuis un salon Discord
--    !debann <id du ban>  -> waveshield unban <id>
--    !clear confirmer     -> waveshield clear all
--
--  Token du bot : le même que pour les rôles VIP (server.cfg) :
--      set ryze_vip_discord_token "TON_TOKEN"
--  (ou un token dédié : set prlf_unban_token "TON_TOKEN")
-- =====================================================================
UnbanConfig = {
    GuildId   = "1185677572768542791",
    ChannelId = "1586134286489096323",   -- salon où les staffs tapent les commandes

    -- Rôles Discord autorisés à débannir
    AllowedRoles = {
        ["1578924763328422039"] = true, -- Gestion anticheat
        ["1346893661052604490"] = true, -- Gestion staff
        ["1185678494139691069"] = true, -- Gestion Serveur
        ["1185678492038336596"] = true, -- F
    },

    Prefix  = "!debann",                 -- commande Discord (exécute « waveshield unban <id> »)

    -- « !clear confirmer » -> waveshield clear all
    -- Rôles autorisés (laisser vide = mêmes rôles que pour !debann)
    ClearAllPrefix = "!clear",
    ClearAllRoles = {
        ["1578924763328422039"] = true, -- Gestion anticheat
        ["1346893661052604490"] = true, -- Gestion Staff
        ["1185678494139691069"] = true, -- Gestion Serveur
        ["1185678492038336596"] = true, -- F
    },

    PollEvery = 5,                       -- secondes entre deux lectures du salon
}

PRLF2_Done('discordunban') -- PRLF_Core2 : fichier chargé jusqu'au bout
