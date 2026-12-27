-- =====================================================================
--  PRLF_Core : réglages SENSIBLES du dashboard TAZE (côté serveur uniquement)
--  Les adresses ne sont écrites dans AUCUN fichier : elles sont lues dans le server.cfg.
--
--  server.cfg :
--    set prlf_txadmin_url "http://IP:40120"                 # bouton « Bannir sur txAdmin »
--    set prlf_referents_webhook "https://discord.com/api/webhooks/..."   # logs des référents (facultatif)
--    set prlf_jobs_report_channel "1185678572250206362"        # salon du rapport des métiers (facultatif)
--  Le rapport des métiers est posté par le bot Discord (set prlf_discord_bot_token "...")
-- =====================================================================
ConfigStaffdashServer = {
    TxAdminUrl = GetConvar('prlf_txadmin_url', ''),
    ReferentsLogWebhook = GetConvar('prlf_referents_webhook', ''),

    -- Rapport des métiers : chaque soir, embed dans ce salon Discord
    JobsReport = {
        Enabled = true,
        Hour = 21, Minute = 0,                                        -- heure d'envoi (heure du serveur)
        Channel = GetConvar('prlf_jobs_report_channel', '1185678572250206362'),
        PingRoles = { '1185914676001919026', '1346893661052604490', '1185678496169742397' },  -- rôles Discord mentionnés avec le rapport
    },
}
